import SwiftUI
import AppKit

/// Menus and small panels drawn in the paper style instead of the system's. A control marks
/// itself with `menuAnchor(id)`; `MenuHost` opens a menu under it, or at a point for a right
/// click, drawn by `MenuLayer` at the top of the window so nothing can clip it.
struct MenuEntry: Identifiable {
    enum Kind { case item, separator, note }
    let id = UUID()
    var kind: Kind = .item
    var title = ""
    var detail: String?
    var shortcut: String?
    var checked = false
    var enabled = true
    /// Drawn in the entry's own font, for the font menu.
    var font: Font?
    /// Shows on the canvas what choosing the entry would do, while it is highlighted; false when it
    /// no longer is.
    var preview: ((Bool) -> Void)?
    var action: () -> Void = {}

    static func item(_ title: LocalizedStringResource, detail: LocalizedStringResource? = nil, shortcut: String? = nil, checked: Bool = false,
                     enabled: Bool = true, font: Font? = nil, preview: ((Bool) -> Void)? = nil, action: @escaping () -> Void) -> MenuEntry {
        MenuEntry(title: String(localized: title), detail: detail.map { String(localized: $0) }, shortcut: shortcut, checked: checked,
                  enabled: enabled, font: font, preview: preview, action: action)
    }

    static var separator: MenuEntry { MenuEntry(kind: .separator) }
    static func note(_ text: LocalizedStringResource) -> MenuEntry { MenuEntry(kind: .note, title: String(localized: text), enabled: false) }
}

@Observable
final class MenuHost {
    enum Place: Equatable {
        /// Under (or over) the control marked with this id.
        case anchor(String)
        /// At a point in the window, y measured from the top.
        case point(CGPoint)
    }

    enum Content {
        case entries([MenuEntry])
        case panel(AnyView, CGSize)
    }

    struct Open {
        let id: String
        let place: Place
        var content: Content
        let width: CGFloat
        /// Scrolls the menu so this entry shows, for long lists such as fonts.
        var reveal: Int?
        /// Typing narrows the menu to the entries whose titles hold what was typed, as in the
        /// fonts menu; see `search`.
        var searchable = false
        /// Each time a menu opens it is a new one, so one opening in place of another, such as a
        /// second right click, goes and comes rather than jumping.
        let token = UUID()
    }

    var open: Open?
    /// The entry under the pointer or picked out with the arrow keys, in `shown`; see `highlight`.
    private(set) var highlighted: Int?
    /// What has been typed into a menu that filters; empty in any other.
    private(set) var query = ""
    /// The entries the open menu shows: all of them, or those that match what was typed, best first.
    private(set) var shown: [MenuEntry] = []
    /// Counts each step the keyboard takes through the menu, so the menu scrolls to where it went.
    private(set) var stepped = 0
    private var monitor: Any?
    private var clickMonitor: Any?
    /// Where the open menu and the control it hangs from are, in the window from its top left,
    /// to tell a click outside them. The layer notes them as it draws, so they are not observed.
    @ObservationIgnored private var menuFrame: CGRect = .zero
    @ObservationIgnored private var anchorFrame: CGRect?
    @ObservationIgnored private weak var window: NSWindow?
    /// Somewhere outside the menu a click leaves it open, such as the handles that shape on the
    /// canvas what the menu shows; at a point in the window from its top left.
    @ObservationIgnored var spares: ((CGPoint) -> Bool)?
    /// How far scrolling has moved things since the open menu came; see `scrolling`.
    @ObservationIgnored private var scrolled: CGFloat = 0
    /// How far a scroll moves things before a right-click menu goes. Two fingers on a trackpad
    /// send scrolls as they land and as they lift, moving nothing, and slide a point or two as
    /// they click: the very click that opens the menu would close it again.
    static let scrollSlack: CGFloat = 16

    func track(menu: CGRect, anchor: CGRect?) {
        menuFrame = menu
        anchorFrame = anchor
    }

    func toggle(_ anchor: String, width: CGFloat = 240, reveal: Int? = nil, searchable: Bool = false, entries: [MenuEntry]) {
        if open?.id == anchor { dismiss(); return }
        present(Open(id: anchor, place: .anchor(anchor), content: .entries(entries), width: width, reveal: reveal, searchable: searchable))
    }

    static let contextID = "point"

    /// A menu for a right click, as wide as `width` or as its longest entry needs.
    func show(at point: CGPoint, width: CGFloat = 220, entries: [MenuEntry]) {
        present(Open(id: Self.contextID, place: .point(point), content: .entries(entries), width: max(width, Self.breadth(of: entries))))
    }

