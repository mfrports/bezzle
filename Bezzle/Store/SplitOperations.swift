import AppKit
import ImageIO
import QuartzCore
import UniformTypeIdentifiers

/// Splitting a picture in two: the layer it fills becomes two lying in the same place, its
/// subject cut out and, behind it, its background with the subject gone and what was behind it
/// filled in. The design looks as it did; now each can be moved, changed and put text behind on
/// its own. See `CutoutMaker` and `BackgroundMaker`.
extension DocumentStore {
    static let splitting = LocalizedStringResource("undo.splitPicture", defaultValue: "Split Subject and Background",
                                                   comment: "Menu command, button and undo name: a picture becomes two layers, its subject cut out and its background without the subject")

    /// Whether a layer shows a picture that can be split: one whose place nothing else counts
    /// on, as for `vectorizable`, and that is no shader's.
    func splittable(_ id: UUID) -> Bool { doc.vectorizable(id) && node(id)?.fill.shader == nil }

    var canSplitPicture: Bool { !isReadOnly && cuttingOut.isEmpty && selection.contains(where: splittable) }

    /// Splits the selected layers' pictures, telling the inspector if it could not.
    func splitPictures() {
        let ids = selection.filter(splittable)
        guard !ids.isEmpty, cuttingOut.isEmpty else { return }
        if editingPicture != nil { editingPicture = nil }
        cutoutTrouble = nil
        Task {
            do { try await split(ids) } catch { trouble(error) }
        }
    }

    /// Splits the pictures filling `ids`, and selects and returns the subjects' layers: of those
    /// still as they were once it is done, and not given up meanwhile. A picture already cut out
    /// keeps its cutout, with the subjects picked in it.
    @discardableResult
    func split(_ ids: [UUID]) async throws -> [UUID] {
        guard !isReadOnly else { throw CutoutTrouble.readOnly }
        let pictures = ids.filter(splittable).compactMap { node($0) }
        guard let folder = assets.folder, !pictures.isEmpty else { throw CutoutTrouble.noPictures }
        let run = UUID()
        let ticking = beginCutting(pictures.map(\.id), run: run, splitting: true,
                                   expected: [.look: 0.5, .matte: 1.5, .finish: 0.5, .fill: Self.filling(megapixels: 4)])
        defer { endCutting(pictures.map(\.id), run: run, ticking) }

        var made: [(picture: Node, cutout: Cutout, background: String)] = [], trouble: CutoutMaker.Failure?
        for picture in pictures {
            guard let image = picture.fill.image else { continue }
            let told = hearing([picture.id], run: run)
            do {
                let parts = try await Task.detached(priority: .userInitiated) {
                    let cutout = try image.cutout ?? Self.cutout(of: image.asset, in: folder, picks: nil, told: told)
                    return (cutout, try Self.background(of: image.asset, without: cutout, in: folder, told: told))
                }.value
                made.append((picture, parts.0, parts.1))
            } catch {
                trouble = trouble ?? (error as? CutoutMaker.Failure ?? .unreadable)
            }
        }
        if made.isEmpty, let trouble { throw CutoutTrouble.failed(trouble) }

        // The canvas makes the cut first (`CutoutTool`), as when a background is taken away.
        let ended = CACurrentMediaTime()
        for (picture, cutout, background) in made where cuttingOut[picture.id]?.run == run {
            cuttingOut[picture.id]?.pace.end(at: ended)
            cuttingOut[picture.id]?.done = 1
            cuttingOut[picture.id]?.background = background
            cuttingOut[picture.id]?.made = cutout
        }
        if canvas != nil { try? await Task.sleep(for: .seconds(CutoutMotion.untilCut)) }

        var next = doc, subjects: [UUID] = []
        for (picture, cutout, background) in made where cuttingOut[picture.id]?.run == run && node(picture.id) == picture {
            if let subject = next.split(picture.id, cutout: cutout, background: background) { subjects.append(subject) }
        }
        guard !subjects.isEmpty else { return [] }
        let others = selection.filter { id in !made.contains { $0.picture.id == id } }
        editApart(Self.splitting) { $0 = next }
        selection = others + subjects
        return subjects
    }

    /// How many seconds filling in the background of a picture so large is expected to take.
    nonisolated private static func filling(megapixels: Double) -> Double {
        let before = UserDefaults.standard.double(forKey: "cutout.filling")
        return 0.5 + megapixels * (before > 0 ? before : 0.2)
    }

    /// What the background of a picture is called, from the cutout it is without: the same each
    /// time it is split with the same subjects, so splitting it again finds it made.
    nonisolated static func backgroundName(without cutout: String, photo: Bool) -> String {
        "\((cutout as NSString).deletingPathExtension)-background\(BackgroundModel.version).\(photo ? "jpg" : "png")"
    }

