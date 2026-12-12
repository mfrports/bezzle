import Dispatch
import Foundation

/// Colours, red, green and blue from 0 to 1, a pixel each.
final class Grid: @unchecked Sendable {
    let w: Int, h: Int
    let p: UnsafeMutablePointer<SIMD4<Float>>
    var count: Int { w * h }

    init(_ w: Int, _ h: Int) {
        self.w = w; self.h = h
        p = .allocate(capacity: w * h)
        p.initialize(repeating: .zero, count: w * h)
    }

    deinit { p.deallocate() }

    /// A part of a picture, each `shrink` × `shrink` pixels of it as one, their mean.
    convenience init(_ picture: Bitmap, _ window: Window, shrink: Int = 1) {
        self.init((window.w + shrink - 1) / shrink, (window.h + shrink - 1) / shrink)
        let p = p, w = w
        picture.pixels.withUnsafeBufferPointer { px in
            rows(h) { y in
                for x in 0..<w {
                    var sum = SIMD4<Float>.zero, n: Float = 0
                    for yy in y * shrink ..< min(window.h, (y + 1) * shrink) {
                        for xx in x * shrink ..< min(window.w, (x + 1) * shrink) {
                            let i = ((yy + window.y) * picture.width + xx + window.x) * 4
                            sum += SIMD4(Float(px[i]), Float(px[i + 1]), Float(px[i + 2]), 0)
                            n += 1
                        }
                    }
                    p[y * w + x] = sum / (n * 255)
                }
            }
        }
    }

    /// The colour at pixel x, y of a picture `times` as large, between the pixels here.
    func between(_ x: Int, _ y: Int, _ times: Int) -> SIMD4<Float> {
        let fx = min(max((Float(x) + 0.5) / Float(times) - 0.5, 0), Float(w - 1)), fy = min(max((Float(y) + 0.5) / Float(times) - 0.5, 0), Float(h - 1))
        let x0 = Int(fx), y0 = Int(fy), x1 = min(x0 + 1, w - 1), y1 = min(y0 + 1, h - 1), tx = fx - Float(x0), ty = fy - Float(y0)
        let top = p[y0 * w + x0] * (1 - tx) + p[y0 * w + x1] * tx, low = p[y1 * w + x0] * (1 - tx) + p[y1 * w + x1] * tx
        return top * (1 - ty) + low * ty
    }

    var bitmap: Bitmap {
        var out = [UInt8](repeating: 255, count: count * 4)
        for i in 0..<count { for k in 0..<3 { out[i * 4 + k] = UInt8(min(max(p[i][k], 0), 1) * 255 + 0.5) } }
        return Bitmap(width: w, height: h, pixels: out)
    }

    /// At `nw` × `nh`: made smaller, each pixel is the mean of what it covers, parts of pixels
    /// counted; made larger, it lies between its neighbours in a smooth run.
    func resized(_ nw: Int, _ nh: Int) -> Grid {
        if nw == w && nh == h { return self }
        let mid = Grid(nw, h), out = Grid(nw, nh)
        let across = Taps(w, nw), down = Taps(h, nh), w = w, p = p
        rows(h) { y in
            for x in 0..<nw {
                var sum = SIMD4<Float>.zero
                for k in across.start[x]..<across.start[x + 1] { sum += p[y * w + across.at[k]] * across.weight[k] }
                mid.p[y * nw + x] = sum
            }
        }
        rows(nh) { y in
            let line = out.p + y * nw
            for k in down.start[y]..<down.start[y + 1] {
                let from = mid.p + down.at[k] * nw, weight = down.weight[k]
                for x in 0..<nw { line[x] += from[x] * weight }
            }
        }
        return out
    }
}

extension Grid {
    /// What surrounds `hole` run on into it, evened out.
    func runningOn(_ hole: Mask) -> Grid {
        // Made smaller until no hole is left, each step keeping the mean of what is known; then
        // back up, each size taking what it lacks from the one below.
        var colours = [self], known = [Mask(w, h)]
        for i in 0..<count { known[0].p[i] = hole.p[i] > 0 ? 0 : 1 }
        while max(colours.last!.w, colours.last!.h) > 1 {
            let c = colours.last!, k = known.last!, w = (c.w + 1) / 2, h = (c.h + 1) / 2
            let nc = Grid(w, h), nk = Mask(w, h)
            for y in 0..<h {
                for x in 0..<w {
                    var sum = SIMD4<Float>.zero, weight: Float = 0
                    for yy in y * 2 ..< min(y * 2 + 2, c.h) {
                        for xx in x * 2 ..< min(x * 2 + 2, c.w) { let i = yy * c.w + xx; sum += c.p[i] * k.p[i]; weight += k.p[i] }
                    }
                    if weight > 0 { nc.p[y * w + x] = sum / weight; nk.p[y * w + x] = min(1, weight) }
                }
            }
            colours.append(nc)
            known.append(nk)
        }
        var out = colours.last!
        for k in stride(from: colours.count - 2, through: 0, by: -1) {
            let up = out.resized(colours[k].w, colours[k].h), next = Grid(up.w, up.h)
            for i in 0..<up.count { let a = known[k].p[i]; next.p[i] = colours[k].p[i] * a + up.p[i] * (1 - a) }
            out = next
        }
        return out
    }

