import Foundation
import CoreGraphics

// Shapes combined into one that stay shapes: a circle cut out of a square can be moved about in it
// afterwards, as in Adobe XD. The layer they make is a path like any other, its outline worked out
// and kept in the file, so everything that draws, exports or reads a path takes it as it is, an
// older Bezzle too. Besides the outline, it holds the shapes it was made of (`Node.children`, back
// first) and how they are combined (`Node.combine`), and is made again whenever one of them
// changes. They are never drawn themselves; how they looked is kept for when they are released.
//
// The other way round, what moves, sizes or turns a path does just that to its frame, knowing
// nothing of shapes in it. `Node.madeIn` and `Node.madeTurned` say what the frame and its turn were
// when the outline was last made, so `settleCombined` knows to take the shapes along.

/// The ways overlapping shapes become one.
nonisolated enum ShapeCombine: String, Codable, CaseIterable, Sendable {
    /// All of them, as one outline.
    case union
    /// The shape at the back, less what lies in front of it.
    case subtract
    /// Only where they all overlap.
    case intersect
    /// Only where an odd number of them lie, so where two overlap is cut out.
    case exclude

    var title: LocalizedStringResource {
        switch self {
        case .union: "Union"
        case .subtract: "Subtract"
        case .intersect: "Intersect"
        case .exclude: "Exclude Overlap"
        }
    }

    /// What combines shapes this way from the keyboard.
    var shortcut: String {
        switch self {
        case .union: "⌥⌘U"
        case .subtract: "⌥⌘S"
        case .intersect: "⌥⌘I"
        case .exclude: "⌥⌘X"
        }
    }

    /// The name of the `i`th made this way: "Subtraction 2".
    func name(_ i: Int) -> String {
        switch self {
        case .union: String(localized: "Union \(i)")
        case .subtract: String(localized: "Subtraction \(i)")
        case .intersect: String(localized: "Intersection \(i)")
        case .exclude: String(localized: "Exclusion \(i)")
        }
    }

    /// The name a new one is given, the first not taken.
    func name(in doc: BezzleDocument) -> String {
        let taken = Set(doc.allNodes.lazy.filter { $0.kind == .path }.map(\.name))
        var i = 1
        while taken.contains(name(i)) { i += 1 }
        return name(i)
    }

    /// Whether a layer is still called what one was named when it was made.
    static func named(_ name: String) -> Bool {
        let digits = name.filter(\.isNumber)
        guard let i = Int(digits) else { return false }
        return allCases.contains { $0.name(i) == name }
    }
}

