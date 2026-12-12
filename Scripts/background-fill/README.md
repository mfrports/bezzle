# Background fill

Split Subject and Background fills in what was behind a subject. What was there roughly is said by a
network, LaMa (big-lama; Suvorov et al., "Resolution-robust Large Mask Inpainting with Fourier
Convolutions", 2021; Apache License 2.0, `LICENSE-LaMa.txt`), converted to Core ML with its weights
kept to 8 bits. The fill itself is cut from the photo (`Packages/Inpainter/README.md`).

It comes with the app as `Bezzle/Canvas/LaMa.mlpackage`, which Xcode compiles into `LaMa.mlmodelc`:
50 MB. It is git-ignored, as Remove Background's model is. Make it on each Mac that builds Bezzle,
once. Without it the app fills backgrounds from what surrounds the subject alone, visibly worse, and
`SplitTests.theAppComesWithTheNetworkAndItFillsAHole` fails.

## Making it

```sh
Scripts/background-fill/make.sh                  # a few minutes, most of it downloads
PYTHON=<a python with torch and coremltools> Scripts/background-fill/make.sh    # half a minute
```

The script makes a Python environment in `build/`, downloads the weights at the revision written in
it and checks them against their checksum. `weights.py` reads the tensors alone out of the
checkpoint: a PyTorch checkpoint is a pickle, which can run code when it is loaded, and this one is
not. `lama.py` is the generator written anew for a fixed size of 512 × 512, with the Fourier
transforms as matrix products, since Core ML has no transform that its processor path runs well.
`convert.py` checks both against each other and the 8-bit model against the full one:

| | |
|---|---|
| Matrix products against Fourier transforms | at most 4e-7 off |
| 8-bit Core ML against PyTorch, in the hole | 2.0 of 255 off on average |

## What it asks of a Mac

It runs on the processor alone. There it loads in 0.02 s (0.5 s the first time after an update) and
answers in a few tenths of a second, so nothing has to stay in memory or be tried out first, and every Mac makes
the same background.

The model takes `image` (1 × 3 × 512 × 512, 0 to 1) and `hole` (1 × 1 × 512 × 512, 1 in the hole) and
gives `filled`. When it is changed for another, raise `BackgroundModel.version`
(`Bezzle/Canvas/BackgroundMaker.swift`), so that backgrounds made with the last one are made anew.
