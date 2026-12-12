import Foundation
import CoreGraphics

// Making shapes one and changing how they are combined, shared by every Bezzle. What they make,
// and how it is kept in step with them, is in Combination.swift.

extension BezzleDocument {
    /// The shapes among `selection` that can be combined, back first: rectangles, ellipses and
    /// paths, not locked.
    func combinable(_ selection: [UUID]) -> [UUID] {
        let chosen = Set(selection)
        return selection.filter { id in
            node(id).map { [.rectangle, .ellipse, .path].contains($0.kind) && !$0.locked } == true
                // One of the shapes another is made of goes with it.
                && !ancestors(of: id).contains { chosen.contains($0.id) }
        }
        .compactMap { id in path(of: id).map { (id, $0.indices) } }
        .sorted { $0.1.lexicographicallyPrecedes($1.1) }
        .map(\.0)
    }

    /// Whether `selection` is two or more shapes and nothing else.
    func canCombine(_ selection: [UUID]) -> Bool {
        selection.count >= 2 && combinable(selection).count == selection.count
    }

    /// The selected shapes made one, styled as the one at the back and holding each of them, its
    /// frame on the canvas (as `place(combined:replacing:)` takes it); nil when nothing would be
    /// left of them. More taken the same way from shapes combined already goes in with those.
    func combined(_ selection: [UUID], _ how: ShapeCombine) -> Node? {
        guard canCombine(selection) else { return nil }
        let ids = combinable(selection)
        func moved(_ n: Node, _ o: CGPoint) -> Node {
            var n = n
            n.frame = n.frame.offsetBy(dx: o.x, dy: o.y)
            return n
        }
        // All on the canvas.
        let layers = ids.compactMap { id in node(id).map { moved($0, parentOrigin(of: id)) } }
        guard layers.count == ids.count, let back = layers.first else { return nil }
        var shapes = layers.map(\.asPart)
        let joins = back.isCombined && back.combine == how
        if joins { shapes.replaceSubrange(0...0, with: back.children.map { moved($0, back.frame.origin) }) }
        let shape = Combination.outline(of: shapes, how)
        guard !shape.isEmpty, var made = back.reshaped(to: shape, origin: .zero) else { return nil }
        made.id = UUID()
        made.frame = made.frame.evened
        made.combine = how
        made.children = shapes.map { moved($0, CGPoint.zero - made.frame.origin) }
        made.madeIn = CGRect(origin: .zero, size: made.frame.size)
        made.madeTurned = made.rotation == 0 ? nil : made.rotation
        if !joins { made.name = how.name(in: self) }
        return made
    }

    /// Puts combined shapes where the frontmost of those they were made from was, which are now in
    /// them: what lay over that one still does.
    mutating func place(combined made: Node, replacing selection: [UUID]) {
        let ids = combinable(selection)
        guard let last = ids.last, let front = path(of: last) else { return }
        let holder = front.parent.map { self[$0].id }
        // They go first, as the same layers come back in it.
        let below = ids.filter { path(of: $0)?.parent == front.parent }.count - 1
        for id in ids { _ = detach(id) }
        attach(made, to: holder, at: front.indices[front.indices.count - 1] - below)
    }

    /// Combines the shapes a layer is made of another way.
    mutating func recombine(_ id: UUID, _ how: ShapeCombine) {
        guard let n = node(id), n.isCombined, n.combine != how else { return }
        let name = ShapeCombine.named(n.name) ? how.name(in: self) : n.name
        update(id) {
            $0.combine = how
            $0.name = name
        }
    }

    /// The layers of `selection`, with what is one of the shapes combined given as the layer they
    /// make: where a design is played, read or animated, that is one layer.
    func wholes(_ selection: [UUID]) -> [UUID] {
        guard selection.contains(where: isPart) else { return selection }
        var seen = Set<UUID>()
        return selection.map { id in ancestors(of: id).first(where: \.isCombined)?.id ?? id }.filter { seen.insert($0).inserted }
    }

    /// With only shapes combined selected, the frontmost of them that can be taken hold of.
    func frontPart(_ selection: [UUID]) -> UUID? {
        guard selection.count == 1, let made = node(selection[0]), made.isCombined, !made.locked else { return nil }
        return made.children.last { !$0.hidden && !$0.locked }?.id
    }

    /// The outlines on the canvas of the shapes combined that `selection` is about, back first, and
    /// whether each is selected: for a canvas to show where they lie, as they are never drawn.
    func partOutlines(_ selection: [UUID]) -> [(outline: CGPath, selected: Bool)] {
        guard let made = selectedCombination(selection), !made.hidden else { return [] }
        let deep = Perspective.inDepth(made) || liesInDepth(made.id)
        let o = parentOrigin(of: made.id) + made.frame.origin
        var t = CGAffineTransform(translationX: o.x, y: o.y)
        return made.children.compactMap { shape in
            guard !shape.hidden, let area = shape.covered else { return nil }
            let placed = deep ? area.mapped { shown($0, inside: made.id) } : area.copy(using: &t) ?? area
            return (placed, selection.contains(shape.id))
        }
    }

    /// The shapes combined that `selection` is about: the one selected, or the one what is selected
    /// is part of; nil when it is anything else.
    func selectedCombination(_ selection: [UUID]) -> Node? {
        guard let first = selection.first else { return nil }
        if selection.count == 1, let n = node(first), n.isCombined { return n }
        guard let made = combination(of: first), selection.allSatisfy({ parent(of: $0)?.id == made.id }) else { return nil }
        return made
    }
}

nonisolated private extension CGPath {
    /// With every point it is drawn through moved.
    func mapped(_ move: (CGPoint) -> CGPoint) -> CGPath {
        let out = CGMutablePath()
        applyWithBlock { element in
            let p = element.pointee.points
            switch element.pointee.type {
            case .moveToPoint: out.move(to: move(p[0]))
            case .addLineToPoint: out.addLine(to: move(p[0]))
            case .addQuadCurveToPoint: out.addQuadCurve(to: move(p[1]), control: move(p[0]))
            case .addCurveToPoint: out.addCurve(to: move(p[2]), control1: move(p[0]), control2: move(p[1]))
            case .closeSubpath: out.closeSubpath()
            @unknown default: break
            }
        }
        return out
    }
}
