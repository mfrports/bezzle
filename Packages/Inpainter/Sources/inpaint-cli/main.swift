import CoreGraphics
import CoreML
import Foundation
import ImageIO
import Inpainter
import UniformTypeIdentifiers

// inpaint-cli fill <picture> <hole.png> <out.png> [--model <LaMa>] [--set name=value,…]
//   Fills the picture where the hole's picture is light (more than 3 % white).

func read(_ path: String) -> CGImage {
    guard let file = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil), let image = CGImageSourceCreateImageAtIndex(file, 0, nil) else { fatalError("cannot read \(path)") }
    return image
}

func bitmap(_ image: CGImage, _ w: Int, _ h: Int) -> Bitmap {
    var px = [UInt8](repeating: 0, count: w * h * 4)
    px.withUnsafeMutableBytes { buffer in
        let ctx = CGContext(data: buffer.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: image.colorSpace?.model == .rgb ? image.colorSpace! : CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    }
    return Bitmap(width: w, height: h, pixels: px)
}

func write(_ b: Bitmap, _ path: String) {
    let image = CGImage(width: b.width, height: b.height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: b.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data(b.pixels) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    let out = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(out, image, nil)
    CGImageDestinationFinalize(out)
}

func network(_ path: String) throws -> Inpainter.Structure {
    let url = URL(fileURLWithPath: path), began = Date()
    // On the processor, as the app runs it: quick enough, and the same on every Mac.
    let configuration = MLModelConfiguration()
    configuration.computeUnits = .cpuOnly
    let model = try MLModel(contentsOf: url.pathExtension == "mlpackage" ? MLModel.compileModel(at: url) : url, configuration: configuration)
    print("model ready in", String(format: "%.2f s", Date().timeIntervalSince(began)))
    return { picture, hole in
        let n = Inpainter.side
        var buffer: CVPixelBuffer?
        CVPixelBufferCreate(nil, n, n, kCVPixelFormatType_32BGRA, nil, &buffer)
        guard let buffer, let gap = try? MLMultiArray(shape: [1, 1, n as NSNumber, n as NSNumber], dataType: .float32) else { return nil }
        CVPixelBufferLockBaseAddress(buffer, [])
        let base = CVPixelBufferGetBaseAddress(buffer)!.assumingMemoryBound(to: UInt8.self), row = CVPixelBufferGetBytesPerRow(buffer)
        for y in 0..<n { for x in 0..<n { let i = (y * n + x) * 4, o = y * row + x * 4; base[o] = picture.pixels[i + 2]; base[o + 1] = picture.pixels[i + 1]; base[o + 2] = picture.pixels[i]; base[o + 3] = 255 } }
        CVPixelBufferUnlockBaseAddress(buffer, [])
        let g = gap.dataPointer.assumingMemoryBound(to: Float.self)
        for i in 0..<n * n { g[i] = hole[i] > 0 ? 1 : 0 }
        guard let got = try? model.prediction(from: MLDictionaryFeatureProvider(dictionary: ["image": MLFeatureValue(pixelBuffer: buffer), "hole": MLFeatureValue(multiArray: gap)])),
              let made = got.featureValue(for: "filled")?.imageBufferValue else { return nil }
        CVPixelBufferLockBaseAddress(made, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(made, .readOnly) }
        let from = CVPixelBufferGetBaseAddress(made)!.assumingMemoryBound(to: UInt8.self), step = CVPixelBufferGetBytesPerRow(made)
        var out = [UInt8](repeating: 255, count: n * n * 4)
        for y in 0..<n { for x in 0..<n { let i = (y * n + x) * 4, o = y * step + x * 4; out[i] = from[o + 2]; out[i + 1] = from[o + 1]; out[i + 2] = from[o] } }
        return Bitmap(width: n, height: n, pixels: out)
    }
}

var args = Array(CommandLine.arguments.dropFirst())
func option(_ name: String) -> String? {
    guard let i = args.firstIndex(of: name), i + 1 < args.count else { return nil }
    let v = args[i + 1]
    args.removeSubrange(i...i + 1)
    return v
}
var tuning = Inpainter.Tuning()
for pair in (option("--set") ?? "").split(separator: ",") {
    let kv = pair.split(separator: "="), v = Float(kv[1])!
    switch kv[0] {
    case "side": tuning.side = Int(v)
    case "moves": tuning.moves = Int(v)
    case "sweeps": tuning.sweeps = Int(v)
    case "looks": tuning.looks = v
    case "focus": tuning.focus = v
    case "seam": tuning.seam = v
    case "largest": tuning.largest = Int(v)
    default: fatalError("no such setting: \(kv[0])")
    }
}
let model = try option("--model").map(network)
guard args.count >= 4, args[0] == "fill", (args.count - 1) % 3 == 0 else { print("inpaint-cli fill <picture> <hole.png> <out.png> … [--model <LaMa>] [--set name=value,…]"); exit(1) }
for k in stride(from: 1, to: args.count, by: 3) {
    let image = read(args[k]), w = image.width, h = image.height
    let picture = bitmap(image, w, h), light = bitmap(read(args[k + 1]), w, h)
    let hole = (0..<w * h).map { light.pixels[$0 * 4] > 8 ? UInt8(255) : 0 }
    let began = Date()
    let made = Inpainter.fill(picture, hole: hole, structure: model, tuning: tuning)
    print(args[k + 2], "\(w) × \(h)", String(format: "%.2f s", Date().timeIntervalSince(began)))
    write(made, args[k + 2])
}
