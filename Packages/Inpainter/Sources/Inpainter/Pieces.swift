import Foundation

/// The hole filled with whole pieces of the picture, at a small size: the picture is laid over
/// itself a few dozen ways, each moved by so much across and down, and every pixel of the hole
/// shows one of them. Which, is cut so that the seams run where they show least (Agarwala et
/// al.'s photomontage, Pritch et al.'s shift maps), while each piece looks as the rough fill says.
enum Pieces {
    /// Where each pixel of the hole is taken from; -1 elsewhere. Nil where nothing fits.
    static func places(_ image: Grid, _ hole: Mask, rough: Grid, focus: Grid, matches: [Int32], _ t: Inpainter.Tuning) -> [Int32]? {
        let w = image.w, h = image.h
        // How the picture is moved onto the hole most often, where each bit of the rough fill
        // was matched with what looks most like it.
        let spanX = 2 * w + 1, spanY = 2 * h + 1
        var often = [Float](repeating: 0, count: spanX * spanY)
        for i in 0..<w * h where matches[i] >= 0 && hole.p[i] > 0 {
            let q = Int(matches[i]), dx = q % w - i % w + w, dy = q / w - i / w + h
            for yy in max(0, dy - 1)...min(spanY - 1, dy + 1) {
                for xx in max(0, dx - 1)...min(spanX - 1, dx + 1) { often[yy * spanX + xx] += xx == dx && yy == dy ? 1 : (xx == dx || yy == dy) ? 0.5 : 0.25 }
            }
        }
        var moves: [(dx: Int, dy: Int)] = []
        let ranked = often.indices.filter { often[$0] > 1 }.sorted { often[$0] != often[$1] ? often[$0] > often[$1] : $0 < $1 }
        for k in ranked {
            let dx = k % spanX - w, dy = k / spanX - h
            if moves.contains(where: { abs($0.dx - dx) <= 1 && abs($0.dy - dy) <= 1 }) { continue }
            moves.append((dx, dy))
            if moves.count == t.moves { break }
        }
        guard !moves.isEmpty else { return nil }

        // The hole's pixels, and what each move costs each of them.
        var own = [Int32](repeating: -1, count: w * h), points: [Int] = []
        for i in 0..<w * h where hole.p[i] > 0 { own[i] = Int32(points.count); points.append(i) }
        let n = points.count, never: Float = 1000
        let a = image.p, g = rough.p, gap = hole.p
        func length(_ v: SIMD4<Float>) -> Float { (v * v).sum().squareRoot() }
        var price = [[Float]](repeating: [], count: moves.count)
        let soft = image.softer(), calm = rough.softer()
        // A piece keeps clear of the hole and the picture's edge by half a square, so that it can
        // be matched: nearer, there would be something of the subject in it.
        let r = Matching.r, near = hole.spread(r)
        price.withUnsafeMutableBufferPointer { out in
            let out = out.baseAddress!
            rows(moves.count) { m in
                let (dx, dy) = moves[m]
                var line = [Float](repeating: 0, count: n)
                for (k, i) in points.enumerated() {
                    let x = i % w, y = i / w, qx = x + dx, qy = y + dy
                    guard qx >= r, qy >= r, qx < w - r, qy < h - r, near.p[qy * w + qx] == 0 else { line[k] = never; continue }
                    let q = qy * w + qx
                    var sum = length(calm.p[i] - soft.p[q]) * t.looks + abs(focus.p[i].x - focus.p[q].x) * t.focus
                    // Beside the picture as it is, a piece has to run on from it.
                    for (nx, ny) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] where nx >= 0 && ny >= 0 && nx < w && ny < h && gap[ny * w + nx] == 0 {
                        let qq = (ny + dy) * w + nx + dx
                        sum += gap[qq] == 0 ? 2 * length(a[ny * w + nx] - a[qq]) : 1
                    }
                    line[k] = sum
                }
                out[m] = line
            }
        }
        // To begin with, each its own best.
        var chosen = [Int](repeating: 0, count: n)
        for k in 0..<n { var best = Float.infinity; for m in moves.indices where price[m][k] < best { best = price[m][k]; chosen[k] = m } }

        func seam(_ i: Int, _ j: Int, _ m: Int, _ o: Int) -> Float {
            if m == o { return 0 }
            func at(_ i: Int, _ m: Int) -> Int? {
                let x = i % w + moves[m].dx, y = i / w + moves[m].dy
                return x >= 0 && y >= 0 && x < w && y < h && gap[y * w + x] == 0 ? y * w + x : nil
            }
            guard let im = at(i, m), let io = at(i, o), let jm = at(j, m), let jo = at(j, o) else { return 2 }
            return length(a[im] - a[io]) + length(a[jm] - a[jo]) + t.seam
        }
        for _ in 0..<t.sweeps {
            var changed = 0
            for m in moves.indices {
                var cut = Cut(points: n, neighbours: n * 2)
                var any = false
                for k in 0..<n {
                    let i = points[k]
                    var stays = price[chosen[k]][k], changes = price[m][k]
                    if chosen[k] == m { stays = 0; changes = 0 } else if changes < never { any = true }
                    cut.point(k, stays: stays, changes: changes)
                    for j in [i % w + 1 < w ? i + 1 : -1, i / w + 1 < h ? i + w : -1] where j >= 0 && own[j] >= 0 {
                        let l = Int(own[j])
                        let both = seam(i, j, chosen[k], chosen[l]), first = seam(i, j, m, chosen[l]), second = seam(i, j, chosen[k], m)
                        // Parted as they are, some of it is paid for whichever way it goes.
                        // (Kolmogorov and Zabih's way of writing it as prices of one and edges.)
                        // stays+stays = both, changes+changes = 0
                        cut.point(k, stays: 0, changes: first - both)
                        cut.point(l, stays: 0, changes: -first)
                        let edge = max(0, first + second - both)
                        cut.pair(k, l, changesAlone: 0, otherAlone: edge)
                    }
                }
                guard any else { continue }
                let change = cut.solved()
                for k in 0..<n where change[k] && chosen[k] != m { chosen[k] = m; changed += 1 }
            }
            if changed * 200 < n { break }
        }
        var out = [Int32](repeating: -1, count: w * h)
        for k in 0..<n {
            let i = points[k], x = i % w + moves[chosen[k]].dx, y = i / w + moves[chosen[k]].dy
            if x >= 0, y >= 0, x < w, y < h, gap[y * w + x] == 0 { out[i] = Int32(y * w + x) }
        }
        return out
    }
}
