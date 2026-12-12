"""convert.py <generator.safetensors> <LaMa.mlpackage>

LaMa for Core ML: pictures 512 pixels square, its weights kept to 8 bits. Inputs "image" and
"hole" (1 in the hole), output "filled". See README.md for why each step is as it is."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import coremltools as ct
import coremltools.optimize.coreml as cto
import numpy as np
import torch
from PIL import Image
import lama

SIDE, SPECTRUM = 512, 64


def waves(n):
    """The sums of a Fourier transform of n values, there and back, as matrices."""
    t, s = torch.arange(n, dtype=torch.float64)[None], 1 / math.sqrt(n)
    half = 2 * math.pi * torch.arange(n // 2 + 1, dtype=torch.float64)[:, None] * t / n
    c, d = torch.cos(half) * s, -torch.sin(half) * s
    twice = torch.full((n // 2 + 1, 1), 2.0, dtype=torch.float64)
    twice[0] = twice[-1] = 1
    whole = 2 * math.pi * torch.arange(n, dtype=torch.float64)[:, None] * t / n
    return [x.float() for x in (c.T, d.T, c * twice, d * twice, torch.cos(whole) * s, torch.sin(whole) * s)]


class Plain(torch.nn.Module):
    """`lama.Fourier` with its transforms as matrix products: the same sums, in steps Core ML has."""
    def __init__(self, f):
        super().__init__()
        self.conv_layer, self.bn = f.conv_layer, f.bn
        for name, m in zip(('rc', 'rs', 'ic', 'ir', 'c', 's'), waves(SPECTRUM)): self.register_buffer('m_' + name, m)

    def forward(self, x):
        n = SPECTRUM
        re, im = x @ self.m_rc, x @ self.m_rs
        a, b = self.m_c @ re + self.m_s @ im, self.m_c @ im - self.m_s @ re
        f = torch.stack((a, b), 2).reshape(1, -1, n, n // 2 + 1)
        f = torch.relu(self.bn(self.conv_layer(f))).reshape(1, -1, 2, n, n // 2 + 1)
        a, b = f[:, :, 0], f[:, :, 1]
        re, im = self.m_c @ a - self.m_s @ b, self.m_c @ b + self.m_s @ a
        return re @ self.m_ic + im @ self.m_ir


class Whole(torch.nn.Module):
    def __init__(self, net): super().__init__(); self.net = net
    def forward(self, image, hole): return self.net(image, hole) * 255


# A picture to check each step with: soft colours, and a hole in the middle.
y, x = torch.meshgrid(torch.linspace(0, 1, SIDE), torch.linspace(0, 1, SIDE), indexing='ij')
picture = torch.stack((x, y, 0.5 + 0.5 * torch.sin(24 * x) * torch.cos(18 * y)))[None]
picture = (picture * 255).round() / 255
hole = torch.zeros(1, 1, SIDE, SIDE)
hole[..., 150:350, 180:330] = 1

net = lama.load(sys.argv[1])
with torch.no_grad():
    truth = net(picture, hole)
    for module in list(net.modules()):
        if isinstance(module, lama.Spectral): module.fu = Plain(module.fu)
    off = (net(picture, hole) - truth).abs().max().item()
    print('as matrix products, at most', off, 'off')
    assert off < 1e-3
    traced = torch.jit.trace(Whole(net).eval(), (picture, hole))
model = ct.convert(traced, inputs=[ct.ImageType(name='image', shape=picture.shape, scale=1 / 255.0, color_layout=ct.colorlayout.RGB),
                                   ct.TensorType(name='hole', shape=hole.shape, dtype=np.float32)],
                   outputs=[ct.ImageType(name='filled', color_layout=ct.colorlayout.RGB)],
                   minimum_deployment_target=ct.target.macOS15, compute_precision=ct.precision.FLOAT16)

# The matrices above (4,225 values and fewer) and the very first convolution stay as they are:
# at 8 bits either ruins the picture.
weights = cto.get_weights_metadata(model, weight_threshold=5000)
first = [w for w in weights.values() if w.val.shape == (64, 4, 7, 7)]
assert len(first) == 1
eight = cto.OpLinearQuantizerConfig(mode='linear_symmetric', dtype='int8', granularity='per_channel', weight_threshold=5000)
model = cto.linear_quantize_weights(model, cto.OptimizationConfig(global_config=eight, op_name_configs={first[0].child_ops[0].name: None}))
model.license = 'Apache License 2.0'
model.author = 'Roman Suvorov et al., LaMa: Resolution-robust Large Mask Inpainting with Fourier Convolutions'
model.save(sys.argv[2])

ready = ct.models.MLModel(sys.argv[2], compute_units=ct.ComputeUnit.CPU_ONLY)
image = Image.fromarray((picture[0].permute(1, 2, 0).numpy() * 255).round().astype('uint8'))
made = np.asarray(ready.predict({'image': image, 'hole': hole.numpy()})['filled'].convert('RGB')).astype('float32')
inside = hole[0, 0].numpy() > 0
off = np.abs(made - truth[0].permute(1, 2, 0).numpy() * 255)[inside].mean()
print('8 bits in Core ML, in the hole on average', off, 'of 255 off')
assert off < 12