    /// Each pixel the mean of the three by three round it.
    func softer() -> Grid {
        let mid = Grid(w, h), out = Grid(w, h), w = w, h = h, p = p
        rows(h) { y in for x in 0..<w { mid.p[y * w + x] = (p[y * w + max(0, x - 1)] + p[y * w + x] + p[y * w + min(w - 1, x + 1)]) / 3 } }
        rows(h) { y in for x in 0..<w { out.p[y * w + x] = (mid.p[max(0, y - 1) * w + x] + mid.p[y * w + x] + mid.p[min(h - 1, y + 1) * w + x]) / 3 } }
        return out
    }
}

/// Which pixels of a line `from` long make each pixel of one `to` long, and how much of each.
private struct Taps {
    var start: [Int] = [0], at: [Int] = [], weight: [Float] = []

    init(_ from: Int, _ to: Int) {
        let ratio = Double(from) / Double(to)
        for i in 0..<to {
            var taps: [(Int, Double)] = []
            if ratio > 1 {
                let a = Double(i) * ratio, b = a + ratio
                for j in Int(a)..<min(from, Int(b.rounded(.up))) { taps.append((j, min(b, Double(j + 1)) - max(a, Double(j)))) }
            } else {
                // Catmull and Rom's curve through four neighbours.
                let c = (Double(i) + 0.5) * ratio - 0.5, f = c.rounded(.down), t = c - f
                let weights = [((-t + 2) * t - 1) * t / 2, ((3 * t - 5) * t * t + 2) / 2, ((-3 * t + 4) * t + 1) * t / 2, (t - 1) * t * t / 2]
                for (k, v) in weights.enumerated() { taps.append((min(max(Int(f) + k - 1, 0), from - 1), v)) }
            }
            let sum = taps.reduce(0) { $0 + $1.1 }
            for (j, v) in taps { at.append(j); weight.append(Float(v / sum)) }
            start.append(at.count)
        }
    }
}

/// A value a pixel.
final class Mask: @unchecked Sendable {
    let w: Int, h: Int
    let p: UnsafeMutablePointer<Float>
    var count: Int { w * h }

    init(_ w: Int, _ h: Int) {
        self.w = w; self.h = h
        p = .allocate(capacity: w * h)
        p.initialize(repeating: 0, count: w * h)
    }

    deinit { p.deallocate() }

    /// A part of a picture's hole, each `shrink` × `shrink` pixels of it as one.
    convenience init(_ hole: [UInt8], _ width: Int, _ window: Window, shrink: Int = 1) {
        self.init((window.w + shrink - 1) / shrink, (window.h + shrink - 1) / shrink)
        for y in 0..<window.h { for x in 0..<window.w where hole[(y + window.y) * width + x + window.x] > 0 { p[y / shrink * w + x / shrink] = 1 } }
    }

    /// Made smaller, a pixel that holds any of the hole is of the hole.
    func resized(_ nw: Int, _ nh: Int) -> Mask {
        if nw == w && nh == h { return self }
        let out = Mask(nw, nh)
        for y in 0..<nh {
            let ya = y * h / nh, yb = max(ya + 1, min(h, ((y + 1) * h + nh - 1) / nh))
            for x in 0..<nw {
                let xa = x * w / nw, xb = max(xa + 1, min(w, ((x + 1) * w + nw - 1) / nw))
                search: for yy in ya..<yb { for xx in xa..<xb where p[yy * w + xx] > 0 { out.p[y * nw + x] = 1; break search } }
            }
        }
        return out
    }

    /// 1 wherever there is any of it within `r` pixels across and down.
    func spread(_ r: Int) -> Mask {
        let mid = Mask(w, h), out = Mask(w, h), w = w, h = h
        for y in 0..<h {
            var last = -r - 1
            for x in 0..<w { if p[y * w + x] > 0 { last = x }; if x - last <= r { mid.p[y * w + x] = 1 } }
            last = w + r + 1
            for x in stride(from: w - 1, through: 0, by: -1) { if p[y * w + x] > 0 { last = x }; if last - x <= r { mid.p[y * w + x] = 1 } }
        }
        for x in 0..<w {
            var last = -r - 1
            for y in 0..<h { if mid.p[y * w + x] > 0 { last = y }; if y - last <= r { out.p[y * w + x] = 1 } }
            last = h + r + 1
            for y in stride(from: h - 1, through: 0, by: -1) { if mid.p[y * w + x] > 0 { last = y }; if last - y <= r { out.p[y * w + x] = 1 } }
        }
        return out
    }
}

/// `body` for each of `n` rows, shared out among the processor's cores.
func rows(_ n: Int, _ body: (Int) -> Void) {
    guard n > 0 else { return }
    let pieces = min(n, 64)
    withoutActuallyEscaping(body) { body in
        let work = Work(body: body)
        DispatchQueue.concurrentPerform(iterations: pieces) { c in for y in n * c / pieces ..< n * (c + 1) / pieces { work.body(y) } }
    }
}

private struct Work: @unchecked Sendable { let body: (Int) -> Void }
