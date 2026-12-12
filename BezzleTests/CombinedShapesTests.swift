import Testing
import AppKit
@testable import Bezzle

/// Shapes combined into one that stay shapes: moved, sized, turned, taken out and put in
/// afterwards, with what they make made again each time, and the whole moved, sized, turned and
/// flipped with them in it. See `Combination`.
@MainActor
struct CombinedShapesTests {
    // MARK: - Benches

    static func shape(_ name: String, _ frame: CGRect, _ kind: Node.Kind = .rectangle, turn: Double = 0) -> Node {
        var n = Node(kind: kind, name: name, frame: frame)
        n.rotation = turn
        return n
    }

    /// On artboard A (at 100,100 on the canvas), a red square "Back" at 50,50 sized 100, with a
    /// 40 wide shape "Cutter" in its middle, at 80,80.
    private func bench(_ how: ShapeCombine? = .subtract, cutter: Node.Kind = .rectangle, at frame: CGRect = CGRect(x: 80, y: 80, width: 40, height: 40),
                       extra: [Node] = [], behind: [Node] = []) -> Bench {
        var back = Self.shape("Back", CGRect(x: 50, y: 50, width: 100, height: 100))
        back.fill.color = RGBA(r: 1, g: 0, b: 0)
        let bench = Bench(extra: behind + [back, Self.shape("Cutter", frame, cutter)] + extra)
        if let how {
            bench.store.selection = [bench.node("Back")!.id, bench.node("Cutter")!.id]
            bench.step { bench.store.combine(how) }
        }
        return bench
    }

    private func whole(_ bench: Bench) -> Node? { bench.store.doc.allNodes.first(where: \.isCombined) }

    private func near(_ a: CGRect?, _ b: CGRect, _ by: CGFloat = 0.05) -> Bool {
        guard let a else { return false }
        return abs(a.minX - b.minX) < by && abs(a.minY - b.minY) < by && abs(a.width - b.width) < by && abs(a.height - b.height) < by
    }

    /// Where a layer lies on the canvas.
    private func placed(_ name: String, _ bench: Bench) -> CGRect? {
        bench.node(name).flatMap { bench.store.doc.absoluteFrame(of: $0.id) }
    }

    /// Whether what they make covers a point of the canvas.
    private func covers(_ x: CGFloat, _ y: CGFloat, _ doc: BezzleDocument, _ id: UUID) -> Bool {
        doc.outline(of: id)?.contains(CGPoint(x: x, y: y)) == true
    }

    private func covers(_ x: CGFloat, _ y: CGFloat, _ bench: Bench) -> Bool {
        whole(bench).map { covers(x, y, bench.store.doc, $0.id) } ?? false
    }