nonisolated extension Node {
    /// Whether this is several shapes combined into one, which it still holds.
    var isCombined: Bool { kind == .path && combine != nil }

    /// Whether what it holds lies in it as in a group: its frame follows from them, and they go
    /// with it.
    var wraps: Bool { isGroup || isCombined }

    /// Whether it can be one of the shapes combined: a shape, or a group of nothing else.
    var isShape: Bool {
        switch kind {
        case .rectangle, .ellipse, .path: true
        case .group: !children.isEmpty && children.allSatisfy(\.isShape)
        default: false
        }
    }

    /// What it covers as one of the shapes combined, whatever it is filled with, in what holds it;
    /// nil when that is nothing.
    var covered: CGPath? {
        switch kind {
        case .rectangle, .ellipse, .path:
            guard let p = kind == .path ? self : asPath(), let data = p.path, !data.isEmpty else { return nil }
            var t = p.pathPlacement
            return PathData.cgPath(data).copy(using: &t)?.normalized(using: evenOdd == true ? .evenOdd : .winding)
        case .group:
            let areas = (cutBy.map { [$0] } ?? children.filter { !$0.hidden }).compactMap(\.covered)
            var t = CGAffineTransform(translationX: frame.minX, y: frame.minY)
            return Outlines.union(areas).flatMap { $0.copy(using: &t) }
        default:
            return nil
        }
    }

    /// No shapes combined any more: the path they made, with nothing in it.
    mutating func flattenCombined() {
        combine = nil
        madeIn = nil
        madeTurned = nil
        if !isContainer, !children.isEmpty { children = [] }
    }

    /// What is left of shapes combined once there is only one: that shape, where it lay, looking
    /// as they did together.
    func left(as shape: Node) -> Node {
        var n = self
        n.flattenCombined()
        guard [.rectangle, .ellipse, .path].contains(shape.kind) else { return n }
        n = n.asShape(shape)
        n.evenOdd = shape.evenOdd
        n.cornersNamed = shape.cornersNamed
        n.combine = shape.combine
        n.madeIn = shape.madeIn
        n.madeTurned = shape.madeTurned
        n.children = shape.children
        n.frame = shape.frame.offsetBy(dx: frame.minX, dy: frame.minY)
        n.rotation = shape.rotation
        if rotation == shape.rotation {
            let c = Geometry.rotated(n.frame.center, about: frame.center, by: -rotation)
            n.fill.gradient = fill.gradient?.moved(from: frame.size, to: CGRect(center: c - frame.origin, size: n.frame.size))
        }
        if ShapeCombine.named(name) { n.name = shape.name }
        return n
    }

    /// The shapes combined in this on their own again, where this lies, back first: the one at the
    /// back looks and moves as they did together, the others as each did before.
    var released: [Node] {
        children.enumerated().map { i, shape in
            var n = shape
            if i == 0, [.rectangle, .ellipse, .path].contains(shape.kind) {
                n = left(as: shape)
                n.id = shape.id
                n.name = shape.name
                // Keys for the outline they made together mean nothing to its own.
                n.motion?[MotionProperty.shape.rawValue] = nil
                if n.motion?.isEmpty == true { n.motion = nil }
            } else {
                n.frame = n.frame.offsetBy(dx: frame.minX, dy: frame.minY)
            }
            n.post = post
            return n
        }
    }

    /// As one of the shapes combined: what a layer of its own has beside its shape and its look,
    /// the one they make has.
    var asPart: Node {
        var n = onlyShape
        n.hidden = false
        n.locked = false
        n.post = nil
        n.own = nil
        return n
    }

    /// Without what only a layer that is drawn can do: move, lead to a screen, stand in depth, be
    /// exported. One of the shapes combined never is.
    var onlyShape: Node {
        guard motion != nil || flow != nil || exports != nil || screen != nil || transform3D != nil else { return self }
        var n = self
        n.motion = nil
        n.flow = nil
        n.exports = nil
        n.screen = nil
        n.transform3D = nil
        return n
    }
}

// MARK: - The outline of shapes combined

