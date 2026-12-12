import Foundation

/// Evens out the steps where pieces meet, in a fill made of them: the colours are worked out
/// again so that they change from pixel to pixel as they do inside the pieces (Pérez, Gangnet
/// and Blake's Poisson blending), run on from the picture at the hole's edge.
enum Blend {
    /// Changes `made`, and answers by how much.
    static func even(_ made: Grid, _ image: Grid, _ hole: Mask, places: [Int32]) -> Grid {
        let w = made.w, h = made.h
        let wanted = Grid(w, h), m = made.p, a = image.p, gap = hole.p
        // How much more each pixel differs from its neighbours than it should.
        places.withUnsafeBufferPointer { places in
            rows(h) { y in
                for x in 0..<w where gap[y * w + x] > 0 {
                    let i = y * w + x, q = Int(places[i])
                    var sum = SIMD4<Float>.zero
                    for (dx, dy) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                        let nx = x + dx, ny = y + dy
                        guard nx >= 0, ny >= 0, nx < w, ny < h else { continue }
                        let j = ny * w + nx, o = Int(places[j])
                        var step = SIMD4<Float>.zero, n: Float = 0
                        if q >= 0 { let x = q % w + dx, y = q / w + dy; if x >= 0, y >= 0, x < w, y < h, gap[y * w + x] == 0 { step += a[q] - a[y * w + x]; n += 1 } }
                        if gap[j] > 0, o >= 0 { let x = o % w - dx, y = o / w - dy; if x >= 0, y >= 0, x < w, y < h, gap[y * w + x] == 0 { step += a[y * w + x] - a[o]; n += 1 } }
                        guard n > 0 else { continue }
                        sum += step / n - (m[i] - m[j])
                    }
                    wanted.p[i] = sum
                }
            }
        }
        // The smooth field that is nothing outside the hole and has those differences: worked out
        // roughly on smaller and smaller grids first.
        let change = Grid(w, h)
        for _ in 0..<4 { cycle(change, wanted, hole) }
        for i in 0..<w * h where gap[i] > 0 {
            var c = m[i] + change.p[i]
            c.clamp(lowerBound: .zero, upperBound: .one)
            m[i] = c
        }
        return change
    }

    private static func cycle(_ u: Grid, _ f: Grid, _ hole: Mask) {
        let w = u.w, h = u.h
        if min(w, h) <= 4 { smooth(u, f, hole, 30); return }
        smooth(u, f, hole, 3)
        // What is still missing, on a grid half as fine.
        let hw = (w + 1) / 2, hh = (h + 1) / 2
        let left = Grid(hw, hh), gap = Mask(hw, hh), p = u.p, g = hole.p
        rows(hh) { y in
            for x in 0..<hw {
                var sum = SIMD4<Float>.zero, n: Float = 0, all: Float = 0
                for yy in y * 2 ..< min(h, y * 2 + 2) {
                    for xx in x * 2 ..< min(w, x * 2 + 2) {
                        all += 1
                        let i = yy * w + xx
                        guard g[i] > 0 else { continue }
                        var around = SIMD4<Float>.zero, k: Float = 0
                        if xx > 0 { around += p[i - 1]; k += 1 }
                        if xx + 1 < w { around += p[i + 1]; k += 1 }
                        if yy > 0 { around += p[i - w]; k += 1 }
                        if yy + 1 < h { around += p[i + w]; k += 1 }
                        sum += f.p[i] - (k * p[i] - around)
                        n += 1
                    }
                }
                if n == all { gap.p[y * hw + x] = 1; left.p[y * hw + x] = sum }
            }
        }
        let more = Grid(hw, hh)
        cycle(more, left, gap)
        rows(h) { y in
            for x in 0..<w where g[y * w + x] > 0 {
                p[y * w + x] += more.between(x, y, 2)
            }
        }
        smooth(u, f, hole, 3)
    }

    private static func smooth(_ u: Grid, _ f: Grid, _ hole: Mask, _ times: Int) {
        let w = u.w, h = u.h, p = u.p, g = hole.p, f = f.p
        for turn in 0..<times * 2 {
            rows(h) { y in
                for x in stride(from: (y + turn) & 1, to: w, by: 2) where g[y * w + x] > 0 {
                    let i = y * w + x
                    var around = SIMD4<Float>.zero, k: Float = 0
                    if x > 0 { around += p[i - 1]; k += 1 }
                    if x + 1 < w { around += p[i + 1]; k += 1 }
                    if y > 0 { around += p[i - w]; k += 1 }
                    if y + 1 < h { around += p[i + w]; k += 1 }
                    if k > 0 { p[i] = (around + f[i]) / k }
                }
            }
        }
    }
}