    /// What must always hold: the outline is what the shapes make, its frame the box round it.
    private func check(_ doc: BezzleDocument, _ what: String = "", sourceLocation: SourceLocation = #_sourceLocation) {
        func visit(_ nodes: [Node]) {
            for n in nodes {
                if n.isCombined {
                    #expect(n.children.count > 1, "\(what): \(n.name) holds \(n.children.count)", sourceLocation: sourceLocation)
                    #expect(Combination.shows(n, n.children, n.combine!, within: 0.06), "\(what): \(n.name) does not show its shapes", sourceLocation: sourceLocation)
                    #expect(n.madeIn?.size == n.frame.size && (n.madeTurned ?? 0) == n.rotation, "\(what): \(n.name) not settled", sourceLocation: sourceLocation)
                } else {
                    #expect(n.combine == nil && n.madeIn == nil && n.madeTurned == nil, "\(what): \(n.name)", sourceLocation: sourceLocation)
                    if !n.isContainer { #expect(n.children.isEmpty, "\(what): \(n.name) holds layers", sourceLocation: sourceLocation) }
                }
                visit(n.children)
            }
        }
        visit(doc.nodes + doc.masters)
        var again = doc
        again.fitGroups()
        #expect(Self.differences(doc, again).isEmpty, "\(what): not fitted", sourceLocation: sourceLocation)
        let back = FlatDesign(doc).document()
        #expect(Self.differences(doc, back).isEmpty, "\(what): not the same from its flat design", sourceLocation: sourceLocation)
    }

    /// What something says with its numbers rounded, so that a last digit lost in adding is no difference.
    private static func told(_ value: Any) -> String {
        "\(value)".replacing(/-?\d+\.\d+(e-?\d+)?/) { m in
            let x = ((Double(m.output.0) ?? 0) * 1e6).rounded() / 1e6
            return "\(x == 0 ? 0 : x)"
        }
    }

    /// What differs between two copies of a design, told by layer and field.
    private static func differences(_ a: BezzleDocument, _ b: BezzleDocument) -> [String] {
        func all(_ nodes: [Node], _ path: String, _ out: inout [(String, Node)]) {
            for n in nodes {
                out.append((path + "/" + n.name, n))
                all(n.children, path + "/" + n.name, &out)
            }
        }
        var one: [(String, Node)] = [], two: [(String, Node)] = []
        all(a.nodes + a.masters, "", &one)
        all(b.nodes + b.masters, "", &two)
        guard one.map(\.1.id) == two.map(\.1.id) else { return ["other layers: \(one.map(\.0)) and \(two.map(\.0))"] }
        var out: [String] = []
        for ((path, x), (_, y)) in zip(one, two) {
            let mx = Dictionary(uniqueKeysWithValues: Mirror(reflecting: x).children.map { ($0.label ?? "", told($0.value)) })
            let my = Dictionary(uniqueKeysWithValues: Mirror(reflecting: y).children.map { ($0.label ?? "", told($0.value)) })
            for (k, v) in mx.sorted(by: { $0.key < $1.key }) where k != "children" && my[k] != v { out.append("\(path) \(k): \(v) became \(my[k] ?? "-")") }
        }
        return out
    }

    // MARK: - Moving the cutter

    @Test func theShapeThatCutsIsMovedAfterwards() throws {
        let bench = bench()
        let made = try #require(whole(bench))
        #expect(made.combine == .subtract && made.name == "Subtraction 1" && made.children.map(\.name) == ["Back", "Cutter"])
        #expect(near(placed("Back", bench), CGRect(x: 150, y: 150, width: 100, height: 100)))
        #expect(near(placed("Cutter", bench), CGRect(x: 180, y: 180, width: 40, height: 40)))
        #expect(!covers(200, 200, bench) && covers(160, 160, bench))
        check(bench.store.doc, "made")

        bench.step { bench.store.edit("Move") { $0.update(bench.node("Cutter")!.id) { $0.frame.origin.x -= 25 } } }
        #expect(covers(210, 200, bench) && !covers(160, 200, bench))
        #expect(near(placed("Cutter", bench), CGRect(x: 155, y: 180, width: 40, height: 40)))
        check(bench.store.doc, "moved")

        // Past the edge, it cuts a bay, and the square ends where it does.
        bench.step { bench.store.edit("Move") { $0.update(bench.node("Cutter")!.id) { $0.frame = CGRect(x: -10, y: -10, width: 40, height: 120) } } }
        let cut = try #require(whole(bench))
        #expect(near(bench.store.doc.absoluteFrame(of: cut.id), CGRect(x: 180, y: 150, width: 70, height: 100)))
        #expect(near(placed("Cutter", bench), CGRect(x: 140, y: 140, width: 40, height: 120)))
        #expect(near(placed("Back", bench), CGRect(x: 150, y: 150, width: 100, height: 100)))
        check(bench.store.doc, "bay")

        bench.undoLast()
        bench.undoLast()
        #expect(whole(bench) == made)
    }

    @Test func draggedByTheHoleItLeaves() throws {
        let bench = bench(cutter: .ellipse)
        let made = try #require(whole(bench))
        #expect(bench.store.selection == [made.id])
        // Nothing shows in the hole, and nothing lies behind it: the circle is what is dragged.
        bench.drag(CGPoint(x: 200, y: 200), CGPoint(x: 223, y: 211), flags: .command)
        #expect(bench.store.selection == [bench.node("Cutter")!.id])
        #expect(near(placed("Cutter", bench), CGRect(x: 203, y: 191, width: 40, height: 40)))
        #expect(near(bench.store.doc.absoluteFrame(of: made.id), CGRect(x: 150, y: 150, width: 100, height: 100)))
        #expect(covers(190, 190, bench) && !covers(223, 211, bench))
        check(bench.store.doc, "dragged")
        // And again, from where it is now, past the square's edge and back in one drag each.
        bench.drag(CGPoint(x: 223, y: 211), CGPoint(x: 260, y: 211), flags: .command)
        #expect(near(placed("Cutter", bench), CGRect(x: 240, y: 191, width: 40, height: 40)))
        #expect(near(placed("Back", bench), CGRect(x: 150, y: 150, width: 100, height: 100)))
        bench.drag(CGPoint(x: 262, y: 211), CGPoint(x: 202, y: 201), flags: .command)
        #expect(near(placed("Cutter", bench), CGRect(x: 180, y: 181, width: 40, height: 40)))
        bench.undoLast()
        bench.undoLast()
        bench.undoLast()
        #expect(whole(bench) == made)
    }

    @Test func pickedAsAGroupIs() throws {
        let photo = Self.shape("Photo", CGRect(x: 20, y: 20, width: 200, height: 200))
        let bench = bench(behind: [photo])
        let made = try #require(whole(bench)), back = bench.node("Back")!.id, cutter = bench.node("Cutter")!.id
        // What shows through the hole is picked through it.
        bench.click(CGPoint(x: 200, y: 200))
        #expect(bench.store.selection == [bench.node("Photo")!.id])
        bench.click(CGPoint(x: 160, y: 160))
        #expect(bench.store.selection == [made.id])
        // A double click goes in, and then each of them is there, the one that cuts too.
        bench.click(CGPoint(x: 160, y: 160), clicks: 2)
        #expect(bench.store.selection == [back])
        bench.click(CGPoint(x: 200, y: 200))
        #expect(bench.store.selection == [cutter])
        bench.click(CGPoint(x: 160, y: 160))
        #expect(bench.store.selection == [back])
        // Beside them all, out again.
        bench.click(CGPoint(x: 130, y: 130))
        #expect(bench.store.selection == [bench.node("Photo")!.id])
        #expect(bench.store.editingPath == nil)
    }

    @Test func aDoubleClickInTheHoleHoldsTheShapeThatCuts() throws {
        let bench = bench()
        bench.click(CGPoint(x: 200, y: 200))
        bench.click(CGPoint(x: 200, y: 200), clicks: 2)
        #expect(bench.store.selection == [bench.node("Cutter")!.id] && bench.store.editingPath == nil)
        #expect(bench.node("Cutter")?.kind == .rectangle)
    }

    // MARK: - Every way of combining

    @Test func eachWayIsMadeAgainOfItsShapes() throws {
        for how in ShapeCombine.allCases {
            let bench = bench(how, at: CGRect(x: 100, y: 100, width: 100, height: 100))
            let cutter = try #require(bench.node("Cutter")?.id)
            check(bench.store.doc, "\(how)")
            bench.step { bench.store.edit("Move") { $0.update(cutter) { $0.frame.origin.x += 20; $0.frame.origin.y -= 20 } } }
            let frame = bench.store.doc.absoluteFrame(of: try #require(whole(bench)).id)
            switch how {
            case .union, .exclude: #expect(near(frame, CGRect(x: 150, y: 150, width: 170, height: 130)), "\(how)")
            case .subtract: #expect(near(frame, CGRect(x: 150, y: 150, width: 100, height: 100)), "\(how)")
            case .intersect: #expect(near(frame, CGRect(x: 220, y: 180, width: 30, height: 70)), "\(how)")
            }
            #expect(covers(160, 160, bench) == (how != .intersect), "\(how)")
            #expect(covers(235, 220, bench) == (how == .union || how == .intersect), "\(how)")
            #expect(covers(300, 220, bench) == (how == .union || how == .exclude), "\(how)")
            #expect(near(placed("Cutter", bench), CGRect(x: 220, y: 180, width: 100, height: 100)), "\(how)")
            check(bench.store.doc, "\(how) moved")
        }
    }

    @Test func combinedAnotherWayLater() throws {
        let bench = bench(at: CGRect(x: 100, y: 100, width: 100, height: 100))
        let id = try #require(whole(bench)?.id)
        bench.step { bench.store.combine(.intersect) }
        #expect(whole(bench)?.combine == .intersect && whole(bench)?.name == "Intersection 1" && whole(bench)?.id == id)
        #expect(near(bench.store.doc.absoluteFrame(of: id), CGRect(x: 200, y: 200, width: 50, height: 50)))
        #expect(near(placed("Back", bench), CGRect(x: 150, y: 150, width: 100, height: 100)))
        // From one of them, the same; a name given stays.
        bench.step { bench.store.edit("Rename") { $0.update(id) { $0.name = "Logo" } } }
        bench.store.selection = [bench.node("Cutter")!.id]
        bench.step { bench.store.combine(.union) }
        #expect(whole(bench)?.combine == .union && whole(bench)?.name == "Logo")
        #expect(near(bench.store.doc.absoluteFrame(of: id), CGRect(x: 150, y: 150, width: 150, height: 150)))
        check(bench.store.doc, "another way")
    }

    @Test func morecutFromTheSameShapeGoesInWithTheRest() throws {
        let bench = bench(extra: [Self.shape("Second", CGRect(x: 55, y: 55, width: 10, height: 10))])
        bench.store.selection = [whole(bench)!.id, bench.node("Second")!.id]
        bench.step { bench.store.combine(.subtract) }
        #expect(whole(bench)?.children.map(\.name) == ["Back", "Cutter", "Second"] && bench.a.children.count == 1)
        #expect(!covers(160, 160, bench) && !covers(200, 200, bench) && covers(170, 170, bench))
        check(bench.store.doc, "two cutters")
        // Combined another way with something else, it is one of the shapes, with its own in it.
        let other = Self.shape("Other", CGRect(x: 140, y: 140, width: 40, height: 40))
        bench.step { bench.store.add(other, onto: bench.a.id) }
        bench.store.selection = [whole(bench)!.id, bench.node("Other")!.id]
        bench.step { bench.store.combine(.union) }
        let outer = try #require(bench.a.children.first)
        #expect(outer.combine == .union && outer.children.map(\.name) == ["Subtraction 1", "Other"] && outer.children[0].children.count == 3)
        bench.step { bench.store.edit("Move") { $0.update(bench.node("Second")!.id) { $0.frame.origin.x += 80 } } }
        #expect(covers(160, 160, bench.store.doc, outer.id) && !covers(240, 160, bench.store.doc, outer.id))
        check(bench.store.doc, "nested")
    }

    // MARK: - The whole moved, sized, turned and flipped

    @Test func theShapesGoWithTheWhole() throws {
        let bench = bench(cutter: .ellipse)
        let id = try #require(whole(bench)?.id)
        bench.step { bench.store.edit("Move") { $0.update(id) { $0.frame.origin.x += 30 } } }
        #expect(near(placed("Cutter", bench), CGRect(x: 210, y: 180, width: 40, height: 40)))
        check(bench.store.doc, "moved")

        // Twice as wide from its right edge, by its handle.
        bench.drag(CGPoint(x: 280, y: 200), CGPoint(x: 380, y: 200), flags: .command)
        #expect(near(bench.store.doc.absoluteFrame(of: id), CGRect(x: 180, y: 150, width: 200, height: 100)))
        #expect(near(placed("Cutter", bench), CGRect(x: 240, y: 180, width: 80, height: 40)))
        #expect(bench.node("Cutter")?.kind == .ellipse)
        check(bench.store.doc, "sized")

        bench.step { bench.store.edit("Turn") { $0.update(id) { $0.turn(to: 90) } } }
        #expect(near(placed("Back", bench), CGRect(x: 180, y: 150, width: 200, height: 100)))
        #expect(bench.node("Back")?.rotation == 90 && whole(bench)?.rotation == 90)
        #expect(covers(280, 110, bench) && !covers(280, 170, bench) && !covers(200, 200, bench))
        check(bench.store.doc, "turned")

        // Turned, the circle moved up the canvas is moved along the whole.
        bench.step { bench.store.edit("Move") { $0.update(bench.node("Cutter")!.id) { $0.frame.origin.y += 40 } } }
        #expect(covers(280, 170, bench) && !covers(280, 270, bench))
        check(bench.store.doc, "moved turned")

        bench.step { bench.store.edit("Flip") { $0.flip([id], horizontally: false) } }
        #expect(!covers(280, 130, bench) && covers(280, 270, bench))
        check(bench.store.doc, "flipped")
    }

    @Test func turnedALittleAndSizedTheyStayWhereTheyLook() throws {
        let bench = bench(at: CGRect(x: 60, y: 60, width: 30, height: 20))
        let id = try #require(whole(bench)?.id)
        bench.step { bench.store.edit("Turn") { $0.update(id) { $0.turn(to: 30) } } }
        check(bench.store.doc, "turned")
        // Sized along its own sides: each still a rectangle.
        bench.step { bench.store.edit("Size") { $0.update(id) { $0.resize(to: CGSize(width: 200, height: 50), byHeight: false) } } }
        #expect(bench.node("Cutter")?.kind == .rectangle && bench.node("Cutter")?.rotation == 30)
        #expect(near(CGRect(origin: .zero, size: bench.node("Cutter")!.frame.size), CGRect(x: 0, y: 0, width: 60, height: 10)))
        check(bench.store.doc, "sized")
        bench.step { bench.store.edit("Turn") { $0.update(id) { $0.turn(to: 0) } } }
        #expect(bench.node("Cutter")?.rotation == 0)
        let made = try #require(bench.node("Subtraction 1"))
        #expect(near(bench.node("Cutter")?.frame, CGRect(x: 20, y: 5, width: 60, height: 10)))
        #expect(near(CGRect(origin: .zero, size: made.frame.size), CGRect(x: 0, y: 0, width: 200, height: 50)))
    }

    @Test func aTurnedCutterSquashedIsTheOutlineItShows() throws {
        let bench = bench(nil)
        bench.step { bench.store.edit("Turn") { $0.update(bench.node("Cutter")!.id) { $0.rotation = 45 } } }
        bench.store.selection = [bench.node("Back")!.id, bench.node("Cutter")!.id]
        bench.step { bench.store.combine(.subtract) }
        let id = try #require(whole(bench)?.id)
        bench.step { bench.store.edit("Size") { $0.update(id) { $0.resize(to: CGSize(width: 200, height: 100), byHeight: false) } } }
        // A diamond twice as wide as it is high.
        let half = 20 * CGFloat(2).squareRoot()
        #expect(!covers(250 + 2 * half - 2, 200, bench) && covers(250 + 2 * half + 2, 200, bench) && !covers(250, 200 - half + 1, bench) && covers(250, 200 - half - 1, bench))
        check(bench.store.doc, "squashed")
    }

    @Test func flippedWithItsShapes() throws {
        let bench = bench(at: CGRect(x: 60, y: 70, width: 20, height: 30))
        let id = try #require(whole(bench)?.id)
        bench.step { bench.store.edit("Turn") { $0.update(id) { $0.turn(to: 20) } } }
        let before = try #require(bench.store.doc.outline(of: id))
        bench.step { bench.store.edit("Flip") { $0.flip([id], horizontally: true) } }
        check(bench.store.doc, "flipped")
        #expect(whole(bench)?.rotation == -20 && bench.node("Cutter")?.rotation == -20)
        let after = try #require(bench.store.doc.outline(of: id)), c = before.boundingBoxOfPath.midX
        for p in [CGPoint(x: 178, y: 172), CGPoint(x: 200, y: 200), CGPoint(x: 170, y: 190), CGPoint(x: 225, y: 240)] {
            #expect(before.contains(p) == after.contains(CGPoint(x: 2 * c - p.x, y: p.y)))
        }
        bench.step { bench.store.edit("Flip") { $0.flip([id], horizontally: true) } }
        #expect(bench.node("Cutter")?.rotation == 20)
        check(bench.store.doc, "flipped back")
    }

    // MARK: - Taken apart

    @Test func ungroupedTheyAreWhatTheyWere() throws {
        let bench = bench(nil, cutter: .ellipse)
        let back = bench.node("Back")!, cutter = bench.node("Cutter")!
        bench.store.selection = [back.id, cutter.id]
        bench.step { bench.store.combine(.subtract) }
        #expect(bench.store.canUngroup)
        bench.step { bench.store.ungroup() }
        #expect(bench.a.children == [back, cutter] && bench.store.selection == [back.id, cutter.id])
        bench.undoLast()
        // Coloured meanwhile, the one at the back has that colour.
        bench.step { bench.store.edit("Fill") { $0.update(whole(bench)!.id) { $0.fill.color = RGBA(r: 0, g: 0, b: 1) } } }
        bench.store.selection = [whole(bench)!.id]
        bench.step { bench.store.ungroup() }
        #expect(bench.node("Back")?.fill.color == RGBA(r: 0, g: 0, b: 1) && bench.node("Cutter")?.fill == cutter.fill)
        check(bench.store.doc, "ungrouped")
    }

    @Test func deletingOneLeavesTheOther() throws {
        let bench = bench()
        let id = try #require(whole(bench)?.id)
        bench.store.selection = [bench.node("Cutter")!.id]
        bench.step { bench.store.deleteSelection() }
        let left = try #require(bench.store.node(id))
        #expect(left.kind == .rectangle && left.name == "Back" && left.children.isEmpty && left.combine == nil)
        #expect(near(bench.store.doc.absoluteFrame(of: id), CGRect(x: 150, y: 150, width: 100, height: 100)))
        #expect(left.fill.color == RGBA(r: 1, g: 0, b: 0))
        check(bench.store.doc, "one left")
        bench.undoLast()
        #expect(whole(bench)?.children.count == 2)
        bench.store.selection = whole(bench)!.children.map(\.id)
        bench.step { bench.store.deleteSelection() }
        #expect(bench.a.children.isEmpty)
        check(bench.store.doc, "none left")
    }

    @Test func convertedToAPathItIsOne() throws {
        let bench = bench()
        let made = try #require(whole(bench))
        #expect(bench.store.canConvertToPath)
        // Its points are its shapes' until then.
        bench.store.editPoints()
        #expect(bench.store.editingPath == nil)
        bench.step { bench.store.convertToPath() }
        let n = try #require(bench.store.node(made.id))
        #expect(n.kind == .path && n.combine == nil && n.children.isEmpty && n.path == made.path && n.frame == made.frame)
        #expect(bench.store.node(made.children[0].id) == nil)
        bench.store.editPoints()
        #expect(bench.store.editingPath == made.id)
        check(bench.store.doc, "converted")
    }

    @Test func whatIsNoShapeStaysOutside() throws {
        let bench = bench()
        let id = try #require(whole(bench)?.id)
        var words = Node(kind: .text, name: "Words", frame: CGRect(x: 0, y: 0, width: 60, height: 20))
        words.text = "Hello"
        bench.step { bench.store.edit("Put In") { $0.attach(words, to: id) } }
        #expect(bench.a.children.map(\.name) == ["Subtraction 1", "Words"] && whole(bench)?.children.count == 2)
        check(bench.store.doc, "words")
    }

    @Test func cutAllAwayItsShapesAreStillThere() throws {
        let bench = bench()
        let id = try #require(whole(bench)?.id), cutter = bench.node("Cutter")!.id
        bench.step { bench.store.edit("Size") { $0.update(cutter) { $0.frame = CGRect(x: -10, y: -10, width: 120, height: 120) } } }
        #expect(bench.store.node(id)?.path == "" && bench.store.node(id)?.children.count == 2)
        check(bench.store.doc, "nothing shows")
        // Still taken hold of where it lies.
        bench.store.selection = [id]
        bench.drag(CGPoint(x: 200, y: 200), CGPoint(x: 260, y: 200), flags: .command)
        #expect(near(bench.store.doc.absoluteFrame(of: id), CGRect(x: 150, y: 150, width: 50, height: 100)))
        check(bench.store.doc, "shows again")
    }

    @Test func hiddenOneTakesNoPart() throws {
        let bench = bench()
        bench.step { bench.store.setHidden(true, [bench.node("Cutter")!.id]) }
        #expect(covers(200, 200, bench))
        check(bench.store.doc, "hidden")
        bench.step { bench.store.setHidden(false, [bench.node("Cutter")!.id]) }
        #expect(!covers(200, 200, bench))
    }

    @Test func anotherShapeGoesInFromTheList() throws {
        var other = Self.shape("Other", CGRect(x: 50, y: 50, width: 20, height: 20))
        other.exports = []
        other.transform3D = Transform3D()
        var words = Node(kind: .text, name: "Words", frame: CGRect(x: 10, y: 10, width: 60, height: 20))
        words.text = "Hello"
        let bench = bench(extra: [other, words])
        let made = try #require(whole(bench)), id = try #require(bench.node("Other")?.id)
        let board = bench.a
        let rows = [ListedLayer(node: bench.node("Words")!, depth: 0, parent: board.id), ListedLayer(node: bench.node("Other")!, depth: 0, parent: board.id),
                    ListedLayer(node: made, depth: 0, parent: board.id)] + made.children.reversed().map { ListedLayer(node: $0, depth: 1, parent: made.id) }
        let drop = LayerDrop(doc: bench.store.doc, rows: rows, board: board, isShut: { _ in false })
        #expect(drop.canHold(rows[2], rows[1]) && !drop.canHold(rows[2], rows[0]))
        #expect(drop.destination(for: rows[1], spot: .gap(4))?.parent == made.id && drop.destination(for: rows[0], spot: .gap(4)) == nil)
        #expect(drop.destination(for: rows[1], spot: .gap(3))?.parent == made.id && drop.destination(for: rows[0], spot: .gap(3)) == nil)
        bench.step { bench.store.move(id, to: made.id, at: 2) }
        #expect(whole(bench)?.children.map(\.name) == ["Back", "Cutter", "Other"])
        #expect(near(placed("Other", bench), CGRect(x: 150, y: 150, width: 20, height: 20)) && !covers(160, 160, bench))
        #expect(bench.node("Other")?.transform3D == nil && bench.node("Other")?.exports == nil)
        check(bench.store.doc, "in")
        // And one out again, where it lay.
        bench.step { bench.store.move(bench.node("Cutter")!.id, to: board.id, at: 0) }
        #expect(near(placed("Cutter", bench), CGRect(x: 180, y: 180, width: 40, height: 40)) && covers(200, 200, bench) && !covers(160, 160, bench))
        check(bench.store.doc, "out")
    }

    @Test func awayFromTheDesignItIsOneLayer() throws {
        let bench = bench()
        let id = try #require(whole(bench)?.id)
        bench.store.selection = [bench.node("Cutter")!.id]
        bench.store.prototyping = true
        #expect(bench.store.selection == [id])
        bench.store.selection = [bench.node("Back")!.id, bench.node("Cutter")!.id]
        #expect(bench.store.selection == [id])
        bench.store.prototyping = false
        bench.store.selection = [bench.node("Cutter")!.id]
        #expect(bench.store.selection == [bench.node("Cutter")!.id])
    }

    @Test func returnAndEscapeGoInAndOut() throws {
        let bench = bench()
        let id = try #require(whole(bench)?.id)
        func key(_ code: UInt16) {
            bench.step {
                bench.canvas.keyDown(with: NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 0, context: nil,
                                                            characters: "", charactersIgnoringModifiers: "", isARepeat: false, keyCode: code)!)
            }
        }
        key(36)
        #expect(bench.store.selection == [bench.node("Cutter")!.id] && bench.store.editingPath == nil)
        key(123)
        #expect(near(placed("Cutter", bench), CGRect(x: 179, y: 180, width: 40, height: 40)))
        key(53)
        #expect(bench.store.selection == [id])
        key(36)
        key(51)
        #expect(bench.store.selection == [id] && bench.store.node(id)?.kind == .rectangle)
    }

    // MARK: - Kept, shared, and in older Bezzles

    @Test func keptInTheFileAndReadByOthers() throws {
        let bench = bench()
        let data = try JSONEncoder().encode(bench.store.doc)
        let read = try JSONDecoder().decode(BezzleDocument.self, from: data)
        #expect(read == bench.store.doc)
        let text = String(decoding: data, as: UTF8.self)
        #expect(text.contains(#""combine":"subtract""#))
        // A design without any says nothing of it.
        let plain = try JSONEncoder().encode(Bench(extra: [Self.shape("R", CGRect(x: 0, y: 0, width: 10, height: 10))]).store.doc)
        #expect(!String(decoding: plain, as: UTF8.self).contains("madeIn") && !String(decoding: plain, as: UTF8.self).contains("combine"))

        // Kept by a Bezzle that knows nothing of it, which keeps the layers but not how they are combined.
        var old = bench.store.doc
        let id = whole(bench)!.id
        old.update(id) { $0.combine = nil; $0.madeIn = nil; $0.frame.origin.x += 10 }
        // Opened again, the shapes it still holds are gone at once, and not only at the next change.
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("BezzleTests-\(UUID().uuidString).bezzle")
        defer { try? FileManager.default.removeItem(at: file) }
        try DesignFile.write(old, to: file)
        let opened = try DesignFile.read(file)
        #expect(old.allNodes.contains { $0.name == "Cutter" } && !opened.allNodes.contains { $0.name == "Cutter" })
        #expect(opened.node(id)?.children.isEmpty == true && opened.node(id)?.path == old.node(id)?.path)
        // Those still combined stay as they are.
        try DesignFile.write(bench.store.doc, to: file)
        #expect(try DesignFile.read(file) == bench.store.doc)
        old.fitGroups()
        let path = try #require(old.node(id))
        #expect(path.kind == .path && path.children.isEmpty && path.path == whole(bench)?.path)
        check(old, "kept by an older one")
    }

    @Test func movedByAnOlderBezzleTheShapesGoAlong() throws {
        let bench = bench(at: CGRect(x: 40, y: 80, width: 40, height: 40))
        let id = try #require(whole(bench)?.id), cutter = bench.node("Cutter")!.id
        // What an older one changes of a shared design: the frame, and nothing it does not show.
        var flat = FlatDesign(bench.store.doc)
        flat.entries[id]?.node.frame.origin.x += 77
        flat.entries[id]?.node.frame.size.width *= 2
        let doc = flat.document()
        #expect(near(doc.absoluteFrame(of: id), CGRect(x: 227, y: 150, width: 200, height: 100)))
        #expect(near(doc.absoluteFrame(of: cutter), CGRect(x: 207, y: 180, width: 80, height: 40)))
        check(doc, "moved by an older one")
    }

    @Test func twoPeopleChangeIt() throws {
        let start = bench(at: CGRect(x: 40, y: 80, width: 40, height: 40)).store.doc
        let id = start.allNodes.first(where: \.isCombined)!.id
        let cutter = start.allNodes.first { $0.name == "Cutter" }!.id, back = start.allNodes.first { $0.name == "Back" }!.id
        // One moves the cutter out of the edge, so the frame grows; the other the whole.
        var mine = start, theirs = start
        mine.update(cutter) { $0.frame.origin.x += 40 }
        mine.fitGroups(since: start)
        theirs.update(id) { $0.frame.origin.y += 60 }
        theirs.fitGroups(since: start)
        for (a, b) in [(mine, theirs), (theirs, mine)] {
            let both = FlatDesign.apply(from: start, to: a, onto: b)
            let f = try #require(both.absoluteFrame(of: id)), c = try #require(both.absoluteFrame(of: cutter)), k = try #require(both.absoluteFrame(of: back))
            #expect(near(f, CGRect(x: 150, y: 210, width: 100, height: 100)))
            #expect(near(c, CGRect(x: 180, y: 240, width: 40, height: 40)))
            #expect(near(k, CGRect(x: 150, y: 210, width: 100, height: 100)))
            check(both, "both")
        }
        // One moves the cutter, the other the shape at the back: both where each put them.
        var other = start
        other.update(back) { $0.frame.size.width += 50 }
        other.fitGroups(since: start)
        let both = FlatDesign.apply(from: start, to: mine, onto: other)
        #expect(near(both.absoluteFrame(of: cutter), CGRect(x: 180, y: 180, width: 40, height: 40)))
        #expect(near(both.absoluteFrame(of: back), CGRect(x: 150, y: 150, width: 150, height: 100)))
        check(both, "two shapes")
    }

    @Test func anotherBezzlesOutlineOfTheSameShapesStays() throws {
        let bench = bench(cutter: .ellipse)
        let id = try #require(whole(bench)?.id)
        var doc = bench.store.doc
        // The same outline with every curve cut in two, as another library draws it.
        doc.update(id) { n in
            n.path = n.path.map { data in
                let out = CGMutablePath()
                var last = CGPoint.zero
                PathData.cgPath(data).applyWithBlock { e in
                    let p = e.pointee.points
                    switch e.pointee.type {
                    case .moveToPoint: out.move(to: p[0]); last = p[0]
                    case .addLineToPoint:
                        out.addLine(to: CGPoint(x: (last.x + p[0].x) / 2, y: (last.y + p[0].y) / 2))
                        out.addLine(to: p[0])
                        last = p[0]
                    case .addCurveToPoint:
                        let c = (last, p[0], p[1], p[2])
                        for (a, b) in [(CGFloat(0), CGFloat(0.5)), (0.5, 1)] {
                            let part = BezierPath.part(of: c, from: a, to: b)
                            out.addCurve(to: part.3, control1: part.1, control2: part.2)
                        }
                        last = p[2]
                    case .closeSubpath: out.closeSubpath()
                    default: break
                    }
                }
                return PathData.string(out)
            }
        }
        let theirs = doc.node(id)?.path
        #expect(theirs != whole(bench)?.path)
        #expect(FlatDesign(doc).document().node(id)?.path == theirs)
        // But not once a shape in it is elsewhere.
        doc.update(bench.node("Cutter")!.id) { $0.frame.origin.x += 1 }
        #expect(FlatDesign(doc).document().node(id)?.path != theirs)
    }

    // MARK: - In grids, decks and components

    @Test func everyCellOfAGridFollows() throws {
        let bench = bench()
        bench.step { bench.store.makeRepeatGrid() }
        let grid = try #require(bench.store.selection.first)
        bench.step { bench.store.changeGrid(grid, "Repeat") { $0.columns = 3; $0.columnGap = 10 } }
        let cells = try #require(bench.store.node(grid)).children
        #expect(cells.count == 3 && cells.allSatisfy(\.isCombined))
        check(bench.store.doc, "grid")
        // The cutter of the second cell moved and made smaller.
        bench.step { bench.store.edit("Move") { $0.update(cells[1].children[1].id) { $0.frame = CGRect(x: 5, y: 5, width: 20, height: 20) } } }
        for cell in try #require(bench.store.node(grid)).children {
            #expect(near(cell.children[1].frame, CGRect(x: 5, y: 5, width: 20, height: 20)))
        }
        check(bench.store.doc, "grid cutter moved")
        // And cut out of its edge, which makes every cell narrower.
        bench.step { bench.store.edit("Move") { $0.update(cells[2].children[1].id) { $0.frame = CGRect(x: -5, y: -5, width: 25, height: 120) } } }
        for cell in try #require(bench.store.node(grid)).children { #expect(near(CGRect(origin: .zero, size: cell.frame.size), CGRect(x: 0, y: 0, width: 80, height: 100))) }
        check(bench.store.doc, "grid edge cut")
    }