nonisolated enum Combination {
    /// All of a shape that its outline depends on, to tell whether it was worked out before.
    private struct Form: Hashable {
        let kind: Node.Kind
        let place: [CGFloat]
        let rotation: Double
        let corners: [CGFloat]
        let path: String?
        let box: [CGFloat]
        let evenOdd: Bool
        let cut: Bool
        let held: [Form]

        init(_ n: Node) {
            kind = n.kind
            place = [n.frame.minX, n.frame.minY, n.frame.width, n.frame.height]
            rotation = n.rotation
            corners = n.kind == .rectangle ? n.radii + [n.cornerSmoothing ?? 0] : []
            path = n.kind == .path ? n.path : nil
            box = n.kind == .path ? n.pathBox.map { [$0.minX, $0.minY, $0.width, $0.height] } ?? [] : []
            evenOdd = n.evenOdd == true
            cut = n.cutBy != nil
            held = n.isGroup ? (n.cutBy.map { [$0] } ?? n.children.filter { !$0.hidden }).map(Form.init) : []
        }
    }

    private struct Question: Hashable {
        let how: ShapeCombine
        let shapes: [Form]
    }

    /// An outline, and those of layers already found to show it, as near as asked.
    private struct Answer {
        let path: CGPath
        var shownBy: [Form: CGFloat] = [:]
    }

    private static let answers = Shared([Question: Answer]())

    /// What shapes combined show, back first, in what holds them: empty when that is nothing.
    /// Hidden ones do not take part. Worked out once for the same shapes, as a shared design is
    /// put together again for everything anyone changes in it.
    static func outline(of shapes: [Node], _ how: ShapeCombine) -> CGPath {
        answer(Question(how: how, shapes: shapes.filter { !$0.hidden }.map(Form.init)), shapes).path
    }

    private static func answer(_ question: Question, _ shapes: [Node]) -> Answer {
        if let found = answers.with({ $0[question] }) { return found }
        let made = Answer(path: combine(shapes.filter { !$0.hidden }.map(\.covered), question.how))
        answers.with {
            if $0.count > 1000 { $0.removeAll() }
            $0[question] = made
        }
        return made
    }

    private static func combine(_ areas: [CGPath?], _ how: ShapeCombine) -> CGPath {
        let nothing = CGMutablePath()
        guard let first = areas.first else { return nothing }
        let rest = areas.dropFirst()
        let made: CGPath?
        switch how {
        case .union:
            return Outlines.union(areas.compactMap { $0 }) ?? nothing
        case .subtract:
            made = first.map { first in rest.compactMap { $0 }.reduce(first) { $0.subtracting($1) } }
        case .intersect:
            // With nothing, nothing.
            let all = areas.compactMap { $0 }
            made = all.count == areas.count ? all.dropFirst().reduce(all[0]) { $0.intersection($1) } : nil
        case .exclude:
            let all = areas.compactMap { $0 }
            made = all.first.map { first in all.dropFirst().reduce(first) { $0.symmetricDifference($1) } }
        }
        return made.map { Outlines.cleaned($0) } ?? nothing
    }

    /// Whether a path layer shows the outline its shapes make, to within `tolerance`. The Mac and
    /// Windows work outlines out each their own way, with other points for the same curves: what
    /// one made, the other leaves as it is, or a shared design would go back and forth between them.
    static func shows(_ node: Node, _ shapes: [Node], _ how: ShapeCombine, within tolerance: CGFloat) -> Bool {
        let question = Question(how: how, shapes: shapes.filter { !$0.hidden }.map(Form.init))
        let made = answer(question, shapes)
        guard let data = node.path else { return false }
        if data.isEmpty || made.path.isEmpty { return data.isEmpty == made.path.isEmpty }
        // Where it lies in its own frame does not depend on where that is.
        var alone = node
        alone.frame.origin = .zero
        let form = Form(alone)
        if let known = made.shownBy[form], known <= tolerance { return true }
        var t = alone.pathPlacement
        guard let stored = PathData.cgPath(data).copy(using: &t), Curves.same(stored, made.path, within: tolerance) else { return false }
        answers.with { $0[question]?.shownBy[form] = tolerance }
        return true
    }
}

