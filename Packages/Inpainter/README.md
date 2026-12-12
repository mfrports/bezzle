# Inpainter

Fills a hole in a picture with what could have been behind it: the engine behind Split Subject and
Background, which makes two layers of a picture, its subject cut out and its background without the
subject. Plain Swift with Foundation and Dispatch alone. It is always built optimized, also inside a
Debug build of the app.

```swift
let filled = Inpainter.fill(Bitmap(width: w, height: h, pixels: rgba), hole: hole) { picture, hole in
    network(picture, hole)      // 512 × 512; nil, or no closure at all, and it does without
}
```

Only the pixels of the hole change, and the same picture is always filled the same way.

## How it works

A network knows what was there (the horizon runs on, one plank ends here) but paints it soft and
small. The rest of the picture has the sharpness, the focus and the grain, but does not know what
goes where. So the network draws the plan, and the fill is cut from the picture.

| Step | File | What it does |
|---|---|---|
| Windows | `Window.swift` | Each hole with as much picture round it as it needs; holes near one another together |
| Plan | `Inpainter.swift` (`ask`) | The window at 512 pixels goes to the network, the hole with it. Without a network what surrounds the hole runs on into it (`runningOn`), which is enough for sky and walls and not for much else |
| Pieces | `Pieces.swift`, `Cut.swift` | At 360 pixels the picture is laid over itself the 60 ways the plan is matched by most often, and each pixel of the hole takes one of them. Graph cuts (alpha expansion, Boykov and Kolmogorov) choose them so that a piece looks as the plan says, is as sharp as the place it goes to, and its seams run where they show least. Whole pieces are what keeps textures looking like themselves |
| Larger | `Matching.swift` | The same matches at twice the size, up to the picture's own, 2,800 pixels at the most. At each a pixel may take a neighbour's match where that fits better with what is round it (PatchMatch without its search by chance), so pieces stay whole and only their borders move. A larger picture is filled from its own pixels, at the places found there |
| Seams | `Blend.swift` | The colours are worked out again so that they change as they do inside the pieces (Poisson blending, multigrid), so no step shows where two meet |

A piece is only ever taken from where a whole square round it lies in the picture and clear of the
hole. Nearer to the hole it would bring something of the subject back; nearer to the edge it would
read past the picture, which made one fill in six of some photos come out otherwise than the last
(2026-12-12, `testTheSameEveryTime`).

## Measured

26 pictures with a hole whose content is known (photos with the shape of another photo's subject cut
out of them), differences in colour and in texture, lower is better; and 16 photos of people and
animals looked at, since a good fill need not be what was there.

| | |
|---|---|
| Colour, the whole hole and its middle at full size | 1.28, 1.41 |
| Texture, the whole hole and its middle at full size | 0.49, 0.47 |
| Fine detail, as a share of what was there | 0.68 |
| Time, 2,400 × 1,600 and 6,000 × 4,000 (M-series Mac, the network on the processor) | 0.4 to 0.8 s, 0.7 s |
| Memory at its highest, 6,000 × 4,000 | 530 MB |

Other settings (pieces cut at 300 or 450 pixels, the plan counting more or less) made no real
difference. Looking a few pixels round each match for a better one, as PatchMatch does, made fills
worse: at full size only 86 % of neighbouring pixels then come from the same place, not 98 %, and where
they do not their detail evens out, which showed as smears in asphalt and grass (fine detail 0.60).

What it does well: grass, sand, water, streets, planks, walls, what is out of focus. What it does
less well: an object half behind the subject (it ends in a ragged edge), soft folds of cloth, and a
large subject with little picture left round it. A shadow the subject casts well away from itself
stays, since it is not part of the subject.

## Trying it

```sh
cd Packages/Inpainter
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
swift test
swift build -c release
.build/release/inpaint-cli fill photo.jpg hole.png out.png --model <LaMa.mlpackage or .mlmodelc>
```

The hole is a picture as large as the photo, white where it is to be filled. Several threes of files
may follow one another; `--set moves=30,side=450` tries other settings (`Inpainter.Tuning`).