    @Test func everyCopyOfAComponentFollows() throws {
        let label = Self.shape("Bar", CGRect(x: 50, y: 170, width: 100, height: 10))
        let bench = bench(extra: [label])
        bench.store.canvasSize = CGSize(width: 1200, height: 800)
        bench.store.selection = bench.a.children.map(\.id)
        bench.step { bench.store.makeComponent() }
        let first = bench.store.selection[0]
        bench.step { bench.store.duplicateSelection(offset: CGPoint(x: 130, y: 0)) }
        let second = bench.store.selection[0]
        func shape(_ copy: UUID) -> Node? { bench.store.node(copy)?.children.first(where: \.isCombined) }
        check(bench.store.doc, "component")

        bench.step { bench.store.edit("Move") { $0.update(shape(second)!.children[1].id) { $0.frame.origin.x = 5 } } }
        #expect(near(shape(first)?.children[1].frame, CGRect(x: 5, y: 30, width: 40, height: 40)))
        #expect(near(bench.store.doc.masters[0].children.first(where: \.isCombined)?.children[1].frame, CGRect(x: 5, y: 30, width: 40, height: 40)))
        check(bench.store.doc, "cutter moved in a copy")

        // The copy made twice as wide, and then its cutter moved: in the other, half as far.
        let f = try #require(bench.store.node(second)?.frame)
        bench.step { bench.store.edit("Size") { $0.update(second) { $0.resize(to: CGSize(width: f.width * 2, height: f.height), byHeight: false) } } }
        #expect(near(shape(second)?.children[1].frame, CGRect(x: 10, y: 30, width: 80, height: 40)))
        #expect(near(shape(first)?.children[1].frame, CGRect(x: 5, y: 30, width: 40, height: 40)))
        check(bench.store.doc, "copy sized")
        bench.step { bench.store.edit("Move") { $0.update(shape(second)!.children[1].id) { $0.frame.origin.x = 100 } } }
        #expect(near(shape(first)?.children[1].frame, CGRect(x: 50, y: 30, width: 40, height: 40)))
        check(bench.store.doc, "moved in the sized copy")

        // Turned as a whole, the copy alone turns; its cutter moved then, the others' move as it did in it.
        bench.step { bench.store.edit("Turn") { $0.update(first) { $0.turn(to: 90) } } }
        #expect(shape(first)?.rotation == 90 && shape(second)?.rotation == 0)
        check(bench.store.doc, "copy turned")
        bench.step { bench.store.edit("Flip") { $0.flip([second], horizontally: true) } }
        #expect(near(shape(second)?.children[1].frame, CGRect(x: 20, y: 30, width: 80, height: 40)))
        #expect(near(bench.store.doc.masters[0].children.first(where: \.isCombined)?.children[1].frame, CGRect(x: 50, y: 30, width: 40, height: 40)))
        check(bench.store.doc, "copy flipped")
    }