/// Outlines compared by where their curves run, whatever points they are drawn through.
nonisolated private struct Curves {
    typealias Curve = (CGPoint, CGPoint, CGPoint, CGPoint)

    private(set) var all: [Curve] = []
    private var kinds: [UInt8] = []

    init(_ path: CGPath) {
        var last = CGPoint.zero, start = CGPoint.zero
        var curves: [Curve] = [], kinds: [UInt8] = []
        func line(to p: CGPoint) {
            curves.append((last, CGPoint(x: last.x + (p.x - last.x) / 3, y: last.y + (p.y - last.y) / 3),
                           CGPoint(x: last.x + (p.x - last.x) * 2 / 3, y: last.y + (p.y - last.y) * 2 / 3), p))
            kinds.append(1)
            last = p
        }
        path.applyWithBlock { element in
            let p = element.pointee.points
            switch element.pointee.type {
            case .moveToPoint:
                last = p[0]
                start = p[0]
            case .addLineToPoint:
                line(to: p[0])
            case .addQuadCurveToPoint:
                let c = p[0], e = p[1]
                curves.append((last, CGPoint(x: last.x + (c.x - last.x) * 2 / 3, y: last.y + (c.y - last.y) * 2 / 3),
                               CGPoint(x: e.x + (c.x - e.x) * 2 / 3, y: e.y + (c.y - e.y) * 2 / 3), e))
                kinds.append(2)
                last = e
            case .addCurveToPoint:
                curves.append((last, p[0], p[1], p[2]))
                kinds.append(2)
                last = p[2]
            case .closeSubpath:
                if last != start { line(to: start) }
            @unknown default:
                break
            }
        }
        all = curves
        self.kinds = kinds
    }

    static func same(_ a: CGPath, _ b: CGPath, within tolerance: CGFloat) -> Bool {
        let p = a.boundingBoxOfPath, q = b.boundingBoxOfPath
        guard abs(p.minX - q.minX) <= tolerance, abs(p.minY - q.minY) <= tolerance,
              abs(p.maxX - q.maxX) <= tolerance, abs(p.maxY - q.maxY) <= tolerance else { return false }
        let a = Curves(a), b = Curves(b)
        if a.follows(b, within: tolerance) { return true }
        return a.lies(on: b, within: tolerance) && b.lies(on: a, within: tolerance)
    }

    /// Whether both go through the same points in the same order, as the same arithmetic leaves them.
    private func follows(_ other: Curves, within tolerance: CGFloat) -> Bool {
        guard all.count == other.all.count, kinds == other.kinds else { return false }
        func near(_ p: CGPoint, _ q: CGPoint) -> Bool { abs(p.x - q.x) <= tolerance && abs(p.y - q.y) <= tolerance }
        return zip(all, other.all).allSatisfy { near($0.0, $1.0) && near($0.1, $1.1) && near($0.2, $1.2) && near($0.3, $1.3) }
    }

    /// Whether points all along this one lie on the other.
    private func lies(on other: Curves, within tolerance: CGFloat) -> Bool {
        guard !other.all.isEmpty else { return all.isEmpty }
        let boxes = other.all.map { c in
            let xs = [c.0.x, c.1.x, c.2.x, c.3.x], ys = [c.0.y, c.1.y, c.2.y, c.3.y]
            return CGRect(x: xs.min()!, y: ys.min()!, width: xs.max()! - xs.min()!, height: ys.max()! - ys.min()!).insetBy(dx: -tolerance, dy: -tolerance)
        }
        // Of an outline of thousands of curves, as many as tell.
        let step = max(1, all.count / 600)
        for i in stride(from: 0, to: all.count, by: step) {
            for t in [CGFloat(0), 0.27, 0.5, 0.77] {
                let p = BezierPath.point(on: all[i], at: t)
                let there = other.all.indices.contains { k in
                    let b = boxes[k]
                    return p.x >= b.minX && p.x <= b.maxX && p.y >= b.minY && p.y <= b.maxY && Self.distance(from: p, to: other.all[k]) <= tolerance
                }
                if !there { return false }
            }
        }
        return true
    }

    private static func distance(from p: CGPoint, to c: Curve) -> CGFloat {
        func far(_ t: CGFloat) -> CGFloat {
            let q = BezierPath.point(on: c, at: t)
            return hypot(q.x - p.x, q.y - p.y)
        }
        let n = 12
        var best = 0, least = CGFloat.infinity
        for i in 0...n { let d = far(CGFloat(i) / CGFloat(n)); if d < least { least = d; best = i } }
        // Between the two beside the nearest, closing in on it.
        var lo = CGFloat(max(best - 1, 0)) / CGFloat(n), hi = CGFloat(min(best + 1, n)) / CGFloat(n)
        for _ in 0..<40 {
            let a = lo + (hi - lo) / 3, b = hi - (hi - lo) / 3
            if far(a) < far(b) { hi = b } else { lo = a }
        }
        return min(least, far((lo + hi) / 2))
    }
}

// MARK: - Keeping the two together