    /// How wide a menu of these has to be for every title to show whole, beside its shortcut, as
    /// `MenuRow` lays them out; at most 380, for a layer's name can be any length.
    static func breadth(of entries: [MenuEntry]) -> CGFloat {
        func length(_ text: String, _ size: CGFloat) -> CGFloat { (text as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: size)]).width }
        let rows = entries.filter { $0.kind == .item }.map { entry in
            // The menu's edge and the row's, the check mark and the space after it, and the other end's.
            48 + length(entry.title, 13) + (entry.shortcut.map { 16 + length($0, 12) } ?? 8)
        }
        return min(380, (rows.max() ?? 0).rounded(.up) + 2)
    }

    /// A panel of any content under a control, such as the colour picker.
    func panel<Content: View>(_ anchor: String, size: CGSize, @ViewBuilder content: () -> Content) {
        if open?.id == anchor { dismiss(); return }
        present(Open(id: anchor, place: .anchor(anchor), content: .panel(AnyView(content()), size), width: size.width))
    }

    /// Makes the open panel this size, as what it shows changes.
    func resize(_ id: String, to size: CGSize) {
        guard let open, open.id == id, case .panel(let view, let old) = open.content, old != size else { return }
        self.open?.content = .panel(view, size)
    }

    /// Highlights an entry, or none, and shows on the canvas what it would do.
    func highlight(_ index: Int?) {
        guard index != highlighted else { return }
        if let h = highlighted, shown.indices.contains(h) { shown[h].preview?(false) }
        if let index, shown.indices.contains(index) { shown[index].preview?(true) }
        highlighted = index
    }

    /// Narrows the open menu to the entries that match these words, and highlights the best of
    /// them, so Return takes it and the canvas shows it. No words show every entry again.
    func search(_ words: String) {
        guard let open, open.searchable, case .entries(let entries) = open.content, words != query else { return }
        highlight(nil)
        query = words
        shown = Self.matching(entries, words)
        if !Self.blank(words) { highlight(shown.firstIndex { $0.kind == .item && $0.enabled }) }
        stepped += 1
    }

    private static func blank(_ words: String) -> Bool { words.allSatisfy(\.isWhitespace) }

    /// The entries whose titles hold the words, in the order they came: first those that begin
    /// with them, then those with a word that does ("New" for Times New Roman), then any other.
    /// Case and accents do not count, nor spaces left out ("timesnew").
    static func matching(_ entries: [MenuEntry], _ words: String) -> [MenuEntry] {
        guard !blank(words) else { return entries }
        func fold(_ s: String) -> String {
            s.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
        }
        let needle = fold(words.trimmingCharacters(in: .whitespaces))
        let tight = needle.filter { !$0.isWhitespace }
        var begin: [MenuEntry] = [], word: [MenuEntry] = [], within: [MenuEntry] = []
        for e in entries where e.kind == .item {
            let title = fold(e.title)
            if title.hasPrefix(needle) {
                begin.append(e)
            } else if (" " + String(title.map { $0.isLetter || $0.isNumber ? $0 : " " })).contains(" " + needle) {
                word.append(e)
            } else if title.contains(needle) || title.filter({ !$0.isWhitespace }).contains(tight) {
                within.append(e)
            }
        }
        return begin + word + within
    }

    private func present(_ next: Open) {
        highlight(nil)
        query = ""
        scrolled = 0
        if case .entries(let entries) = next.content { shown = entries } else { shown = [] }
        withAnimation(Theme.menu) { open = next }
        window = NSApp.keyWindow
        watchKeys()
        watchClicks()
    }

    func dismiss() {
        guard open != nil else { return }
        highlight(nil)
        withAnimation(Theme.close) { open = nil }
        for m in [monitor, clickMonitor].compactMap({ $0 }) { NSEvent.removeMonitor(m) }
        monitor = nil
        clickMonitor = nil
    }

    /// A click outside the menu closes it and still does what it would have done: picks or drags
    /// on the canvas, presses another control. A click on the menu's own control is left to it,
    /// which closes it. Scrolling moves what a right-click menu was about, so that closes it too.
    private func watchClicks() {
        if clickMonitor != nil { return }
        clickMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown, .scrollWheel]) { [weak self] event in
            guard let self, self.open != nil else { return event }
            if let window = self.window, event.window !== window {
                if event.type != .scrollWheel { self.dismiss() }
            } else if let content = event.window?.contentView {
                let p = CGPoint(x: event.locationInWindow.x, y: content.bounds.height - event.locationInWindow.y)
                if event.type == .scrollWheel { self.scrolling(Self.travel(of: event), at: p) } else { self.passing(event.type, at: p) }
            }
            return event
        }
    }

    /// A click on its way past the open menu, at a point in the window from its top left.
    func passing(_ type: NSEvent.EventType, at p: CGPoint) {
        guard open != nil, !menuFrame.contains(p) else { return }
        if !(anchorFrame?.contains(p) ?? false), !(spares?(p) ?? false) { dismiss() }
    }

    /// A scroll on its way past the open menu, moving things this far, at a point in the window
    /// from its top left. A right-click menu goes once the scrolling has really moved things,
    /// more than the fingers that opened it do; a menu under a control stays.
    func scrolling(_ travel: CGFloat, at p: CGPoint) {
        guard let open, case .point = open.place, !menuFrame.contains(p) else { return }
        scrolled += travel
        if scrolled > Self.scrollSlack { dismiss() }
    }

    /// How far a scroll moves things, in points. A mouse wheel's turn, counted in lines, is
    /// always meant, so it counts as far as any.
    static func travel(of event: NSEvent) -> CGFloat {
        let distance = hypot(event.scrollingDeltaX, event.scrollingDeltaY)
        return event.hasPreciseScrollingDeltas || distance == 0 ? distance : .infinity
    }

    func choose(_ entry: MenuEntry) {
        guard entry.kind == .item, entry.enabled else { return }
        dismiss()
        entry.action()
    }

    private func watchKeys() {
        if monitor != nil { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            return self.key(event) ? nil : event
        }
    }

    /// Arrow keys move through the menu, Return chooses, Escape closes. In a menu that filters,
    /// typing narrows it, Delete takes back a letter (with Option or Command, all of them) and
    /// Escape clears what was typed before it closes. True when the menu took the key.
    func key(_ event: NSEvent) -> Bool {
        guard let open else { return false }
        if event.keyCode == 53 {
            if open.searchable, !query.isEmpty { search("") } else { dismiss() }
            return true
        }
        guard case .entries = open.content else { return false }
        let entries = shown
        let choosable = entries.indices.filter { entries[$0].kind == .item && entries[$0].enabled }
        switch event.keyCode {
        case 125, 126:
            guard !choosable.isEmpty else { return true }
            let current = highlighted.flatMap { choosable.firstIndex(of: $0) }
            let next = event.keyCode == 125
                ? (current.map { min($0 + 1, choosable.count - 1) } ?? 0)
                : (current.map { max($0 - 1, 0) } ?? choosable.count - 1)
            highlight(choosable[next])
            stepped += 1
            return true
        case 36, 76:
            if let h = highlighted, entries.indices.contains(h) { choose(entries[h]) }
            return true
        default:
            return open.searchable && type(event)
        }
    }

    /// A key typed into a menu that filters. Delete is kept from the canvas even with nothing to
    /// take back, where it would delete the selection; shortcuts other than paste go on to the app.
    private func type(_ event: NSEvent) -> Bool {
        let held = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if event.keyCode == 51 || event.keyCode == 117 {
            search(held.contains(.option) || held.contains(.command) ? "" : String(query.dropLast()))
            return true
        }
        if held.contains(.command) {
            guard event.charactersIgnoringModifiers?.lowercased() == "v",
                  let pasted = NSPasteboard.general.string(forType: .string)?.split(whereSeparator: \.isNewline).first else { return false }
            search(query + pasted.trimmingCharacters(in: .whitespaces))
            return true
        }
        if held.contains(.control) { return false }
        // Letters and signs, not the arrows, function keys and controls the keyboard also sends.
        let typed = String(String.UnicodeScalarView((event.characters ?? "").unicodeScalars.filter {
            !$0.properties.generalCategory.isControlOrPrivate
        }))
        guard !typed.isEmpty else { return false }
        if query.isEmpty, Self.blank(typed) { return true }
        search(query + typed)
        return true
    }
}

