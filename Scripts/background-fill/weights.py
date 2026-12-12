"""weights.py <best.ckpt> <generator.safetensors>

Only the generator's weights out of LaMa's checkpoint. That is a pickle, which can run any code
when it is read: here nothing in it but tensors is made, and every other class it names becomes
an inert stand-in, so nothing of the file's is ever run."""
import collections, pickle, sys, types
import torch
from safetensors.torch import save_file


class Blank(dict):
    """In place of everything that is no tensor."""
    def __new__(cls, *a, **k): return dict.__new__(cls)
    def __init__(self, *a, **k): pass
    def __setstate__(self, s): pass
    def append(self, *a): pass
    def extend(self, *a): pass
    def __call__(self, *a, **k): return Blank()
    def __hash__(self): return id(self)


ALLOWED = {('torch._utils', '_rebuild_tensor_v2'): torch._utils._rebuild_tensor_v2,
           ('torch._utils', '_rebuild_parameter'): torch._utils._rebuild_parameter,
           ('collections', 'OrderedDict'): collections.OrderedDict}


class Unpickler(pickle.Unpickler):
    def find_class(self, module, name):
        if (module, name) in ALLOWED: return ALLOWED[module, name]
        if module == 'torch' and name.endswith('Storage'): return getattr(torch, name)
        return Blank


safe = types.ModuleType('safe_pickle')
safe.Unpickler, safe.load = Unpickler, lambda f, **k: Unpickler(f, **k).load()
checkpoint = torch.load(sys.argv[1], map_location='cpu', weights_only=False, pickle_module=safe)
generator = {k[len('generator.'):]: v.clone().contiguous() for k, v in checkpoint['state_dict'].items() if k.startswith('generator.')}
print(len(generator), 'tensors,', sum(v.numel() for v in generator.values()), 'values')
save_file(generator, sys.argv[2])
