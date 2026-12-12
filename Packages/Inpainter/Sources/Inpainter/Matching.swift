import Foundation

/// Where each pixel of a hole is taken from in the rest of the picture, at one size, and the fill
/// that makes.
///
/// A small square round each pixel is matched with one elsewhere that looks most like it, as
/// PatchMatch does (Barnes et al.): a good match is tried for the neighbours too, and better ones
/// are looked for nearer and nearer to it. Every pixel's turn reads what the last round left, so
/// the cores share the work and the result is the same each time.
final class Matching {
    let image: Grid, hole: Mask
    /// The picture with the hole as it is filled so far.
    let made: Grid
    /// Where in the picture each pixel in and beside the hole has its match: an index, or -1.
    private(set) var places: [Int32]

    private let w: Int, h: Int
    /// Half a square's width.
    static let r = 3
    /// The pixels whose squares reach into the hole.
    private var centres: [Int32] = []
    /// Where a square may be taken from: wholly in the picture and clear of the hole.
    private var free: [Bool]
    private var costs: [Float]

    init(image: Grid, hole: Mask) {
        self.image = image
        self.hole = hole
        w = image.w; h = image.h
        made = Grid(w, h)
        made.p.update(from: image.p, count: image.count)
        places = [Int32](repeating: -1, count: w * h)
        free = [Bool](repeating: false, count: w * h)
        costs = [Float](repeating: .infinity, count: w * h)
        let r = Self.r
        guard w > 2 * r, h > 2 * r else { return }
        let near = hole.spread(r)
        for y in r..<(h - r) {
            for x in r..<(w - r) {
                let i = y * w + x
                if near.p[i] > 0 { centres.append(Int32(i)) } else { free[i] = true }
            }
        }
    }

    /// The matches found at a smaller size, at this one: moved by as much, so a piece stays one piece.
    convenience init(image: Grid, hole: Mask, from before: Matching) {
        self.init(image: image, hole: hole)
        let bw = before.w, bh = before.h, r = Self.r
        for c in centres where bw > 2 * r && bh > 2 * r {
            let i = Int(c), x = i % w, y = i / w
            // Where no square fitted at the picture's edge, the nearest that did.
            let bx = min(max(x * bw / w, r), bw - r - 1), by = min(max(y * bh / h, r), bh - r - 1), b = Int(before.places[by * bw + bx])
            guard b >= 0 else { continue }
            let qx = x + Int((Double(b % bw - bx) * Double(w) / Double(bw)).rounded())
            let qy = y + Int((Double(b / bw - by) * Double(h) / Double(bh)).rounded())
            if qx >= 0, qy >= 0, qx < w, qy < h, free[qy * w + qx] { places[i] = Int32(qy * w + qx) }
        }
        settle()
    }

    /// Matches each pixel of the hole where `pieces` takes it from.
    func take(_ pieces: [Int32]) {
        // A square round a place at the picture's or the hole's edge would reach out of the
        // picture, or into what is to be gone.
        for i in places.indices { places[i] = pieces[i] >= 0 && free[Int(pieces[i])] ? pieces[i] : -1 }
        settle()
    }

    /// Gives every pixel whose match cannot be used one like its neighbours'.
    private func settle() {
        func like(_ i: Int, _ dx: Int, _ dy: Int) {
            let x = i % w, y = i / w
            guard places[i] < 0, x + dx >= 0, y + dy >= 0, x + dx < w, y + dy < h else { return }
            let q = Int(places[(y + dy) * w + x + dx])
            guard q >= 0 else { return }
            let qx = q % w - dx, qy = q / w - dy
            if qx >= 0, qy >= 0, qx < w, qy < h, free[qy * w + qx] { places[i] = Int32(qy * w + qx) }
        }
        for c in centres { like(Int(c), -1, 0); like(Int(c), 0, -1) }
        for c in centres.reversed() { like(Int(c), 1, 0); like(Int(c), 0, 1) }
        anywhere()
    }

    /// A match somewhere for those that have none.
    private func anywhere() {
        let sources = free.indices.filter { free[$0] }
        guard !sources.isEmpty else { centres = []; return }
        for c in centres where places[Int(c)] < 0 { places[Int(c)] = Int32(sources[Int(Self.chance(UInt64(c), 0, 7) % UInt64(sources.count))]) }
    }

    /// Matches everything anew with `rough`, which says what the hole looks like.
    func find(_ rough: Grid) {
        anywhere()
        guard !centres.isEmpty else { return }
        for i in 0..<w * h where hole.p[i] > 0 { made.p[i] = rough.p[i] }
        match(anywhere: true)
    }

    /// Fills the hole from its matches, and where a neighbour's fits better with what is round a
    /// pixel, gives it that one: so the pieces stay whole and their borders move. (Looking a few
    /// pixels further for better ones tore them up, and what is not of one piece comes out soft.)
    func refine() {
        anywhere()
        guard !centres.isEmpty else { return }
        for i in 0..<w * h where hole.p[i] > 0 { made.p[i] = places[i] >= 0 ? image.p[Int(places[i])] : nearest(i) }
        match(anywhere: false)
        vote()
    }

