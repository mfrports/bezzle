import CoreGraphics
import CoreML
import CoreVideo
import Foundation
import Inpainter

/// Makes the background of a picture whole behind its subject: where the subject was cut out
/// (`CutoutMaker`), what could have been behind it is filled in, from the rest of the picture.
/// The other half of splitting a picture in two.
///
/// The filling is the `Inpainter` package's, which plans it by a small network that comes with
/// the app (`BackgroundModel`). Everything but the place of the subject stays as it was.
nonisolated enum BackgroundMaker {
    /// How solid the cutout must be somewhere for the place to count as the subject's, and how
    /// far round it is filled in as well, as a share of the longer side: the shadow where it
    /// stands, and the light and colour it leaves on what is right behind it. Measured: with
    /// half as much, both stay behind as smudges.
    static let least: UInt8 = 8, round = 0.011

    /// `picture` without what `cutout` shows of it, in the picture's size and colours.
    static func fill(_ picture: CGImage, without cutout: CGImage, structure: Inpainter.Structure? = nil) throws -> CGImage {
        let w = picture.width, h = picture.height
        let space = picture.colorSpace.flatMap { $0.model == .rgb ? $0 : nil } ?? CGColorSpace(name: CGColorSpace.sRGB)!
        guard w > 0, h > 0, var pixels = drawn(picture, w, h, space), let cut = drawn(cutout, w, h, space) else { throw CutoutMaker.Failure.unreadable }
        var hole = [UInt8](repeating: 0, count: w * h)
        for i in 0..<w * h where cut[i * 4 + 3] >= least { hole[i] = 255 }
        hole = spread(hole, w, h, by: max(3, Int(Double(max(w, h)) * round)))

        // What the picture has see-through of its own stays so, and the subject's place in it
        // becomes as see-through as what lies round it.
        let clear = (0..<w * h).contains { pixels[$0 * 4 + 3] < 255 }
        var known = 0, through = 0
        for i in 0..<w * h where hole[i] == 0 {
            known += 1
            if pixels[i * 4 + 3] < 128 { through += 1 }
        }
        guard known * 50 >= w * h else { throw CutoutMaker.Failure.noBackground }
        if clear, through * 2 > known {
            for i in 0..<w * h where hole[i] > 0 { for k in 0..<4 { pixels[i * 4 + k] = 0 } }
        } else {
            pixels = Inpainter.fill(Bitmap(width: w, height: h, pixels: pixels), hole: hole, structure: structure).pixels
            if clear { for i in 0..<w * h where hole[i] > 0 { pixels[i * 4 + 3] = 255 } }
        }

        guard let provider = CGDataProvider(data: Data(pixels) as CFData),
              let image = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4, space: space,
                                  bitmapInfo: CGBitmapInfo(rawValue: (clear ? CGImageAlphaInfo.premultipliedLast : .noneSkipLast).rawValue),
                                  provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
        else { throw CutoutMaker.Failure.unreadable }
        return image
    }

    private static func drawn(_ image: CGImage, _ w: Int, _ h: Int, _ space: CGColorSpace) -> [UInt8]? {
        var bytes = [UInt8](repeating: 0, count: w * h * 4)
        let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard let ctx = CGContext(data: buffer.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                      space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
            return true
        }
        return drawn ? bytes : nil
    }

    /// `hole` made larger by `by` pixels every way.
    static func spread(_ hole: [UInt8], _ w: Int, _ h: Int, by: Int) -> [UInt8] {
        var across = hole, out = hole
        hole.withUnsafeBufferPointer { from in
            across.withUnsafeMutableBufferPointer { to in
                for y in 0..<h {
                    // How many pixels ago, and from the other side how many ahead, it last was.
                    var since = by + 1
                    for x in 0..<w { since = from[y * w + x] > 0 ? 0 : since + 1; to[y * w + x] = since <= by ? 255 : 0 }
                    since = by + 1
                    for x in stride(from: w - 1, through: 0, by: -1) { since = from[y * w + x] > 0 ? 0 : since + 1; if since <= by { to[y * w + x] = 255 } }
                }
            }
        }
        across.withUnsafeBufferPointer { from in
            out.withUnsafeMutableBufferPointer { to in
                var since = [Int](repeating: by + 1, count: w)
                for y in 0..<h { for x in 0..<w { since[x] = from[y * w + x] > 0 ? 0 : since[x] + 1; to[y * w + x] = since[x] <= by ? 255 : 0 } }
                since = [Int](repeating: by + 1, count: w)
                for y in stride(from: h - 1, through: 0, by: -1) {
                    for x in 0..<w { since[x] = from[y * w + x] > 0 ? 0 : since[x] + 1; if since[x] <= by { to[y * w + x] = 255 } }
                }
            }
        }
        return out
    }
}