struct MenuAnchorKey: PreferenceKey {
    static var defaultValue: [String: Anchor<CGRect>] { [:] }
    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

extension View {
    func menuAnchor(_ id: String) -> some View {
        anchorPreference(key: MenuAnchorKey.self, value: .bounds) { [id: $0] }
    }
}

/// Draws the open menu under its control, or above it when there is no room below. A menu too
/// long for either side takes the roomier one and scrolls.
struct MenuLayer: View {
    @Environment(MenuHost.self) private var host
    let anchors: [String: Anchor<CGRect>]

    var body: some View {
        GeometryReader { geo in
            // Nothing here takes clicks but the menu: they reach the canvas and controls below,
            // and the host closes the menu as they pass. The clear sheet is only to place it on.
            ZStack(alignment: .topLeading) {
                Color.clear
                    .allowsHitTesting(false)
                if let open = host.open, let rect = rect(for: open, in: geo) {
                    let gap: CGFloat = rect.height > 0 ? 6 : 2
                    let full = contentHeight(open)
                    // A list one types into, such as the fonts, needs only a handful showing.
                    let wanted = open.searchable ? min(full, MenuSearch.tallest) : full
                    let roomBelow = geo.size.height - 12 - rect.maxY - gap
                    let roomAbove = rect.minY - gap - 12
                    let below = wanted <= roomBelow || roomBelow >= roomAbove
                    let height = min(wanted, below ? roomBelow : roomAbove)
                    let x = min(max(rect.minX, 12), geo.size.width - open.width - 12)
                    let y = below ? rect.maxY + gap : rect.minY - gap - height
                    let window = geo.frame(in: .global).origin
                    let _ = host.track(menu: CGRect(x: window.x + x, y: window.y + y, width: open.width, height: height),
                                       anchor: rect.isEmpty ? nil : rect.offsetBy(dx: window.x, dy: window.y))
                    let pop = MenuPop(origin: UnitPoint(x: min(max((rect.midX - x) / open.width, 0), 1), y: below ? 0 : 1))
                    Group {
                        switch open.content {
                        case .entries: MenuPanel(open: open, scrolls: height < full)
                        case .panel(let view, _): view.card(radius: 14, lifted: true)
                        }
                    }
                    .frame(width: open.width, height: height)
                    // Placed by its guides rather than offset, so it grows from where it really is.
                    .alignmentGuide(.leading) { _ in -x }
                    .alignmentGuide(.top) { _ in -y }
                    .id(open.token)
                    .transition(AsymmetricTransition(insertion: pop.animation(Theme.menu), removal: pop.animation(Theme.close)))
                }
            }
        }
    }

