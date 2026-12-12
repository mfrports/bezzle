import Testing
import AppKit
import ImageIO
import UniformTypeIdentifiers
@testable import Bezzle

/// Splitting a picture in two layers: its subject cut out, and its background with the subject
/// gone. The design looks as it did, it is one step to undo, and everything that hung on the
/// layer stays where it belongs.
@MainActor
struct SplitTests {
    private static func write(_ image: CGImage, to url: URL, as type: UTType) throws {
        let out = try #require(CGImageDestinationCreateWithURL(url as CFURL, type.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(out, image, [kCGImageDestinationLossyCompressionQuality: 0.95] as CFDictionary)
        #expect(CGImageDestinationFinalize(out))
    }

    /// A design with the ball of `CutoutTests` filling a 200 × 150 layer "Photo", 50 in from its
    /// artboard's corner, which `change` then changes.
    private func design(_ picture: CGImage = CutoutTests.ball(), as type: UTType = .png, _ change: (inout Node) -> Void = { _ in }) throws -> (DocumentStore, UndoManager, UUID) {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("BezzleTests-\(UUID().uuidString).bezzle")
        let name = type == .png ? "photo.png" : "photo.jpg"
        var photo = CanvasTests.rect("Photo", CGRect(x: 50, y: 50, width: 200, height: 150))
        photo.fill = Fill(color: .shape, image: ImageFill(asset: name, size: CGSize(width: picture.width, height: picture.height)))
        change(&photo)
        var board = Node(kind: .artboard, name: "A", frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        board.children = [photo, CanvasTests.rect("Over", CGRect(x: 10, y: 10, width: 20, height: 20))]
        var doc = BezzleDocument()
        doc.nodes = [board]
        try DesignFile.write(doc, to: url)
        try Self.write(picture, to: url.appendingPathComponent(DesignFile.imagesFolder).appendingPathComponent(name), as: type)
        let store = try DocumentStore(opening: url)
        let undo = UndoManager()
        undo.groupsByEvent = false
        store.undoManager = undo
        return (store, undo, photo.id)
    }

    /// A change made by hand, a step of the undo history of its own.
    private func step(_ store: DocumentStore, _ change: () -> Void) {
        store.undoManager?.beginUndoGrouping()
        change()
        store.undoManager?.endUndoGrouping()
    }

    private func read(_ store: DocumentStore, _ asset: String) throws -> CGImage {
        let folder = try #require(store.assets.folder)
        let source = try #require(CGImageSourceCreateWithURL(folder.appendingPathComponent(asset) as CFURL, nil))
        return try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
    }

    private func pixels(_ image: CGImage) -> [UInt8] {
        var out = [UInt8](repeating: 0, count: image.width * image.height * 4)
        out.withUnsafeMutableBytes { buffer in
            let ctx = CGContext(data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            ctx?.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        }
        return out
    }

    /// The artboard as it shows, two pixels to a point.
    private func shown(_ store: DocumentStore) throws -> [UInt8] {
        let board = try #require(store.doc.artboards.first)
        let ctx = try #require(Renderer.bitmap(CGSize(width: 600, height: 600)))
        ctx.translateBy(x: 0, y: 600)
        ctx.scaleBy(x: 2, y: -2)
        Renderer.withFlippedContext(ctx) { Renderer.drawNode(board, in: ctx, options: Renderer.Options(deviceScale: 2, assets: store.assets)) }
        return pixels(try #require(ctx.makeImage()))
    }

    /// How much two pictures differ: at the 99th in a hundred of their values, and on the whole.
    private func differ(_ a: [UInt8], _ b: [UInt8]) -> (most: Int, mean: Double) {
        let d = zip(a, b).map { abs(Int($0) - Int($1)) }.sorted()
        return (d[d.count * 99 / 100], Double(d.reduce(0, +)) / Double(d.count))
    }

    @Test func aPictureBecomesItsSubjectOverItsBackground() async throws {
        let (store, undo, id) = try design()
        let before = store.doc, looked = try shown(store)
        #expect(store.splittable(id))
        let subjects = try await store.split([id])
        let subject = try #require(subjects.first.flatMap { store.node($0) }), background = try #require(store.node(id))
        #expect(subjects.count == 1 && store.selection == subjects && store.cuttingOut.isEmpty)

        // The background is the layer there was; the subject lies right over it, in the same place.
        let board = try #require(store.doc.artboards.first)
        #expect(board.children.map(\.id) == [id, subject.id, before.nodes[0].children[1].id])
        #expect(background.name == "Photo" && subject.name == "Subject")
        #expect(subject.frame == background.frame)
        #expect(background.fill.image?.cutout == nil && background.fill.image?.asset == "photo-cutout-background\(BackgroundModel.version).png")
        #expect(subject.fill.image?.asset == "photo.png" && subject.fill.image?.cutout?.asset == "photo-cutout.png")

        // Nothing is left of the ball in the background, and what was beside it is as it was.
        let was = pixels(CutoutTests.ball()), now = pixels(try read(store, try #require(background.fill.image?.asset)))
        #expect(now.count == was.count)
        func at(_ p: [UInt8], _ x: Int, _ y: Int) -> [Int] { (0..<3).map { Int(p[(y * 900 + x) * 4 + $0]) } }
        #expect(at(was, 450, 364)[0] - at(was, 450, 364)[2] > 60)
        for (x, y) in [(450, 364), (380, 300), (520, 430), (450, 250)] {
            let c = at(now, x, y)
            #expect(abs(c[0] - c[2]) < 30 && c[0] > 130, "\(x), \(y): \(c)")
        }
        for (x, y) in [(20, 20), (880, 690), (100, 364), (800, 364)] { #expect(at(now, x, y) == at(was, x, y)) }

        // The design looks as it did.
        let off = differ(looked, try shown(store))
        #expect(off.most <= 6 && off.mean < 0.6, "\(off)")

        undo.undo()
        #expect(store.doc == before)
        #expect(!undo.canUndo)
        undo.redo()
        #expect(store.node(id) == background && store.node(subject.id) == subject)
    }

    @Test func splitAgainItIsFoundMade() async throws {
        let (store, undo, id) = try design()
        try await store.split([id])
        let folder = try #require(store.assets.folder), asset = try #require(store.node(id)?.fill.image?.asset)
        func written() throws -> Date? { try folder.appendingPathComponent(asset).resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate }
        let first = try written()
        undo.undo()
        try await store.split([id])
        #expect(store.node(id)?.fill.image?.asset == asset)
        #expect(try written() == first)
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).count == 3)
    }

    @Test func whatHangsOnTheLayerStaysWithItsBackground() async throws {
        let (store, _, id) = try design {
            $0.shadow = Shadow(on: true, y: 8, blur: 20)
            $0.border = Border(on: true, color: .line, width: 2, position: .outside)
            $0.cornerRadius = 24
            $0.rotation = 12
            $0.exports = [ExportPreset()]
            $0.moreFills = [Fill(color: RGBA(r: 0.1, g: 0.2, b: 0.6, a: 0.4))]
        }
        let looked = try shown(store), was = try #require(store.node(id))
        let made = try await store.split([id])
        let subject = try #require(made.first.flatMap { store.node($0) }), background = try #require(store.node(id))
        #expect(background.shadows == was.shadows && background.borders == was.borders && background.exports == was.exports)
        #expect(subject.shadows.isEmpty && subject.borders.isEmpty && subject.exports == nil)
        #expect(subject.rotation == 12 && subject.cornerRadius == 24 && subject.moreFills == was.moreFills)
        #expect(store.doc.artboards[0].children.count == 3)
        let off = differ(looked, try shown(store))
        #expect(off.most <= 6 && off.mean < 0.6, "\(off)")
    }

    @Test func seeThroughOrMixedTheTwoAreHeldTogether() async throws {
        let changes: [(inout Node) -> Void] = [{ $0.opacity = 0.5 }, { $0.blend = .multiply }, { $0.blur = Blur(on: true, radius: 3) }]
        for change in changes {
            let (store, undo, id) = try design(CutoutTests.ball(), change)
            let before = store.doc, looked = try shown(store), was = try #require(store.node(id))
            let made = try await store.split([id])
            let subject = try #require(made.first)
            let group = try #require(store.doc.parent(of: subject))
            let held = group.children.map(\.id)
            #expect(group.isGroup && group.name == "Photo")
            #expect(held == [id, subject])
            #expect(group.opacity == was.opacity && group.blend == was.blend && group.blur == was.blur)
            #expect(group.children.allSatisfy { $0.opacity == 1 && $0.blend == nil && $0.blur == nil })
            let off = differ(looked, try shown(store))
            #expect(off.most <= 6 && off.mean < 0.6, "\(off)")
            undo.undo()
            #expect(store.doc == before)
        }
    }

    @Test func aBorderTheSubjectReachesStaysOverIt() async throws {
        // Zoomed in, the ball runs out over the layer's edges.
        let (store, _, id) = try design {
            $0.fill.image?.scale = 2.2
            $0.border = Border(on: true, color: RGBA(r: 1, g: 1, b: 1), width: 8, position: .inside)
        }
        let looked = try shown(store)
        try await store.split([id])
        let children = store.doc.artboards[0].children
        #expect(children.map(\.name) == ["Photo", "Subject", "Border", "Over"])
        #expect(children[0].borders.isEmpty && children[2].borders.count == 1 && children[2].fills.isEmpty)
        let off = differ(looked, try shown(store))
        #expect(off.most <= 6 && off.mean < 0.6, "\(off)")

        // Where it does not reach it, the border stays with the background.
        let (apart, _, whole) = try design { $0.border = Border(on: true, color: RGBA(r: 1, g: 1, b: 1), width: 8, position: .inside) }
        try await apart.split([whole])
        #expect(apart.doc.artboards[0].children.map(\.name) == ["Photo", "Subject", "Over"])
        #expect(apart.node(whole)?.borders.count == 1)
    }

    @Test func aPictureCutOutAlreadyKeepsItsSubjectAndGetsItsBackground() async throws {
        let (store, undo, id) = try design { $0.shadow = Shadow(on: true, y: 8, blur: 20) }
        let picks = [CGPoint(x: 0.5, y: 0.5)]
        try await store.cutOut([id], picks: picks)
        let cut = try #require(store.node(id)), before = store.doc
        #expect(try await store.split([id]) == [id])
        #expect(store.node(id) == cut)
        let under = try #require(store.doc.artboards[0].children.first)
        #expect(under.name == "Background" && under.frame == cut.frame && under.fill.image?.cutout == nil && under.shadows.isEmpty)
        #expect(under.fill.image?.asset == DocumentStore.backgroundName(without: try #require(cut.fill.image?.cutout?.asset), photo: false))
        undo.undo()
        #expect(store.doc == before)
    }

    @Test func aPhotoStaysAPhotoInItsOwnColours() async throws {
        let p3 = try #require(CGColorSpace(name: CGColorSpace.displayP3)), ball = CutoutTests.ball()
        let ctx = try #require(CGContext(data: nil, width: 900, height: 700, bitsPerComponent: 8, bytesPerRow: 0, space: p3, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        ctx.draw(ball, in: CGRect(x: 0, y: 0, width: 900, height: 700))
        let (store, _, id) = try design(try #require(ctx.makeImage()), as: .jpeg)
        try await store.split([id])
        let asset = try #require(store.node(id)?.fill.image?.asset)
        #expect(asset.hasSuffix(".jpg"))
        #expect(try read(store, asset).colorSpace?.name == CGColorSpace.displayP3)
    }

    @Test func aPictureWithNothingToSplitStaysAsItWas() async throws {
        let flat = CutoutTests.plain(300, 200, CGColor(gray: 0.6, alpha: 1))
        let (store, undo, id) = try design(flat)
        await #expect(throws: DocumentStore.CutoutTrouble.self) { try await store.split([id]) }
        #expect(store.doc.allNodes.count == 3 && !undo.canUndo && store.cuttingOut.isEmpty)
        // Nor is one that is no picture, or is locked.
        let over = try #require(store.doc.artboards.first?.children.last)
        #expect(!store.splittable(over.id))
        step(store) { store.setLocked(true, [id]) }
        #expect(!store.splittable(id))
    }

    @Test func givenUpOrChangedMeanwhileNothingIsSplit() async throws {
        let (store, _, id) = try design()
        store.selection = [id]
        let before = store.doc
        let splitting = Task { try await store.split([id]) }
        while store.cuttingOut.isEmpty { await Task.yield() }
        #expect(store.cuttingOut[id]?.splitting == true)
        store.giveUpRemovingBackground()
        #expect(try await splitting.value.isEmpty)
        #expect(store.doc == before && store.cuttingOut.isEmpty)

        let again = Task { try await store.split([id]) }
        while store.cuttingOut.isEmpty { await Task.yield() }
        step(store) { store.update([id], "Move") { $0.frame.origin.x += 10 } }
        #expect(try await again.value.isEmpty)
        #expect(store.doc.allNodes.count == 3)
    }

    @Test func aSubjectThatIsTheWholePictureHasNoBackground() throws {
        let picture = CutoutTests.plain(300, 200, CGColor(gray: 0.6, alpha: 1))
        #expect(throws: CutoutMaker.Failure.noBackground) { try BackgroundMaker.fill(picture, without: picture) }
    }

    @Test func aPictureOnNothingLeavesNothingBehindItsSubject() throws {
        let disc = CutoutTests.plain(300, 200, nil, disc: (60, CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)))
        let left = pixels(try BackgroundMaker.fill(disc, without: disc))
        #expect(left.allSatisfy { $0 == 0 })
    }

    @Test func theAppComesWithTheNetworkAndItFillsAHole() throws {
        // Made by Scripts/background-fill/make.sh: without it, what is behind a subject is guessed
        // from what is round it alone.
        let url = try #require(Bundle.main.url(forResource: "LaMa", withExtension: "mlmodelc"))
        let model = try BackgroundModel(contentsOf: url)
        // A light sky over dark ground, the line between them hidden in the middle.
        let ctx = try #require(CGContext(data: nil, width: 600, height: 400, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                         bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        ctx.setFillColor(CGColor(gray: 0.8, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 200, width: 600, height: 200))
        ctx.setFillColor(CGColor(gray: 0.2, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: 600, height: 200))
        let scene = try #require(ctx.makeImage()), red = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
        ctx.setFillColor(red)
        ctx.fillEllipse(in: CGRect(x: 220, y: 120, width: 160, height: 160))
        let disc = CutoutTests.plain(600, 400, nil, disc: (80, red))
        let made = pixels(try BackgroundMaker.fill(try #require(ctx.makeImage()), without: disc) { model.filled($0, $1) }), truth = pixels(scene)
        // The line runs on where it was, give or take a few pixels.
        let wrong = (0..<600 * 400).filter { abs(Int(made[$0 * 4]) - Int(truth[$0 * 4])) > 40 }.count
        #expect(wrong < 600, "\(wrong) pixels of the disc's 20,000 are wrong")
    }

    @Test func aMenuIsAsWideAsItsLongestEntry() {
        let long = MenuEntry.item(DocumentStore.splitting) {}, short = MenuEntry.item("Cut", shortcut: "⌘X") {}
        let host = MenuHost()
        defer { host.dismiss() }
        host.show(at: .zero, width: 230, entries: [short])
        #expect(host.open?.width == 230)
        host.show(at: .zero, width: 230, entries: [short, long])
        let words = (String(localized: DocumentStore.splitting) as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 13)]).width
        #expect((host.open?.width ?? 0) >= 34 + words + 14)
        host.show(at: .zero, width: 230, entries: [.item("\(String(repeating: "Long ", count: 60))") {}])
        #expect(host.open?.width == 380)
    }

    @Test func anAssistantSplitsAPicture() async throws {
        let (store, _, id) = try design()
        MCPTools.opened(store)
        defer { MCPTools.closed(store) }
        let tools = MCPTools()
        func call(_ layer: String) async -> (text: String, failed: Bool) {
            let result = await tools.call("split_picture", ["design": store.name, "layers": [layer]])
            let object = try? JSONSerialization.jsonObject(with: result.data) as? [String: Any]
            let content = object?["content"] as? [[String: Any]] ?? []
            return (content.compactMap { $0["text"] as? String }.joined(separator: "\n"), object?["isError"] as? Bool == true)
        }
        let split = await call("Photo")
        #expect(!split.failed, "\(split.text)")
        #expect(store.doc.artboards[0].children.map(\.name) == ["Photo", "Subject", "Over"])
        // It hears of both, the subject first.
        let subject = try #require(split.text.range(of: "Subject")), background = try #require(split.text.range(of: id.uuidString))
        #expect(subject.lowerBound < background.lowerBound)
        #expect(await call("Over").failed)
    }
}
