import Foundation

/// A picture's pixels, four bytes each: red, green, blue and one left as it is.
public struct Bitmap: Sendable {
    public let width: Int, height: Int
    public var pixels: [UInt8]

    public init(width: Int, height: Int, pixels: [UInt8]) {
        precondition(pixels.count == width * height * 4)
        self.width = width
        self.height = height
        self.pixels = pixels
    }
}

/// Fills holes in a picture with what could have been behind them.
///
/// A network (`Structure`) says roughly what was there: where the horizon runs on, where one
/// plank ends and the next begins. It works small, and what it makes is soft. The fill itself is
/// cut from the rest of the picture, in whole pieces that look as the network says and meet where
/// it shows least (`Pieces`), moved together from small to large (`Matching`) and evened out
/// where they meet (`Blend`). So a fill has the picture's own sharpness, focus and grain. The
/// same picture is always filled the same way.
public enum Inpainter {
    /// How large the picture a network is asked to fill is, across and down.
    public static let side = 512

    /// Fills the hole in a picture `side` pixels square: its pixels as a `Bitmap` has them, and a
    /// value a pixel that is not 0 in the hole. Nil when it cannot.
    public typealias Structure = (_ picture: Bitmap, _ hole: [UInt8]) -> Bitmap?

    /// How the work is done. The defaults are what measured best (README.md).
    public struct Tuning: Sendable {
        /// How large the picture is when the pieces are cut, at its longer side.
        public var side = 360
        /// How many ways the picture is laid over itself, and how often all are gone through.
        public var moves = 60, sweeps = 2
        /// How much it counts that a piece looks as the rough fill says, and that it is as sharp
        /// as what surrounds the place it goes to, beside how much its seams show; and what any
        /// seam costs.
        public var looks: Float = 0.5, focus: Float = 0.2, seam: Float = 0.02
        /// The longest side the matching is done at. In a larger picture the pieces are taken
        /// from it as it is, from where they were found at this size.
        public var largest = 2800

        public init() {}
    }

    /// `picture` with the pixels where `hole` is not 0 filled in; the others stay as they are.
    /// Without `structure`, or where it answers nil, what surrounds the hole runs on into it and
    /// says what the pieces should look like. `progress` hears how far along it is, 0…1.
    public static func fill(_ picture: Bitmap, hole: [UInt8], structure: Structure? = nil, tuning: Tuning = Tuning(),
                            progress: (Double) -> Void = { _ in }) -> Bitmap {
        precondition(hole.count == picture.width * picture.height)
        var out = picture
        // What is still to be filled: another window's hole is no place to take anything from.
        var open = hole
        let windows = Window.covering(hole, picture.width, picture.height)
        let all = Double(windows.reduce(0) { $0 + $1.w * $1.h })
        var before = 0.0
        for window in windows {
            let share = Double(window.w * window.h) / all
            fill(&out, &open, window, structure, tuning) { progress(before + share * $0) }
            before += share
        }
        progress(1)
        return out
    }