    private func rect(for open: MenuHost.Open, in geo: GeometryProxy) -> CGRect? {
        switch open.place {
        case .anchor(let id): anchors[id].map { geo[$0] }
        case .point(let p):
            // The point is in the window, from its top left; this layer starts below the title bar.
            CGRect(origin: CGPoint(x: p.x - geo.frame(in: .global).minX, y: p.y - geo.frame(in: .global).minY), size: .zero)
        }
    }

    private func contentHeight(_ open: MenuHost.Open) -> CGFloat {
        switch open.content {
        // As tall as every entry, whatever is typed, so the menu keeps its place and size.
        case .entries(let entries): MenuPanel.height(of: entries) + (open.searchable ? MenuSearch.height : 0)
        case .panel(_, let size): size.height
        }
    }
}

/// How a menu comes and goes. It grows out of the control or the point it hangs from and settles
/// with a little give; it goes quicker than it came, sinking back a touch as it fades.
private struct MenuPop: Transition {
    let origin: UnitPoint

    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .scaleEffect(phase == .willAppear ? 0.9 : phase == .didDisappear ? 0.96 : 1, anchor: origin)
            .opacity(phase.isIdentity ? 1 : 0)
    }
}

private struct MenuPanel: View {
    @Environment(MenuHost.self) private var host
    let open: MenuHost.Open
    /// Only a menu too long for the window scrolls. A scroll view near the title bar reaches up
    /// under it, over the bar's own controls, and takes the clicks meant for them, such as the
    /// one on the zoom button that shuts its menu.
    let scrolls: Bool

    static func height(of entries: [MenuEntry]) -> CGFloat {
        entries.reduce(CGFloat(12)) { total, e in
            total + (e.kind == .separator ? 9 : e.kind == .note ? 30 : e.detail == nil ? 28 : 40)
        }
    }

    var body: some View {
        if case .entries = open.content {
            let entries = host.shown
            VStack(spacing: 0) {
                if open.searchable { MenuSearch(query: host.query, found: !entries.isEmpty) }
                if scrolls {
                    ScrollViewReader { reader in
                        ScrollView { list(entries) }
                            .scrollIndicators(.never)
                            .onAppear { if let reveal = open.reveal { reader.scrollTo(reveal, anchor: .center) } }
                            // To the entry the keys moved to; to the best match when typing, and
                            // back to the one chosen before when the words are cleared.
                            .onChange(of: host.stepped) {
                                if let h = host.highlighted { reader.scrollTo(h) }
                                else if host.query.isEmpty, let reveal = open.reveal { reader.scrollTo(reveal, anchor: .center) }
                                else { reader.scrollTo(0, anchor: .top) }
                            }
                    }
                } else {
                    list(entries)
                        .frame(maxHeight: .infinity, alignment: .top)
                }
            }
            .card(radius: 12, lifted: true)
        }
    }