    @Test func everyPostOfADeckFollows() throws {
        let bench = bench()
        bench.step { bench.store.addPost(to: bench.a.id) }
        bench.step { bench.store.addPost(to: bench.a.id) }
        let posts = bench.a.children.filter(\.isCombined)
        #expect(posts.count >= 2)
        check(bench.store.doc, "deck")
        bench.step { bench.store.edit("Move") { $0.update(posts[0].children[1].id) { $0.frame.origin.x += 10 } } }
        #expect(bench.a.children.filter(\.isCombined).allSatisfy { near($0.children[1].frame, CGRect(x: 40, y: 30, width: 40, height: 40)) })
        check(bench.store.doc, "deck cutter moved")
    }

    // MARK: - Masks, the knife, pieces

    @Test func itHoldsAPictureAsAnyShapeDoes() throws {
        let photo = Self.shape("Photo", CGRect(x: 20, y: 20, width: 200, height: 200))
        let bench = bench(behind: [photo])
        bench.store.selection = [whole(bench)!.id, bench.node("Photo")!.id]
        let plan = try #require(bench.store.doc.maskPlan(bench.store.selection))
        bench.step { bench.store.edit("Mask") { $0.mask(plan) } }
        #expect(bench.a.children.first?.isMask == true && bench.a.children.first?.holder?.isCombined == true)
        bench.step { bench.store.edit("Move") { $0.update(bench.node("Cutter")!.id) { $0.frame = CGRect(x: -10, y: -10, width: 50, height: 120) } } }
        #expect(near(bench.store.doc.absoluteFrame(of: bench.a.children[0].id), CGRect(x: 190, y: 150, width: 60, height: 100)))
        #expect(near(placed("Photo", bench), CGRect(x: 120, y: 120, width: 200, height: 200)))
        check(bench.store.doc, "mask")
    }