    /// The background of the picture `asset` in `folder` without what `cutout` shows of it: made
    /// before, or made now and kept beside the picture.
    nonisolated static func background(of asset: String, without cutout: Cutout, in folder: URL, model: BackgroundModel? = .bundled(),
                                       told: @escaping @Sendable (CutoutMaker.Progress) -> Void = { _ in }) throws -> String {
        guard let file = CGImageSourceCreateWithURL(folder.appendingPathComponent(asset) as CFURL, nil),
              let info = CGImageSourceCopyPropertiesAtIndex(file, 0, nil) as? [CFString: Any],
              let w = info[kCGImagePropertyPixelWidth] as? Int, let h = info[kCGImagePropertyPixelHeight] as? Int
        else { throw CutoutMaker.Failure.unreadable }
        // A photo stays one: kept without loss, its filling would make it many times as large.
        let type = CGImageSourceGetType(file).flatMap { UTType($0 as String) }
        let photo = type.map { $0.conforms(to: .jpeg) || $0.conforms(to: .heic) || $0.conforms(to: .heif) } ?? false
        let name = backgroundName(without: cutout.asset, photo: photo)
        guard !FileManager.default.fileExists(atPath: folder.appendingPathComponent(name).path) else { return name }

        let megapixels = Double(w * h) / 1e6, began = CACurrentMediaTime()
        told(CutoutMaker.Progress(step: .fill, expecting: [.fill: filling(megapixels: megapixels)]))
        // At its own size, turned upright as it is drawn, and so is the cutout.
        let upright = [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceCreateThumbnailWithTransform: true,
                       kCGImageSourceThumbnailMaxPixelSize: max(w, h)] as CFDictionary
        guard let picture = CGImageSourceCreateThumbnailAtIndex(file, 0, upright),
              let cut = CGImageSourceCreateWithURL(folder.appendingPathComponent(cutout.asset) as CFURL, nil),
              let shown = CGImageSourceCreateImageAtIndex(cut, 0, nil) else { throw CutoutMaker.Failure.unreadable }
        let structure = model.map { model in { model.filled($0, $1) } }
        let filled = try BackgroundMaker.fill(picture, without: shown, structure: structure)
        try keep(filled, at: folder.appendingPathComponent(name), as: photo ? .jpeg : .png)
        let took = max(0, CACurrentMediaTime() - began - 0.5) / max(megapixels, 0.25), before = UserDefaults.standard.double(forKey: "cutout.filling")
        UserDefaults.standard.set(before > 0 ? (before + took) / 2 : max(took, 0.01), forKey: "cutout.filling")
        return name
    }
}

extension BezzleDocument {
    /// Makes the layer `id`, filled with a picture, two in the same place: what `cutout` shows of
    /// it, and under that the picture `background`. The design looks as it did. Returns the
    /// subject's layer.
    ///
    /// The layer there was stays what it was most: the background, with its shadow and borders
    /// and what else hangs on it, or, when its picture was cut out already, the subject it
    /// showed. What the two would only show rightly together, being see-through, mixed with what
    /// lies under them or blurred, a group round them takes on. A border the subject reaches, or
    /// a shadow pressed into the layer, stays over both, as a layer of its own.
    mutating func split(_ id: UUID, cutout: Cutout, background asset: String) -> UUID? {
        guard let was = node(id), let image = was.fill.image, let place = path(of: id) else { return nil }
        var subject = was, background = was, over: Node?
        subject.fill.image?.cutout = cutout
        background.fill.image?.asset = asset
        background.fill.image?.cutout = nil
        if image.cutout != nil {
            background = background.freshCopy()
            background.name = String(localized: "Background")
            background.borders = []
            background.shadows = []
            background.exports = nil
        } else {
            subject = subject.freshCopy()
            subject.name = String(localized: "Subject", comment: "The name of the layer a picture's subject is on, once the picture was split in its subject and its background")
            subject.borders = []
            subject.shadows = []
            subject.exports = nil
            let within = was.borders.filter { $0.on && $0.width > 0 && $0.position != .outside }
            let reach = within.map { $0.width * ($0.position == .inside ? 2 : 1) }.max() ?? 0
            let reached = reach > 0 && subject.silhouette.map {
                $0.intersects(Renderer.outline(of: was).copy(strokingWithWidth: reach, lineCap: .butt, lineJoin: .miter, miterLimit: 10))
            } ?? true
            if reached && reach > 0 || !was.innerShadows.isEmpty {
                var frame = was.freshCopy()
                frame.name = String(localized: "Border")
                frame.fill = Fill(on: false, color: .shape)
                frame.moreFills = nil
                frame.shadows = was.innerShadows
                frame.borders = was.borders
                frame.exports = nil
                background.borders = []
                background.shadows = was.outerShadows
                over = frame
            }
        }

        let moving = (was.motion ?? [:]).filter { $0.key == MotionProperty.fade.rawValue || $0.key == MotionProperty.blur.rawValue }
        // A blur of what lies behind the layer is the background's alone.
        let blurred = was.blur?.on == true && was.blur?.background != true
        if !blurred { subject.blur = nil }
        let together = was.opacity < 1 || was.blend != nil || blurred || !moving.isEmpty
        func alone(_ n: Node) -> Node {
            var n = n
            guard together else { return n }
            n.opacity = 1
            n.blend = nil
            if blurred { n.blur = nil }
            for key in moving.keys { n.motion?[key] = nil }
            if n.motion?.isEmpty == true { n.motion = nil }
            return n
        }
        let layers = [background, subject, over].compactMap { $0 }.map(alone)
        self[place] = layers[0]
        var above = place
        for layer in layers.dropFirst() {
            above.indices[above.indices.count - 1] += 1
            insert(layer, at: above)
        }
        if together, let group = group(layers.map(\.id), name: was.name) {
            update(group) {
                $0.opacity = was.opacity
                $0.blend = was.blend
                $0.blur = blurred ? was.blur : nil
                $0.motion = moving.isEmpty ? nil : moving
            }
        }
        return subject.id
    }
}
