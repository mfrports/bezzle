import XCTest
@testable import Inpainter

final class InpainterTests: XCTestCase {
    /// A picture `w` × `h` of what `colour` says at each place.
    private func picture(_ w: Int, _ h: Int, _ colour: (Int, Int) -> (Int, Int, Int)) -> Bitmap {
        var px = [UInt8](repeating: 255, count: w * h * 4)
        for y in 0..<h { for x in 0..<w { let c = colour(x, y), i = (y * w + x) * 4; px[i] = UInt8(c.0); px[i + 1] = UInt8(c.1); px[i + 2] = UInt8(c.2) } }
        return Bitmap(width: w, height: h, pixels: px)
    }

    private func hole(_ w: Int, _ h: Int, _ inside: (Int, Int) -> Bool) -> [UInt8] {
        (0..<w * h).map { inside($0 % w, $0 / w) ? 255 : 0 }
    }

    /// How far off `made` is from `truth` in the hole, on average.
    private func off(_ made: Bitmap, _ truth: Bitmap, _ hole: [UInt8]) -> Double {
        var sum = 0, n = 0
        for i in hole.indices where hole[i] > 0 { for k in 0..<3 { sum += abs(Int(made.pixels[i * 4 + k]) - Int(truth.pixels[i * 4 + k])); n += 1 } }
        return n > 0 ? Double(sum) / Double(n) : 0
    }

    /// Grain that is the same each time.
    private func grain(_ x: Int, _ y: Int) -> Int { Int((UInt32(truncatingIfNeeded: x &* 374761393 &+ y &* 668265263) &* 1274126177) >> 24) % 41 - 20 }

    func testOnlyTheHoleChanges() {
        let w = 700, h = 500
        let was = picture(w, h) { x, y in (80 + x / 8, 120 + self.grain(x, y), 200 - y / 8) }
        let gap = hole(w, h) { x, y in hypot(Double(x - 350), Double(y - 250)) < 90 }
        let made = Inpainter.fill(was, hole: gap)
        for i in gap.indices where gap[i] == 0 { XCTAssertEqual(Array(made.pixels[i * 4..<i * 4 + 4]), Array(was.pixels[i * 4..<i * 4 + 4])) }
    }

    func testAnEvenRunOfColourRunsOn() {
        let w = 600, h = 420
        let truth = picture(w, h) { x, y in (40 + x / 5, 90 + y / 6, 180) }
        let gap = hole(w, h) { x, y in abs(x - 300) < 80 && abs(y - 210) < 70 }
        var was = truth
        for i in gap.indices where gap[i] > 0 { was.pixels[i * 4] = 255; was.pixels[i * 4 + 1] = 0; was.pixels[i * 4 + 2] = 0 }
        XCTAssertLessThan(off(Inpainter.fill(was, hole: gap), truth, gap), 4)
    }

    func testStripesRunOnThroughTheHole() {
        let w = 640, h = 480
        let truth = picture(w, h) { x, _ in x / 16 % 2 == 0 ? (210, 200, 180) : (60, 70, 90) }
        let gap = hole(w, h) { x, y in hypot(Double(x - 320), Double(y - 240)) < 70 }
        var was = truth
        for i in gap.indices where gap[i] > 0 { was.pixels[i * 4] = 0; was.pixels[i * 4 + 1] = 255; was.pixels[i * 4 + 2] = 0 }
        // The network knows where the stripes run, at its size; the pieces make them sharp.
        let made = Inpainter.fill(was, hole: gap) { picture, hole in
            var out = picture
            for i in hole.indices where hole[i] > 0 {
                // The window it sees is the whole height, square, from the middle.
                let n = Inpainter.side, x = (i % n * 512 + n / 2) / n + 64, y = min(h - 1, i / n * h / n)
                for k in 0..<3 { out.pixels[i * 4 + k] = truth.pixels[(y * w + x) * 4 + k] }
            }
            return out
        }
        XCTAssertLessThan(off(made, truth, gap), 6)
    }

    func testTheFillHasThePicturesGrain() {
        let w = 640, h = 480
        let truth = picture(w, h) { x, y in let g = self.grain(x, y); return (130 + g, 130 + g, 130 + g) }
        let gap = hole(w, h) { x, y in hypot(Double(x - 320), Double(y - 240)) < 100 }
        let made = Inpainter.fill(truth, hole: gap)
        func rough(_ p: Bitmap) -> Double {
            var sum = 0.0, n = 0.0
            for y in 170..<310 { for x in 250..<390 { let i = (y * w + x) * 4; let d = Double(p.pixels[i]) - Double(p.pixels[i + 4]); sum += d * d; n += 1 } }
            return (sum / n).squareRoot()
        }
        XCTAssertGreaterThan(rough(made), rough(truth) * 0.6)
    }

    /// Also where the hole lies at the picture's edge: what is read there is the picture's own.
    func testTheSameEveryTime() {
        let w = 600, h = 400
        let was = picture(w, h) { x, y in (100 + self.grain(x, y), x / 3, y / 2) }
        for gap in [hole(w, h) { x, y in abs(x - 250) < 60 && y > 250 }, hole(w, h) { x, y in hypot(Double(x - 560), Double(y - 60)) < 130 }] {
            let first = Inpainter.fill(was, hole: gap).pixels
            for _ in 0..<12 { XCTAssertTrue(Inpainter.fill(was, hole: gap).pixels == first, "filled otherwise than before") }
        }
    }