    @Test func cutOrReshapedItIsAPathOfItsOwn() throws {
        let bench = bench()
        let line = CGMutablePath()
        line.move(to: CGPoint(x: 120, y: 160))
        line.addLine(to: CGPoint(x: 280, y: 160))
        bench.step { _ = bench.store.cut(along: line) }
        #expect(bench.a.children.count == 2 && bench.a.children.allSatisfy { $0.kind == .path && $0.combine == nil && $0.children.isEmpty })
        check(bench.store.doc, "cut")
    }

    // MARK: - At random

    private struct Seeded: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }
    }

    /// Whatever is done to the whole or to its shapes, in any order, they stay together; and undone,
    /// everything is as it was.
    @Test func anythingInAnyOrder() throws {
        for seed in 1...12 as ClosedRange<UInt64> {
            var random = Seeded(state: seed)
            let bench = bench(ShapeCombine.allCases[Int(seed) % 4], cutter: seed % 2 == 0 ? .ellipse : .rectangle, at: CGRect(x: 90, y: 70, width: 90, height: 50),
                              extra: [Self.shape("Third", CGRect(x: 60, y: 110, width: 30, height: 70), .ellipse, turn: 15)])
            if seed % 3 == 0, let id = whole(bench)?.id {
                bench.store.selection = [id, bench.node("Third")!.id]
                bench.step { bench.store.combine(ShapeCombine.allCases[Int(seed / 3) % 4]) }
            }
            let start = bench.store.doc
            var steps = 0
            for step in 1...25 {
                let ids = bench.store.doc.allNodes.filter { !$0.isArtboard && ($0.isCombined || bench.store.doc.isPart($0.id)) }.map(\.id)
                guard let id = ids.randomElement(using: &random) else { break }
                let x = CGFloat(Int.random(in: -30...30, using: &random)), y = CGFloat(Int.random(in: -30...30, using: &random))
                let what = Int.random(in: 0..<6, using: &random)
                bench.step {
                    bench.store.edit("Change") { doc in
                        switch what {
                        case 0, 1: doc.update(id) { $0.frame = $0.frame.offsetBy(dx: x, dy: y) }
                        case 2: doc.update(id) { $0.resize(to: CGSize(width: max($0.frame.width + x, 8), height: max($0.frame.height + y, 8)), byHeight: false) }
                        case 3: doc.update(id) { $0.turn(to: $0.rotation + Double(x)) }
                        case 4: doc.flip([id], horizontally: x > 0)
                        default: if let m = doc.node(id), m.isCombined { doc.recombine(id, ShapeCombine.allCases[abs(Int(x)) % 4]) }
                        }
                    }
                }
                steps += 1
                check(bench.store.doc, "seed \(seed), step \(step), \(what)")
            }
            for _ in 0..<steps { bench.undoLast() }
            #expect(Self.differences(start, bench.store.doc).isEmpty, "seed \(seed)")
        }
    }
}