    private func list(_ entries: [MenuEntry]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                switch entry.kind {
                case .separator:
                    Hairline().padding(.vertical, 4).padding(.horizontal, 8)
                case .note:
                    Text(entry.title)
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.ink3)
                        .padding(.horizontal, 12)
                        .frame(height: 30, alignment: .leading)
                case .item:
                    MenuRow(entry: entry, highlighted: host.highlighted == index)
                        .id(index)
                        .onHover { if $0 && entry.enabled { host.highlight(index) } }
                        .onTapGesture { host.choose(entry) }
                }
            }
        }
        .padding(6)
        // Off the menu, nothing is highlighted and nothing shown for it.
        .onHover { if !$0 { host.highlight(nil) } }
    }
}

/// The row at the head of a menu that filters: what has been typed, set where the entries' titles
/// begin, after a magnifier in the column of their check marks, and a caret that waits for more.
private struct MenuSearch: View {
    static let height: CGFloat = 36
    /// The tallest a menu that filters grows: about a dozen entries, the last cut through so the
    /// list plainly goes on.
    static let tallest: CGFloat = 400
    let query: String
    /// Whether anything matches; the words fade when nothing does.
    let found: Bool

    var body: some View {
        HStack(spacing: 8) {
            Magnifier(color: Theme.ink3)
                .frame(width: 12)
            HStack(spacing: 1) {
                Text(verbatim: query)
                    .font(.system(size: 13))
                    .foregroundStyle(found ? Theme.ink : Theme.ink3)
                    .lineLimit(1)
                    .truncationMode(.head)
                // Lit again with each letter, as a text field's is.
                Caret().id(query)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .frame(height: Self.height - 1)
        .overlay(alignment: .bottom) { Hairline().padding(.horizontal, 6).offset(y: 1) }
        .padding(.bottom, 1)
        .accessibilityElement()
        .accessibilityLabel(Text("Filter"))
        .accessibilityValue(Text(verbatim: query))
    }
}

/// A magnifier, drawn as the check mark and chevron are.
private struct Magnifier: View {
    var color: Color

    var body: some View {
        Canvas { ctx, s in
            let r = s.width * 0.31, c = CGPoint(x: s.width * 0.42, y: s.height * 0.42)
            var p = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
            p.move(to: CGPoint(x: c.x + r * 0.72, y: c.y + r * 0.72))
            p.addLine(to: CGPoint(x: s.width * 0.88, y: s.height * 0.88))
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
        }
        .frame(width: 11, height: 11)
        .accessibilityHidden(true)
    }
}

/// A text caret in pencil, blinking at the pace of the system's.
private struct Caret: View {
    @State private var lit = true

    var body: some View {
        RoundedRectangle(cornerRadius: 0.75)
            .fill(Theme.pencil)
            .frame(width: 1.5, height: 16)
            .opacity(lit ? 1 : 0)
            .task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(530))
                    lit.toggle()
                }
            }
            .accessibilityHidden(true)
    }
}

private extension Unicode.GeneralCategory {
    var isControlOrPrivate: Bool {
        switch self {
        case .control, .format, .privateUse, .surrogate, .unassigned: true
        default: false
        }
    }
}

private struct MenuRow: View {
    let entry: MenuEntry
    let highlighted: Bool

    var body: some View {
        HStack(alignment: entry.detail == nil ? .center : .firstTextBaseline, spacing: 8) {
            ZStack {
                if entry.checked { CheckMark(size: 10, color: Theme.ink) }
            }
            .frame(width: 12)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.title)
                    .font(entry.font ?? .system(size: 13))
                    .foregroundStyle(entry.enabled ? Theme.ink : Theme.ink4)
                    .lineLimit(1)
                if let detail = entry.detail {
                    Text(detail)
                        .prose(11)
                        .foregroundStyle(entry.enabled ? Theme.ink3 : Theme.ink4)
                }
            }
            Spacer(minLength: 0)
            if let shortcut = entry.shortcut {
                Text(shortcut)
                    .font(.system(size: 12))
                    .foregroundStyle(entry.enabled ? Theme.ink3 : Theme.ink4)
            }
        }
        .padding(.horizontal, 8)
        .frame(height: entry.detail == nil ? 28 : 40)
        .background {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(highlighted ? Theme.ink.opacity(0.07) : .clear)
        }
        .contentShape(Rectangle())
    }
}
