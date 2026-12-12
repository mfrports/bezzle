import SwiftUI

/// Shapes combined selected, or some of those in them, as a card: how they are combined, which can
/// be changed at any time, as every shape is still there. Pulled off, they are on their own again.
/// See `Combination`.
struct CombinedCard: View {
    let store: DocumentStore
    let made: Node

    var body: some View {
        let how = made.combine ?? .union
        AspectCard(aspect: .combined, title: "Combined", summary: String(localized: how.title),
                   remove: made.locked ? nil : { store.release(made.id) }, removal: "Ungroup") {
            CombineGlyph(how: how, side: 8, step: 4)
                .frame(width: 15, height: 15)
        } picks: {
            GlyphChoice(selection: how, options: ShapeCombine.allCases.map { ($0, $0.title) }) { how, on in
                CombineGlyph(how: how)
                    .foregroundStyle(on ? Theme.ink : Theme.ink2)
                    .frame(width: 24, height: 24)
            } choose: { how in
                store.recombine(how)
            }
            .opacity(made.locked ? 0.35 : 1)
            .allowsHitTesting(!made.locked)
        }
    }
}

/// Two squares combined: what is left of them filled, and their outlines.
struct CombineGlyph: View {
    let how: ShapeCombine
    var side: CGFloat = 9
    var step: CGFloat = 5

    var body: some View {
        Canvas { ctx, size in
            // On whole points, so the 1-point outlines fall on whole pixels.
            let x = ((size.width - side - step) / 2).rounded(), y = ((size.height - side - step) / 2).rounded()
            let back = CGPath(roundedRect: CGRect(x: x, y: y, width: side, height: side), cornerWidth: 1.5, cornerHeight: 1.5, transform: nil)
            let front = CGPath(roundedRect: CGRect(x: x + step, y: y + step, width: side, height: side), cornerWidth: 1.5, cornerHeight: 1.5, transform: nil)
            let left = switch how {
            case .union: back.union(front)
            case .subtract: back.subtracting(front)
            case .intersect: back.intersection(front)
            case .exclude: back.symmetricDifference(front)
            }
            var pale = ctx
            pale.opacity = 0.3
            pale.fill(Path(left), with: .foreground)
            for outline in how == .union ? [left] : [back, front] {
                ctx.stroke(Path(outline), with: .foreground, lineWidth: 1)
            }
        }
        .accessibilityHidden(true)
    }
}
