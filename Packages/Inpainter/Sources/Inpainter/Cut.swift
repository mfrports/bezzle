/// The cheapest way to split points in two, where each has a price for being on either side and
/// each two neighbours a price for being parted: Boykov and Kolmogorov's way of pushing flow
/// along the shortest paths between two trees that grow towards each other, kept from one path
/// to the next.
struct Cut {
    private struct Edge { var to: Int32, next: Int32, left: Float }

    private let n: Int
    private var first: [Int32], edges: [Edge] = []
    /// Positive: flow may still come from the source; negative: may still go to the sink.
    private var ends: [Float]
    private var base: Double = 0

    private enum Tree { static let none: UInt8 = 0, source: UInt8 = 1, sink: UInt8 = 2 }
    private static let terminal: Int32 = -2, orphan: Int32 = -3, nobody: Int32 = -1

    init(points: Int, neighbours: Int) {
        n = points
        first = [Int32](repeating: -1, count: n)
        ends = [Float](repeating: 0, count: n)
        edges.reserveCapacity(neighbours * 2)
    }

    /// What point `i` costs when it stays (`false` in the answer) and when it changes (`true`).
    mutating func point(_ i: Int, stays: Float, changes: Float) {
        // A cut from the source is paid by those that change.
        ends[i] += changes - stays
    }

    /// What it costs that `a` changes and `b` stays, and the other way round.
    mutating func pair(_ a: Int, _ b: Int, changesAlone: Float, otherAlone: Float) {
        // An edge is cut from the side that stays (the source's) to the one that changes.
        edges.append(Edge(to: Int32(b), next: first[a], left: otherAlone))
        first[a] = Int32(edges.count - 1)
        edges.append(Edge(to: Int32(a), next: first[b], left: changesAlone))
        first[b] = Int32(edges.count - 1)
    }