nonisolated extension Node {
    /// Makes shapes combined and the outline they show fit together again: the shapes go along
    /// where the whole was sized or turned since it was last made, and then the whole is made
    /// again of them where they changed. `exactly` after a change made here; else an outline
    /// another Bezzle made, as near as can be seen the same, stays as it is.
    mutating func settleCombined(exactly: Bool) {
        guard isCombined, let how = combine, children.count > 1 else { return }
        bringShapesAlong()
        for i in children.indices where children[i].isCombined { children[i].settleCombined(exactly: exactly) }
        let corner = madeIn?.origin ?? .zero

        // To less than shows however near it is looked at, for what was changed here.
        let least = min(frame.width, frame.height), most = max(frame.width, frame.height)
        let tolerance = exactly ? 0.004 : max(min(max(0.05, most * 0.0005), least * 0.005), 0.004)
        guard !Combination.shows(self, children, how, within: tolerance) else { return }
        let shape = Combination.outline(of: children, how)
        guard !shape.isEmpty else {
            // Nothing shows, as under a shape that cuts all of it away: its place and shapes stay.
            path = ""
            pathBox = CGRect(origin: .zero, size: frame.size)
            return
        }
        guard var made = reshaped(to: shape, origin: CGPoint.zero - frame.origin) else { return }
        made.frame = made.frame.evened
        let d = made.frame.origin - frame.origin
        made.combine = how
        made.children = d == .zero ? children : children.map { var n = $0; n.frame = n.frame.offsetBy(dx: -d.x, dy: -d.y); return n }
        made.madeIn = CGRect(origin: corner + d, size: made.frame.size)
        made.madeTurned = madeTurned
        self = made
    }

    /// The same for all the shapes combined it holds, however deep.
    func settlingCombined() -> Node {
        guard !children.isEmpty else { return self }
        var n = self
        if n.isCombined { n.settleCombined(exactly: true) } else { n.children = children.map { $0.settlingCombined() } }
        return n
    }

    /// Takes the shapes combined in this along where it was sized or turned since it was made of them.
    mutating func bringShapesAlong() {
        guard isCombined else { return }
        let was = madeIn ?? CGRect(origin: .zero, size: frame.size), turned = madeTurned ?? 0
        let resized = abs(was.width - frame.width) > 1e-6 || abs(was.height - frame.height) > 1e-6
        if resized || turned != rotation {
            // Never quite to nothing, from which they could not be drawn out again.
            func share(_ now: CGFloat, _ then: CGFloat) -> CGFloat { then > 1e-6 ? max(now, 0.01) / then : 1 }
            let way = CGAffineTransform(translationX: frame.width / 2, y: frame.height / 2)
                .rotated(by: Geometry.radians(rotation))
                .scaledBy(x: share(frame.width, was.width), y: share(frame.height, was.height))
                .rotated(by: -Geometry.radians(turned))
                .translatedBy(x: -was.width / 2, y: -was.height / 2)
            children = children.map { $0.taken(along: way) }
        }
        madeIn = CGRect(origin: was.origin, size: frame.size)
        madeTurned = rotation == 0 ? nil : rotation
    }

    /// Whether `other`, the same shapes combined, holds them as this does, but for having been
    /// moved, sized or turned as one.
    func holdsSameShapes(as other: Node) -> Bool {
        var moved = self
        moved.frame = other.frame
        moved.rotation = other.rotation
        moved.bringShapesAlong()
        let placed: Set<String> = ["frame", "rotation", "path", "pathBox", "madeIn", "madeTurned"]
        func same(_ a: [Node], _ b: [Node]) -> Bool {
            a.count == b.count && zip(a, b).allSatisfy { x, y in
                func near(_ p: CGFloat, _ q: CGFloat) -> Bool { abs(p - q) <= 0.02 + 1e-4 * abs(p) }
                guard x.id == y.id, near(x.frame.minX, y.frame.minX), near(x.frame.minY, y.frame.minY),
                      near(x.frame.width, y.frame.width), near(x.frame.height, y.frame.height),
                      abs(Geometry.normalized(x.rotation - y.rotation)) < 0.05 else { return false }
                for field in LayerField.all where !placed.contains(field.name) && !field.same(x, y) { return false }
                // Those combined again in it go along as they are made; a path of its own, only where it is the same.
                return x.isCombined ? x.holdsSameShapes(as: y) : x.path == y.path && same(x.children, y.children)
            }
        }
        return same(moved.children, other.children)
    }

    /// One of the shapes combined taken along as they are all sized and turned: still the shape it
    /// was wherever one can be, or the outline it is squeezed into when stretched askew.
    private func taken(along way: CGAffineTransform) -> Node {
        var n = self
        if isGroup {
            n.frame.origin = frame.origin.applying(way)
            // From where the group starts, what it holds only turns and stretches.
            let inner = CGAffineTransform(a: way.a, b: way.b, c: way.c, d: way.d, tx: 0, ty: 0)
            n.children = children.map { $0.taken(along: inner) }
            n.mask = mask?.map { $0.taken(along: inner) }
            BezzleDocument.fitGroup(&n)
            return n
        }
        let a = Geometry.radians(rotation), c = cos(a), s = sin(a)
        // Where its own sides go.
        let across = CGPoint(x: way.a * c + way.c * s, y: way.b * c + way.d * s)
        let down = CGPoint(x: -way.a * s + way.c * c, y: -way.b * s + way.d * c)
        let w = hypot(across.x, across.y), h = hypot(down.x, down.y)
        if w > 0, h > 0, abs(across.x * down.x + across.y * down.y) <= 1e-4 * w * h {
            n.frame = CGRect(center: frame.center.applying(way), size: CGSize(width: frame.width * w, height: frame.height * h)).evened
            n.rotation = Geometry.normalized(atan2(Double(across.y), Double(across.x)) * 180 / .pi)
            return n
        }
        // Askew: shapes combined in it each go askew of their own.
        if isCombined {
            n.frame.origin = frame.origin.applying(way)
            let inner = CGAffineTransform(a: way.a, b: way.b, c: way.c, d: way.d, tx: 0, ty: 0)
            n.children = children.map { $0.taken(along: inner) }
            n.madeIn?.size = n.frame.size
            n.madeTurned = n.rotation == 0 ? nil : n.rotation
            return n
        }
        guard var p = kind == .path ? self : asPath(), let data = p.path, !data.isEmpty else { return n }
        var t = p.pathPlacement.concatenating(way)
        guard let outline = PathData.cgPath(data).copy(using: &t) else { return n }
        p.rotation = 0
        let box = outline.boundingBoxOfPath
        p.frame = box
        p.path = PathData.string(outline)
        p.pathBox = box
        return p
    }
}