    /// For a pixel of the hole at the picture's edge, where no square fits: its nearest centre's match, moved by as much.
    private func nearest(_ i: Int) -> SIMD4<Float> {
        let r = Self.r, x = min(max(i % w, r), w - r - 1), y = min(max(i / w, r), h - r - 1), q = Int(places[y * w + x])
        return q < 0 ? made.p[i] : image.p[q + i - y * w - x]
    }

    /// A number that looks like chance and is the same each time.
    @inline(__always) private static func chance(_ a: UInt64, _ b: UInt64, _ c: UInt64) -> UInt64 {
        var z = a &* 0x9E37_79B9_7F4A_7C15 &+ b &* 0xBF58_476D_1CE4_E5B9 &+ c &* 0x94D0_49BB_1331_11EB
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// Gives each square the best match among its own and its neighbours', and with `anywhere`
    /// those found by chance, nearer and nearer to it.
    private func match(anywhere: Bool) {
        let w = w, h = h, r = Self.r, made = made.p, image = image.p, centres = centres
        // Every other pixel of the square, as a chessboard has them.
        var steps: [Int] = []
        for dy in -r...r { for dx in -r...r where (dx + dy) & 1 == 0 { steps.append(dy * w + dx) } }
        // Nearer is a little better: light and focus change across a picture.
        let n = steps.count, far = 0.0005 / Float(max(w, h)) * Float(n)
        steps.withUnsafeBufferPointer { steps in
            free.withUnsafeBufferPointer { free in
                @inline(__always) func cost(_ p: Int, _ q: Int, _ best: Float) -> Float {
                    var sum: Float = far * Float(abs(p % w - q % w) + abs(p / w - q / w))
                    for k in 0..<n {
                        let d = made[p + steps[k]] - image[q + steps[k]]
                        sum += (d * d).sum()
                        if k & 7 == 7, sum >= best { return sum }
                    }
                    return sum
                }
                costs.withUnsafeMutableBufferPointer { costs in
                    let costs = costs.baseAddress!
                    places.withUnsafeMutableBufferPointer { own in
                        let own = own.baseAddress!
                        rows(centres.count) { k in let i = Int(centres[k]); costs[i] = cost(i, Int(own[i]), .infinity) }
                    }
                    for (search, jump) in [1, 4, 2, 1].enumerated() {
                        let last = places
                        last.withUnsafeBufferPointer { last in
                            places.withUnsafeMutableBufferPointer { own in
                                let own = own.baseAddress!
                                rows(centres.count) { k in
                                    let i = Int(centres[k]), x = i % w, y = i / w
                                    var best = costs[i], at = Int(own[i])
                                    @inline(__always) func attempt(_ qx: Int, _ qy: Int) {
                                        let q = qy * w + qx
                                        guard qx >= 0, qy >= 0, qx < w, qy < h, free[q], q != at else { return }
                                        let c = cost(i, q, best)
                                        if c < best { best = c; at = q }
                                    }
                                    @inline(__always) func neighbour(_ dx: Int, _ dy: Int) {
                                        let nx = x + dx, ny = y + dy
                                        guard nx >= 0, ny >= 0, nx < w, ny < h else { return }
                                        let q = Int(last[ny * w + nx])
                                        if q >= 0 { attempt(q % w - dx, q / w - dy) }
                                    }
                                    neighbour(-jump, 0); neighbour(jump, 0); neighbour(0, -jump); neighbour(0, jump)
                                    var around = anywhere ? max(w, h) : 0, step: UInt64 = 0
                                    while around >= 1 {
                                        let z = Self.chance(UInt64(i), UInt64(search), step), span = 2 * around + 1
                                        attempt(at % w + Int(z & 0xFFFF_FFFF) % span - around, at / w + Int(z >> 32) % span - around)
                                        around /= 2
                                        step += 1
                                    }
                                    costs[i] = best
                                    own[i] = Int32(at)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    /// Each pixel of the hole made of what the squares over it say, the nearer and the better
    /// matched ones most. Inside a piece they all say the same, so it stays as sharp as it was.
    private func vote() {
        let w = w, h = h, r = Self.r, made = made.p, image = image.p, hole = hole.p
        var sorted = centres.map { costs[Int($0)] }
        sorted.sort()
        let typical = max(sorted[sorted.count * 3 / 4], 1e-5)
        costs.withUnsafeBufferPointer { costs in
            places.withUnsafeBufferPointer { places in
                rows(h) { y in
                    for x in 0..<w where hole[y * w + x] > 0 {
                        let i = y * w + x
                        var sum = SIMD4<Float>.zero, all: Float = 0
                        for dy in -r...r where y + dy >= r && y + dy < h - r {
                            for dx in -r...r where x + dx >= r && x + dx < w - r {
                                let p = i + dy * w + dx, q = Int(places[p])
                                guard q >= 0 else { continue }
                                let v = exp(-costs[p] / (2 * typical) - Float(dx * dx + dy * dy))
                                sum += image[q - dy * w - dx] * v
                                all += v
                            }
                        }
                        if all > 0 { made[i] = sum / all }
                    }
                }
            }
        }
    }
}