    /// Which points change.
    mutating func solved() -> [Bool] {
        let n = n
        var tree = [UInt8](repeating: 0, count: n), parent = [Int32](repeating: Self.nobody, count: n)
        var stamp = [Int32](repeating: 0, count: n), distance = [Int32](repeating: 0, count: n)
        var active = [Int32](), head = 0, queued = [Bool](repeating: false, count: n)
        var orphans = [Int32](), time: Int32 = 0
        active.reserveCapacity(n * 2)
        return edges.withUnsafeMutableBufferPointer { edges in
            first.withUnsafeBufferPointer { first in
                ends.withUnsafeMutableBufferPointer { ends in
                    tree.withUnsafeMutableBufferPointer { tree in
                        parent.withUnsafeMutableBufferPointer { parent in
                            func wake(_ i: Int) { if !queued[i] { queued[i] = true; active.append(Int32(i)) } }
                            for i in 0..<n where ends[i] != 0 {
                                tree[i] = ends[i] > 0 ? Tree.source : Tree.sink
                                parent[i] = Self.terminal
                                distance[i] = 1
                                wake(i)
                            }
                            while true {
                                // Grow until the trees touch.
                                var met: Int32 = -1
                                grow: while head < active.count {
                                    let i = Int(active[head])
                                    guard tree[i] != Tree.none else { queued[i] = false; head += 1; continue }
                                    var e = first[i]
                                    while e >= 0 {
                                        let edge = edges[Int(e)], j = Int(edge.to)
                                        let room = tree[i] == Tree.source ? edge.left : edges[Int(e ^ 1)].left
                                        if room > 0 {
                                            if tree[j] == Tree.none {
                                                tree[j] = tree[i]
                                                parent[j] = e ^ 1
                                                stamp[j] = stamp[i]
                                                distance[j] = distance[i] + 1
                                                wake(j)
                                            } else if tree[j] != tree[i] {
                                                met = tree[i] == Tree.source ? e : e ^ 1
                                                break grow
                                            } else if stamp[j] <= stamp[i], distance[j] > distance[i] {
                                                parent[j] = e ^ 1
                                                stamp[j] = stamp[i]
                                                distance[j] = distance[i] + 1
                                            }
                                        }
                                        e = edge.next
                                    }
                                    queued[i] = false
                                    head += 1
                                }
                                if met < 0 { break }
                                if head > 1 << 20 { active.removeFirst(head); head = 0 }
                                time += 1

                                // The most that fits along the path, pushed through it.
                                var most = edges[Int(met)].left
                                var i = Int(edges[Int(met ^ 1)].to)
                                while parent[i] != Self.terminal { let e = parent[i]; most = min(most, edges[Int(e ^ 1)].left); i = Int(edges[Int(e)].to) }
                                most = min(most, ends[i])
                                i = Int(edges[Int(met)].to)
                                while parent[i] != Self.terminal { let e = parent[i]; most = min(most, edges[Int(e)].left); i = Int(edges[Int(e)].to) }
                                most = min(most, -ends[i])
                                edges[Int(met)].left -= most
                                edges[Int(met ^ 1)].left += most
                                i = Int(edges[Int(met ^ 1)].to)
                                while parent[i] != Self.terminal {
                                    let e = parent[i], up = Int(edges[Int(e)].to)
                                    edges[Int(e)].left += most
                                    edges[Int(e ^ 1)].left -= most
                                    if edges[Int(e ^ 1)].left <= 0 { edges[Int(e ^ 1)].left = 0; parent[i] = Self.orphan; orphans.append(Int32(i)) }
                                    i = up
                                }
                                ends[i] -= most
                                if ends[i] <= 0 { ends[i] = 0; parent[i] = Self.orphan; orphans.append(Int32(i)) }
                                i = Int(edges[Int(met)].to)
                                while parent[i] != Self.terminal {
                                    let e = parent[i], up = Int(edges[Int(e)].to)
                                    edges[Int(e ^ 1)].left += most
                                    edges[Int(e)].left -= most
                                    if edges[Int(e)].left <= 0 { edges[Int(e)].left = 0; parent[i] = Self.orphan; orphans.append(Int32(i)) }
                                    i = up
                                }
                                ends[i] += most
                                if ends[i] >= 0 { ends[i] = 0; parent[i] = Self.orphan; orphans.append(Int32(i)) }

                                // Those cut off from their tree find another parent in it, or leave it.
                                while let o = orphans.popLast() {
                                    let i = Int(o), mine = tree[i]
                                    var best: Int32 = .max, chosen: Int32 = -1, e = first[i]
                                    while e >= 0 {
                                        let room = mine == Tree.source ? edges[Int(e ^ 1)].left : edges[Int(e)].left
                                        let j0 = Int(edges[Int(e)].to)
                                        if room > 0, tree[j0] == mine, parent[j0] != Self.nobody {
                                            // Does it still reach its end?
                                            var j = j0, d: Int32 = 0
                                            while true {
                                                if stamp[j] == time { d += distance[j]; break }
                                                let p = parent[j]
                                                d += 1
                                                if p == Self.terminal { stamp[j] = time; distance[j] = 1; break }
                                                if p == Self.orphan || p == Self.nobody { d = .max; break }
                                                j = Int(edges[Int(p)].to)
                                            }
                                            if d < .max {
                                                if d < best { best = d; chosen = e }
                                                j = j0
                                                var k = d
                                                while stamp[j] != time { stamp[j] = time; distance[j] = k; k -= 1; j = Int(edges[Int(parent[j])].to) }
                                            }
                                        }
                                        e = edges[Int(e)].next
                                    }
                                    if chosen >= 0 {
                                        parent[i] = chosen
                                        stamp[i] = time
                                        distance[i] = best + 1
                                        continue
                                    }
                                    e = first[i]
                                    while e >= 0 {
                                        let j = Int(edges[Int(e)].to)
                                        if tree[j] == mine, parent[j] != Self.nobody {
                                            let room = mine == Tree.source ? edges[Int(e ^ 1)].left : edges[Int(e)].left
                                            if room > 0 { wake(j) }
                                            if parent[j] >= 0, Int(edges[Int(parent[j])].to) == i { parent[j] = Self.orphan; orphans.append(Int32(j)) }
                                        }
                                        e = edges[Int(e)].next
                                    }
                                    tree[i] = Tree.none
                                    parent[i] = Self.nobody
                                }
                            }
                            // What the source no longer reaches changes.
                            return (0..<n).map { tree[$0] != Tree.source }
                        }
                    }
                }
            }
        }
    }
}