    /// Nothing of what is to be gone comes back, however bright it was.
    func testNothingOfTheSubjectIsLeft() {
        let w = 640, h = 480
        let gap = hole(w, h) { x, y in hypot(Double(x - 320), Double(y - 240)) < 110 }
        let was = picture(w, h) { x, y in
            let g = self.grain(x, y)
            return gap[y * w + x] > 0 ? (255, 0, 255) : (60 + g, 120 + g, 60 + g)
        }
        let made = Inpainter.fill(was, hole: gap)
        for i in gap.indices where gap[i] > 0 {
            guard made.pixels[i * 4] > 110 || made.pixels[i * 4 + 1] < 70 else { continue }
            return XCTFail("\(i % w), \(i / w) is \(made.pixels[i * 4..<i * 4 + 3])")
        }
    }

    /// The network is asked with the hole as it is, and what it says is what the fill looks like.
    func testTheStructureIsFollowed() {
        let w = 600, h = 600
        // Stripes running down in the upper half and across in the lower, the hole hiding where
        // one becomes the other: only the network knows.
        func down(_ x: Int, _ y: Int) -> Int { x / 12 % 2 == 0 ? 200 : 60 }
        func across(_ x: Int, _ y: Int) -> Int { y / 12 % 2 == 0 ? 200 : 60 }
        let was = picture(w, h) { x, y in let v = y < 300 ? down(x, y) : across(x, y); return (v, v, v) }
        let gap = hole(w, h) { x, y in abs(x - 300) < 100 && abs(y - 300) < 100 }
        var asked = 0
        /// How much more the middle of the hole changes across than down, once `says` was heard.
        func lean(_ says: @escaping (Int, Int) -> Int) -> Double {
            let made = Inpainter.fill(was, hole: gap) { picture, hole in
                asked += 1
                let n = Inpainter.side
                XCTAssertEqual(picture.width, n)
                XCTAssertEqual(hole.count, n * n)
                XCTAssertGreaterThan(hole[n / 2 * n + n / 2], 0)
                var out = picture
                // The window is the whole picture, at the network's size.
                for i in hole.indices where hole[i] > 0 { for k in 0..<3 { out.pixels[i * 4 + k] = UInt8(says(i % n * w / n, i / n * h / n)) } }
                return out
            }
            var x = 0, y = 0
            for yy in 240..<360 {
                for xx in 240..<360 {
                    let i = (yy * w + xx) * 4
                    x += abs(Int(made.pixels[i]) - Int(made.pixels[i + 4]))
                    y += abs(Int(made.pixels[i]) - Int(made.pixels[i + w * 4]))
                }
            }
            return Double(x - y) / Double(x + y)
        }
        XCTAssertGreaterThan(lean(down), 0.6)
        XCTAssertLessThan(lean(across), -0.6)
        XCTAssertEqual(asked, 2)
    }

    func testHolesFarApartAreFilledEachOnItsOwn() {
        let w = 2400, h = 600
        let truth = picture(w, h) { x, _ in x < 1200 ? (200, 60, 60) : (60, 60, 200) }
        let gap = hole(w, h) { x, y in (abs(x - 200) < 40 || abs(x - 2200) < 40) && abs(y - 300) < 40 }
        XCTAssertEqual(Window.covering(gap, w, h).count, 2)
        XCTAssertLessThan(off(Inpainter.fill(truth, hole: gap), truth, gap), 2)
    }

    /// At the picture's edge no square fits, and what is there comes from the nearest that does.
    func testAHoleAtTheEdgeIsFilledToTheLastRow() {
        let w = 700, h = 500
        let truth = picture(w, h) { x, y in (120 + self.grain(x / 3, y / 3), 130, 140) }
        let gap = hole(w, h) { x, y in abs(x - 350) < 90 && y > 300 }
        var was = truth
        for i in gap.indices where gap[i] > 0 { was.pixels[i * 4] = 255; was.pixels[i * 4 + 1] = 0; was.pixels[i * 4 + 2] = 0 }
        let made = Inpainter.fill(was, hole: gap)
        for y in h - 5..<h { for x in 270..<430 { let i = (y * w + x) * 4; XCTAssertEqual(Double(made.pixels[i + 1]), 130, accuracy: 12); XCTAssertLessThan(made.pixels[i], 170) } }
    }

    func testALargePictureIsFilledFromItsOwnPixels() {
        let w = 3200, h = 2200
        let truth = picture(w, h) { x, y in let g = self.grain(x, y); return (130 + g, 130 + g, 130 + g) }
        let gap = hole(w, h) { x, y in hypot(Double(x - 1600), Double(y - 1100)) < 700 }
        let made = Inpainter.fill(truth, hole: gap)
        var sum = 0.0, n = 0.0
        for x in 1300..<1900 { let i = (1100 * w + x) * 4; let d = Double(made.pixels[i]) - Double(made.pixels[i + 4]); sum += d * d; n += 1 }
        // As rough as it was: worked out at half the size, it would be half as rough or less.
        XCTAssertGreaterThan((sum / n).squareRoot(), 10)
    }

    func testSmallAndOddPictures() {
        for (w, h) in [(1, 1), (2, 3), (6, 5), (7, 7), (40, 27), (900, 12)] {
            let was = picture(w, h) { x, y in (x % 256, y % 256, 90) }
            for gap in [hole(w, h) { _, _ in true }, hole(w, h) { _, _ in false }, hole(w, h) { x, _ in x * 3 >= w && x * 3 < w * 2 }] {
                XCTAssertEqual(Inpainter.fill(was, hole: gap).pixels.count, w * h * 4)
            }
        }
    }
}
