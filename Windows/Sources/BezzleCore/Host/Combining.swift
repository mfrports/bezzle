import Foundation

// Making shapes one on Windows, as the Mac's Arrange card does (the shared ShapeCombine): the
// shapes at the back, less, with or only where what lies in front of them.

extension WindowsCore {
    /// The ways, in the Mac's order: union, subtract, intersect, exclude.
    public static let combines = ["union", "subtract", "intersect", "exclude"]

    private static func way(_ name: String) -> ShapeCombine? {
        switch name {
        case "union": .union
        case "subtract": .subtract
        case "intersect": .intersect
        case "exclude": .exclude
        default: nil
        }
    }

    /// What each way is called, with its key on the Mac (⌥⌘U and so on) as Windows writes it.
    public static func combineTitle(_ name: String) -> String {
        switch name {
        case "union": "Union: join the shapes into one  Ctrl+Alt+U"
        case "subtract": "Subtract: cut the front shapes out of the back one  Ctrl+Alt+S"
        case "intersect": "Intersect: keep only where the shapes overlap  Ctrl+Alt+I"
        default: "Exclude overlap: cut out where the shapes overlap  Ctrl+Alt+X"
        }
    }

    /// Whether the layers are two or more shapes and nothing else.
    public static func canCombine(_ ids: [UUID]) -> Bool { design?.canCombine(ids) ?? false }

    /// Makes the shapes one path, styled as the one at the back and lying where the frontmost
    /// was, as one step: the new path, or nil when nothing would be left of them.
    public static func combine(_ ids: [UUID], _ name: String) -> UUID? {
        guard let how = way(name), let doc = design, let made = doc.combined(ids, how) else { return nil }
        edit { $0.place(combined: made, replacing: ids) }
        return made.id
    }

    /// The shapes combined the layers are about, the one picked or the one they are all part of:
    /// its layer, how they are combined, and whether it is locked.
    public static func combination(_ ids: [UUID]) -> (id: UUID, way: String, locked: Bool)? {
        guard let made = design?.selectedCombination(ids), let how = made.combine else { return nil }
        return (made.id, how.rawValue, made.locked)
    }

    /// Combines the shapes the layers are about another way, as one step.
    public static func recombine(_ ids: [UUID], _ name: String) {
        guard let how = way(name), let made = combination(ids), !made.locked, made.way != name else { return }
        edit { $0.recombine(made.id, how) }
    }

    /// Combined this way instead while `on`, shown and not kept: for the menu's rows.
    public static func previewRecombine(_ ids: [UUID], _ name: String, _ on: Bool) {
        guard on, let how = way(name), let made = combination(ids), made.way != name else { endPreview(); return }
        preview { $0.recombine(made.id, how) }
    }

    /// Whether the layers are, or are among, the shapes combined in another, which have a place and
    /// an outline but no looks of their own.
    public static func areParts(_ ids: [UUID]) -> Bool { ids.contains { design?.isPart($0) == true } }

    /// What each layer is away from the design: for one of the shapes combined, the one they make.
    public static func wholes(_ ids: [UUID]) -> [UUID] { design?.wholes(ids) ?? ids }

    /// With only shapes combined picked, the frontmost of them, which Enter goes in to.
    public static func frontPart(_ ids: [UUID]) -> UUID? { design?.frontPart(ids) }

    /// Where the shapes combined that the layers are about lie on the stage (a canvas point `p` at
    /// `pan + p · zoom`), as path data, back first, and whether each is picked.
    public static func partOutlines(_ ids: [UUID], zoom: Double, pan: CGPoint) -> [(data: String, picked: Bool)] {
        var t = CGAffineTransform(a: CGFloat(zoom), b: 0, c: 0, d: CGFloat(zoom), tx: pan.x, ty: pan.y)
        return (design?.partOutlines(ids) ?? []).compactMap { part in
            part.outline.copy(using: &t).map { (PathData.string($0), part.selected) }
        }
    }

    /// A way's key, as Windows writes it, and its name alone, as the menu has them.
    public static func combineKey(_ name: String) -> String {
        switch name {
        case "union": "Ctrl+Alt+U"
        case "subtract": "Ctrl+Alt+S"
        case "intersect": "Ctrl+Alt+I"
        default: "Ctrl+Alt+X"
        }
    }

    public static func combineName(_ name: String) -> String {
        switch name {
        case "union": "Union"
        case "subtract": "Subtract"
        case "intersect": "Intersect"
        default: "Exclude Overlap"
        }
    }

    /// The picture of a way, `room` square (28), as the Mac's CombineButton draws it: two overlapping
    /// squares, what is left of them to shade and the outlines over it, as path data.
    public static func combineGlyph(_ name: String, room: CGFloat = 28, side: CGFloat = 9, step: CGFloat = 5) -> (shade: String, outlines: [String]) {
        let x = ((room - side - step) / 2).rounded(), y = ((room - side - step) / 2).rounded()
        let back = CGPath(roundedRect: CGRect(x: x, y: y, width: side, height: side), cornerWidth: 1.5, cornerHeight: 1.5, transform: nil)
        let front = CGPath(roundedRect: CGRect(x: x + step, y: y + step, width: side, height: side), cornerWidth: 1.5, cornerHeight: 1.5, transform: nil)
        let left = switch way(name) ?? .union {
        case .union: back.union(front)
        case .subtract: back.subtracting(front)
        case .intersect: back.intersection(front)
        case .exclude: back.symmetricDifference(front)
        }
        let outlines = name == "union" ? [left] : [back, front]
        return (PathData.string(left), outlines.map(PathData.string))
    }
}