nonisolated extension CGRect {
    /// Without the last digits the arithmetic of outlines leaves, so a shape a hundred points wide
    /// stays just that.
    var evened: CGRect {
        func even(_ v: CGFloat) -> CGFloat {
            let near = (v * 4).rounded() / 4
            return abs(v - near) < 1e-4 ? near : v
        }
        return CGRect(x: even(minX), y: even(minY), width: even(width), height: even(height))
    }
}

nonisolated extension BezzleDocument {
    /// Takes away the shapes a path still holds without saying how they are combined, as a design
    /// read has them after a Bezzle that does not know of them changed and kept it: the path is
    /// what that made of it, and they would be found and picked without being anywhere to see.
    mutating func repairCombined() {
        func left(_ nodes: [Node]) -> Bool { nodes.contains { !$0.children.isEmpty && !$0.isCombined && (!$0.isContainer || left($0.children)) } }
        func repair(_ nodes: inout [Node]) {
            for i in nodes.indices where !nodes[i].children.isEmpty && !nodes[i].isCombined {
                if nodes[i].isContainer { repair(&nodes[i].children) } else { nodes[i].flattenCombined() }
            }
        }
        if left(nodes) { repair(&nodes) }
        if let masters = components, left(masters) { repair(&components!) }
    }

    /// Makes the shapes combined that changed since `before` again, ahead of what carries a change
    /// on to other layers (a grid's cells, a deck's posts, a component's copies), which then have
    /// all of it to carry. `fitGroups` does the same for those.
    mutating func settleCombined(since before: BezzleDocument) {
        func settle(_ nodes: inout [Node], _ was: [Node]?) {
            for i in nodes.indices where !nodes[i].children.isEmpty {
                let then = was.flatMap { i < $0.count && $0[i].id == nodes[i].id ? $0[i] : nil }
                if let then, then == nodes[i] { continue }
                if nodes[i].isCombined { nodes[i].settleCombined(exactly: true) } else { settle(&nodes[i].children, then?.children) }
            }
        }
        func any(_ nodes: [Node]) -> Bool { nodes.contains { !$0.children.isEmpty && ($0.isCombined || any($0.children)) } }
        if any(nodes) { inPlace { settle(&$0, before.nodes) } }
        if let list = components, any(list) { settle(&components!, before.components) }
    }

    /// The shapes combined a layer lies in, and it is one of: not the one shown, but one it is made of.
    func combination(of id: UUID) -> Node? {
        parent(of: id).flatMap { $0.isCombined ? $0 : nil }
    }

    /// Whether a layer is part of shapes combined, however deep in groups: never drawn itself.
    func isPart(_ id: UUID) -> Bool { ancestors(of: id).contains(where: \.isCombined) }
}