/// The network that says roughly what is behind a subject: LaMa (Suvorov et al., Apache 2.0
/// licence), converted to Core ML with its weights kept to 8 bits (Scripts/background-fill).
///
/// It runs on the processor: half a second there, with no wait for the GPU to be made ready the
/// first time, and the same answer on every Mac. It is read in again for each picture, which
/// takes a fiftieth of a second, so nothing of it is held in between.
nonisolated final class BackgroundModel: @unchecked Sendable {
    /// Which model and filling this is. Backgrounds are named for it, so a new one fills
    /// pictures afresh rather than finding the old one's.
    static let version = 1

    private let model: MLModel

    /// The compiled model (`.mlmodelc`) at `url`.
    init(contentsOf url: URL) throws {
        let configuration = MLModelConfiguration()
        configuration.computeUnits = .cpuOnly
        model = try MLModel(contentsOf: url, configuration: configuration)
    }

    /// The model that comes with the app; none in a test run, which fills without one.
    static func bundled() -> BackgroundModel? {
        guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil,
              let url = Bundle.main.url(forResource: "LaMa", withExtension: "mlmodelc") else { return nil }
        return try? BackgroundModel(contentsOf: url)
    }

    /// `picture`, `Inpainter.side` pixels square, with its hole filled in.
    func filled(_ picture: Bitmap, _ hole: [UInt8]) -> Bitmap? {
        let n = Inpainter.side
        var made: CVPixelBuffer?
        CVPixelBufferCreate(nil, n, n, kCVPixelFormatType_32BGRA, nil, &made)
        guard picture.width == n, picture.height == n, hole.count == n * n, let buffer = made,
              let gap = try? MLMultiArray(shape: [1, 1, n as NSNumber, n as NSNumber], dataType: .float32) else { return nil }
        CVPixelBufferLockBaseAddress(buffer, [])
        if let base = CVPixelBufferGetBaseAddress(buffer)?.assumingMemoryBound(to: UInt8.self) {
            let row = CVPixelBufferGetBytesPerRow(buffer)
            for y in 0..<n {
                for x in 0..<n {
                    let i = (y * n + x) * 4, o = y * row + x * 4
                    base[o] = picture.pixels[i + 2]
                    base[o + 1] = picture.pixels[i + 1]
                    base[o + 2] = picture.pixels[i]
                    base[o + 3] = 255
                }
            }
        }
        CVPixelBufferUnlockBaseAddress(buffer, [])
        gap.withUnsafeMutableBufferPointer(ofType: Float.self) { values, _ in for i in 0..<n * n { values[i] = hole[i] > 0 ? 1 : 0 } }
        let asked = ["image": MLFeatureValue(pixelBuffer: buffer), "hole": MLFeatureValue(multiArray: gap)]
        guard let input = try? MLDictionaryFeatureProvider(dictionary: asked), let output = try? model.prediction(from: input),
              let filled = output.featureValue(for: "filled")?.imageBufferValue else { return nil }
        CVPixelBufferLockBaseAddress(filled, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(filled, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(filled)?.assumingMemoryBound(to: UInt8.self) else { return nil }
        let row = CVPixelBufferGetBytesPerRow(filled)
        var out = [UInt8](repeating: 255, count: n * n * 4)
        for y in 0..<n {
            for x in 0..<n {
                let i = (y * n + x) * 4, o = y * row + x * 4
                out[i] = base[o + 2]
                out[i + 1] = base[o + 1]
                out[i + 2] = base[o]
            }
        }
        return Bitmap(width: n, height: n, pixels: out)
    }
}