    private static func fill(_ picture: inout Bitmap, _ open: inout [UInt8], _ window: Window, _ structure: Structure?, _ tuning: Tuning,
                             _ progress: (Double) -> Void) {
        let shrink = (max(window.w, window.h) + tuning.largest - 1) / tuning.largest
        let image = Grid(picture, window, shrink: shrink), hole = Mask(open, picture.width, window, shrink: shrink)
        // Each size half the next, down to the one the pieces are cut at.
        var images = [image], holes = [hole]
        while max(images[0].w, images[0].h) > tuning.side, min(images[0].w, images[0].h) > 64 {
            let w = (images[0].w + 1) / 2, h = (images[0].h + 1) / 2
            images.insert(images[0].resized(w, h), at: 0)
            holes.insert(hole.resized(w, h), at: 0)
        }
        let small = images[0], gap = holes[0]
        let rough = structure.flatMap { ask($0, image, hole) }?.resized(small.w, small.h) ?? small.runningOn(gap)
        progress(0.25)

        let focus = sharpness(image, hole, small.w, small.h)
        var matching = Matching(image: small, hole: gap)
        matching.find(rough)
        if let pieces = Pieces.places(small, gap, rough: rough, focus: focus, matches: matching.places, tuning) { matching.take(pieces) }
        progress(0.5)
        for k in images.indices {
            if k > 0 { matching = Matching(image: images[k], hole: holes[k], from: matching) }
            matching.refine()
            progress(0.5 + 0.4 * Double(k + 1) / Double(images.count))
        }
        // Where there is nothing to take from, the rough fill is all there is.
        let made = matching.made, places = matching.places, w = image.w, h = image.h
        var change: Grid?
        if places.allSatisfy({ $0 < 0 }) {
            let whole = rough.resized(w, h)
            for i in 0..<made.count where hole.p[i] > 0 { made.p[i] = whole.p[i] }
        } else {
            change = Blend.even(made, image, hole, places: places)
        }

        let from = picture.pixels
        for y in 0..<window.h {
            for x in 0..<window.w {
                let i = (y + window.y) * picture.width + x + window.x
                guard open[i] > 0 else { continue }
                var c: SIMD4<Float>
                if shrink == 1 {
                    c = made.p[y * w + x]
                } else {
                    // From the picture as it is, as far away as the match lies at the smaller size.
                    let k = y / shrink * w + x / shrink, q = Int(places[k])
                    let sx = x + (q % w - k % w) * shrink, sy = y + (q / w - k / w) * shrink, s = (sy + window.y) * picture.width + sx + window.x
                    if let change, q >= 0, sx >= 0, sy >= 0, sx < window.w, sy < window.h, open[s] == 0 {
                        c = SIMD4(Float(from[s * 4]), Float(from[s * 4 + 1]), Float(from[s * 4 + 2]), 0) / 255 + change.between(x, y, shrink)
                    } else {
                        c = made.between(x, y, shrink)
                    }
                }
                for k in 0..<3 { picture.pixels[i * 4 + k] = UInt8(min(max(c[k], 0), 1) * 255 + 0.5) }
            }
        }
        for y in window.y ..< window.y + window.h { for x in window.x ..< window.x + window.w { open[y * picture.width + x] = 0 } }
    }

    private static func ask(_ structure: Structure, _ image: Grid, _ hole: Mask) -> Grid? {
        let small = image.resized(side, side), gap = hole.resized(side, side)
        guard let filled = structure(small.bitmap, (0..<side * side).map { gap.p[$0] > 0 ? 255 : 0 }), filled.width == side, filled.height == side else { return nil }
        return Grid(filled, Window(x: 0, y: 0, w: side, h: side))
    }

    /// How much fine detail there is at each place, as the logarithm of it: as the picture has
    /// it, and in the hole as what surrounds it lets expect. What is out of focus stays so.
    private static func sharpness(_ image: Grid, _ hole: Mask, _ w: Int, _ h: Int) -> Grid {
        let soft = image.resized((image.w + 3) / 4, (image.h + 3) / 4).resized(image.w, image.h)
        let near = hole.spread(4), detail = Grid(image.w, image.h)
        // How much detail, and beside it how much picture: the hole is neither.
        rows(image.h) { y in
            for i in y * image.w ..< (y + 1) * image.w where near.p[i] == 0 {
                let d = image.p[i] - soft.p[i]
                detail.p[i] = SIMD4((d * d).sum(), 1, 0, 0)
            }
        }
        var sum = detail.resized(w, h)
        for _ in 0..<3 { sum = sum.softer() }
        let out = Grid(w, h), unknown = Mask(w, h)
        for i in 0..<out.count {
            if sum.p[i].y > 0.05 { out.p[i].x = 0.5 * log(sum.p[i].x / sum.p[i].y + 1e-5) } else { unknown.p[i] = 1 }
        }
        return out.runningOn(unknown)
    }
}
