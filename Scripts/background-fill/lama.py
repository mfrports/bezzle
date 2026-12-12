"""LaMa's generator (big-lama: 3 steps down, 18 residual blocks with Fourier convolutions, 3 steps
up), written anew for its weights, so none of the original code is run: everything in it is a
convolution, a batch norm or a Fourier transform."""
import torch
import torch.nn as nn
import torch.nn.functional as F
from safetensors.torch import load_file


class Fourier(nn.Module):
    def __init__(s, c):
        super().__init__(); s.conv_layer = nn.Conv2d(2*c, 2*c, 1, bias=False); s.bn = nn.BatchNorm2d(2*c)
    def forward(s, x):
        b, c, h, w = x.shape
        f = torch.fft.rfftn(x, dim=(-2, -1), norm='ortho')
        f = torch.stack((f.real, f.imag), 2).reshape(b, 2*c, h, w//2+1)
        f = F.relu(s.bn(s.conv_layer(f))).reshape(b, c, 2, h, w//2+1)
        return torch.fft.irfftn(torch.complex(f[:, :, 0], f[:, :, 1]), s=(h, w), dim=(-2, -1), norm='ortho')


class Spectral(nn.Module):
    def __init__(s, i, o):
        super().__init__()
        s.conv1 = nn.Sequential(nn.Conv2d(i, o//2, 1, bias=False), nn.BatchNorm2d(o//2), nn.ReLU())
        s.fu = Fourier(o//2); s.conv2 = nn.Conv2d(o//2, o, 1, bias=False)
    def forward(s, x):
        x = s.conv1(x); return s.conv2(x + s.fu(x))


class FFC(nn.Module):
    def __init__(s, i, o, k, stride, pad, gin, gout):
        super().__init__()
        ig, og = int(i*gin), int(o*gout); il, ol = i-ig, o-og
        c = lambda a, b: nn.Conv2d(a, b, k, stride, pad, bias=False, padding_mode='reflect' if pad else 'zeros')
        s.convl2l = c(il, ol)
        s.convl2g = c(il, og) if og else None
        s.convg2l = c(ig, ol) if ig else None
        s.convg2g = Spectral(ig, og) if ig and og else None
    def forward(s, l, g):
        a = s.convl2l(l)
        if g is not None: a = a + s.convg2l(g)
        b = s.convl2g(l) if s.convl2g is not None else None
        if g is not None and s.convg2g is not None: b = b + s.convg2g(g)
        return a, b


class Step(nn.Module):
    def __init__(s, i, o, k, stride, pad, gin, gout):
        super().__init__(); s.ffc = FFC(i, o, k, stride, pad, gin, gout)
        og = int(o*gout); s.bn_l = nn.BatchNorm2d(o-og); s.bn_g = nn.BatchNorm2d(og) if og else None
    def forward(s, l, g=None):
        l, g = s.ffc(l, g)
        return F.relu(s.bn_l(l)), F.relu(s.bn_g(g)) if g is not None else None


class Block(nn.Module):
    def __init__(s, c):
        super().__init__(); s.conv1 = Step(c, c, 3, 1, 1, .75, .75); s.conv2 = Step(c, c, 3, 1, 1, .75, .75)
    def forward(s, l, g):
        a, b = s.conv2(*s.conv1(l, g)); return l+a, g+b


class LaMa(nn.Module):
    def __init__(s):
        super().__init__()
        m = {1: Step(4, 64, 7, 1, 0, 0, 0), 2: Step(64, 128, 3, 2, 1, 0, 0), 3: Step(128, 256, 3, 2, 1, 0, 0), 4: Step(256, 512, 3, 2, 1, 0, .75)}
        for i in range(5, 23): m[i] = Block(512)
        for i, (a, b) in zip((24, 27, 30), ((512, 256), (256, 128), (128, 64))):
            m[i] = nn.ConvTranspose2d(a, b, 3, 2, 1, 1); m[i+1] = nn.BatchNorm2d(b)
        m[34] = nn.Conv2d(64, 3, 7)
        s.model = nn.ModuleDict({str(k): v for k, v in m.items()})
    def forward(s, image, mask):
        m = s.model
        x = F.pad(torch.cat((image*(1-mask), mask), 1), (3, 3, 3, 3), mode='reflect')
        l, g = m['1'](x); l, g = m['2'](l); l, g = m['3'](l); l, g = m['4'](l)
        for i in range(5, 23): l, g = m[str(i)](l, g)
        x = torch.cat((l, g), 1)
        for i in (24, 27, 30): x = F.relu(m[str(i+1)](m[str(i)](x)))
        return torch.sigmoid(m['34'](F.pad(x, (3, 3, 3, 3), mode='reflect')))


def load(path):
    n = LaMa(); n.load_state_dict(load_file(path), strict=True); return n.eval()
