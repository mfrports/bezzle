import Foundation
import BezzleCore
import UWP
import WinUI

// Shapes combined, as the Mac's CombinedCard: how they are combined, which can be changed at any
// time, as every shape is still there. Pulled off, they are on their own again.

extension Inspector {
    func combinedCard(_ ids: [UUID], board: Int) -> UIElement? {
        guard let made = WindowsCore.combination(ids) else { return nil }
        let release: @MainActor () -> Void = { [self] in
            let freed = WindowsCore.ungroup([made.id])
            session.select(freed, on: board)
            session.edited(board: board)
        }
        return card("Combined", WindowsCore.combineName(made.way), mark: Glyphs.combine(made.way, room: 16, side: 8, step: 4, brush: Theme.ink(2)),
                    remove: made.locked ? nil : release, removal: "Ungroup", body: {
            let ways = Controls.glyphChoice(made.way, WindowsCore.combines, glyph: { way, on in
                let glyph = Glyphs.combine(way, room: 24, brush: Theme.ink(on ? 1 : 2))
                glyph.horizontalAlignment = .center
                try? ToolTipService.setToolTip(glyph, Words.t(WindowsCore.combineName(way)))
                return glyph
            }, choose: { way in
                WindowsCore.recombine([made.id], way)
                self.session.edited(board: board)
            })
            ways.opacity = made.locked ? 0.35 : 1
            ways.isHitTestVisible = !made.locked
            return [ways]
        })
    }
}

extension Glyphs {
    /// Two squares combined, as the Mac's CombineGlyph: what is left of them filled, and their outlines.
    static func combine(_ way: String, room: Double, side: Double = 9, step: Double = 5, brush: Brush) -> FrameworkElement {
        let drawn = WindowsCore.combineGlyph(way, room: CGFloat(room), side: CGFloat(side), step: CGFloat(step))
        let canvas = Canvas()
        canvas.width = room
        canvas.height = room
        func shape(_ data: String) -> WinUI.Path? {
            let xaml = "<Path xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' Data='\(data)' StrokeThickness='1'/>"
            return (try? XamlReader.load(xaml)) as? WinUI.Path
        }
        if let shade = shape(drawn.shade) {
            shade.fill = brush
            shade.opacity = 0.3
            canvas.children.append(shade)
        }
        for data in drawn.outlines {
            guard let line = shape(data) else { continue }
            line.stroke = brush
            canvas.children.append(line)
        }
        return canvas
    }
}
