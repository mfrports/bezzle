/// A part of a picture looked at on its own: a hole, or several near each other, with enough
/// round it to tell what belongs there.
struct Window: Equatable {
    var x: Int, y: Int, w: Int, h: Int

    /// The windows that cover every hole of `hole`.
    static func covering(_ hole: [UInt8], _ w: Int, _ h: Int) -> [Window] {
        var boxes = pieces(hole, w, h)
        // Holes seen in each other's windows are filled together.
        var joined = true
        while joined {
            joined = false
            search: for a in boxes.indices {
                for b in boxes.indices where b != a && boxes[a].widened(in: w, h).meets(boxes[b]) {
                    boxes[a] = boxes[a].with(boxes[b])
                    boxes.remove(at: b)
                    joined = true
                    break search
                }
            }
        }
        return boxes.map { $0.widened(in: w, h) }
    }

    private func meets(_ o: Window) -> Bool { x < o.x + o.w && o.x < x + w && y < o.y + o.h && o.y < y + h }

    private func with(_ o: Window) -> Window {
        let l = min(x, o.x), t = min(y, o.y)
        return Window(x: l, y: t, w: max(x + w, o.x + o.w) - l, h: max(y + h, o.y + o.h) - t)
    }

    /// This hole with what is looked at round it: as much again, nearly square where the picture
    /// allows it, and no less than a network takes.
    private func widened(in pw: Int, _ ph: Int) -> Window {
        func span(_ at: Int, _ size: Int, _ wanted: Int, _ all: Int) -> (Int, Int) {
            let n = min(all, max(size, wanted))
            return (min(max(0, at + size / 2 - n / 2), all - n), n)
        }
        let wanted = max(Inpainter.side, max(w, h) * 2)
        let (nx, nw) = span(x, w, wanted, pw), (ny, nh) = span(y, h, wanted, ph)
        return Window(x: nx, y: ny, w: nw, h: nh)
    }

    /// The frames of the parts the hole is in, parts that touch or nearly do taken as one.
    private static func pieces(_ hole: [UInt8], _ w: Int, _ h: Int) -> [Window] {
        // Looked at in squares of a few pixels, which is near enough and quick.
        let step = max(1, max(w, h) / 256), gw = (w + step - 1) / step, gh = (h + step - 1) / step
        var cells = [Bool](repeating: false, count: gw * gh)
        hole.withUnsafeBufferPointer { p in
            for y in 0..<h { for x in 0..<w where p[y * w + x] > 0 { cells[y / step * gw + x / step] = true } }
        }
        var out: [Window] = [], stack: [Int] = []
        for start in cells.indices where cells[start] {
            cells[start] = false
            stack = [start]
            var l = gw, t = gh, r = 0, b = 0
            while let i = stack.popLast() {
                let x = i % gw, y = i / gw
                l = min(l, x); r = max(r, x); t = min(t, y); b = max(b, y)
                for yy in max(0, y - 1)...min(gh - 1, y + 1) {
                    for xx in max(0, x - 1)...min(gw - 1, x + 1) where cells[yy * gw + xx] { cells[yy * gw + xx] = false; stack.append(yy * gw + xx) }
                }
            }
            let x = l * step, y = t * step
            out.append(Window(x: x, y: y, w: min(w, (r + 1) * step) - x, h: min(h, (b + 1) * step) - y))
        }
        return out
    }
}
