import AMSIcons
import ReadingCore
import SwiftUI

/// The pieces of the picture guide (How it works, since 0.9): each part is one real screen picture, by day and by
/// night (the asset catalogue holds both, so it follows the device's look), with numbered circles and short lines.
struct GuideMark: Hashable {
    let n: Int
    /// Where the circle stands, in points of the whole iPhone screen the picture was cut from (402 wide).
    let x: CGFloat
    let y: CGFloat

    init(_ n: Int, _ x: CGFloat, _ y: CGFloat) {
        self.n = n
        self.x = x
        self.y = y
    }
}

enum GuideLine: Hashable {
    /// A line that goes with circle `n` on the picture.
    case n(Int, String)
    case plain(String)
}

struct GuideSection: Identifiable {
    let title: String
    let colour: String
    /// The picture in the asset catalogue (`guide-<name>`), or nil for a part with words only.
    var picture: String?
    /// The part of the screen that was cut out, top and bottom in points (see Tools/guide-pictures.py).
    var area: ClosedRange<CGFloat> = 0...874
    var marks: [GuideMark] = []
    let lines: [GuideLine]
    var id: String { title }
}

/// One numbered circle: black by day, white by night, with a thin ring so it reads on any picture.
struct GuideNumber: View {
    let n: Int
    var size: CGFloat = 20
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        Text("\(n)")
            .font(.system(size: size * 0.6, weight: .bold, design: .rounded))
            .foregroundStyle(dark ? Color.black : Color.white)
            .frame(width: size, height: size)
            .background(Circle().fill(dark ? Color.white : Color.black))
            .overlay(Circle().strokeBorder(dark ? Color.black : Color.white, lineWidth: 1.5))
            .accessibilityHidden(true)
    }
}

/// The picture of a part with its circles on top.
struct GuidePicture: View {
    let section: GuideSection
    var circle: CGFloat = 20

    var body: some View {
        if let name = section.picture {
            Image("guide-\(name)")
                .resizable()
                .scaledToFit()
                .overlay {
                    GeometryReader { box in
                        ForEach(section.marks, id: \.self) { mark in
                            GuideNumber(n: mark.n, size: circle)
                                .position(x: box.size.width * mark.x / 402,
                                          y: box.size.height * (mark.y - section.area.lowerBound) / (section.area.upperBound - section.area.lowerBound))
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.15), lineWidth: 0.5))
                .accessibilityLabel("Picture: \(section.title)")
        }
    }
}

/// The short lines under a picture. A numbered line carries the same circle as the picture.
struct GuideLines: View {
    let lines: [GuideLine]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(lines, id: \.self) { line in
                switch line {
                case .n(let n, let text):
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        GuideNumber(n: n, size: 17)
                            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 4 }
                        Text(text).fixedSize(horizontal: false, vertical: true)
                    }
                case .plain(let text):
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Circle().fill(Color.secondary).frame(width: 5, height: 5)
                            .frame(width: 17)
                            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 4 }
                        Text(text).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .font(.subheadline)
    }
}

/// One part of the guide: title, picture (a tap shows it bigger), lines. On a wide screen the lines stand beside it.
struct GuidePartView: View {
    let section: GuideSection
    let zoom: (GuideSection) -> Void
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var wide: Bool {
        #if os(macOS)
        return true
        #else
        return sizeClass == .regular
        #endif
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(section.title)
                .font(.headline)
                .foregroundStyle(Theme.text(section.colour))
            if section.picture != nil {
                if wide {
                    HStack(alignment: .top, spacing: 16) {
                        picture.frame(width: 260)
                        GuideLines(lines: section.lines)
                    }
                } else {
                    picture.frame(maxWidth: 300)
                    GuideLines(lines: section.lines)
                }
            } else {
                GuideLines(lines: section.lines)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("guide-part-\(section.picture ?? section.title)")
    }

    private var picture: some View {
        Button { zoom(section) } label: {
            VStack(spacing: 4) {
                GuidePicture(section: section)
                Text(seeBigger)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.text(section.colour))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Theme.text(section.colour).opacity(0.12), in: Capsule())
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("guide-zoom-\(section.picture ?? "")")
    }

    private var seeBigger: String {
        #if os(macOS)
        return "Click to see it bigger"
        #else
        return "Tap to see it bigger"
        #endif
    }
}

/// A part shown bigger: its picture as large as the screen allows, its circles and its lines. Done (Escape on the Mac).
struct GuideViewer: View {
    let section: GuideSection
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    GuidePicture(section: section, circle: 26)
                        .frame(maxWidth: 520)
                        .frame(maxWidth: .infinity)
                    GuideLines(lines: section.lines)
                }
                .padding(16)
            }
            .navigationTitle(section.title)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .buttonStyle(FilledButton(colour: section.colour))
                        .keyboardShortcut(.cancelAction)
                        .accessibilityIdentifier("guide-viewer-done")
                }
            }
        }
        .accessibilityIdentifier("guide-viewer")
        #if os(macOS)
        .frame(minWidth: 560, idealWidth: 640, minHeight: 600, idealHeight: 820)
        #endif
    }
}

/// "Signs in this app": every mark and colour that means something, drawn as in the app, with a few words.
struct SignsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Signs in this app")
                .font(.headline)
                .foregroundStyle(Theme.text("purple"))
            ForEach(BookStore.keyOrder, id: \.self) { store in
                sign(StoreDot(store: store), store == .own ? "Your own file (EPUB or PDF), under a cover" : "The book is in \(store.name), under a cover")
            }
            sign(AppMarkView(.lockOpen, size: 15, colour: Theme.text("lime")), "Lock-free: no store lock, it can be sent")
            sign(IconMark(.hand("headphones"), size: 15, colour: Theme.text("amber")), "An audiobook")
            sign(AppMarkView(.bookmark, size: 14, colour: Theme.text("blue")), "On your wish list, not owned")
            sign(progressBar, "How far you have read (from the store)")
            sign(RoundedRectangle(cornerRadius: 3).strokeBorder(Theme.text("purple"), lineWidth: 2).frame(width: 14, height: 18),
                 "iPad and Mac: the book shown on the right")
            sign(StarsView(rating: 3, size: 8), "Your stars; tap a star to set them, the same star keeps them")
            sign(Text("Clear").font(.footnote.weight(.semibold)).foregroundStyle(Theme.text("amber")), "Removes your stars")
            sign(ControlMarkView(.ticked, size: 16, colour: Theme.text("purple")), "Main screen and shelves: the shelf is shown")
            sign(ControlMarkView(.circle, size: 16), "Main screen and shelves: the shelf is hidden")
            sign(TickBoxMark(done: true).stroke(Theme.text("orange"), style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round)).frame(width: 15, height: 15),
                 "A To do note that is done")
            sign(ControlMarkView(.check, size: 14, colour: Theme.text("green")), "Series page: you own this part")
            sign(ControlMarkView(.add, size: 13, colour: Theme.text("green")), "What changed: a book that came")
            sign(AppMarkView(.minus, size: 13, colour: Theme.text("red")), "What changed: a book that left")
            sign(ControlMarkView(.minusCircle, size: 16, colour: Theme.text("red")), "Remove this line (asks first)")
            sign(Circle().fill(Theme.text("orange")).frame(width: 8, height: 8), "A kind of note, in its own colour")
            sign(Circle().fill(Theme.text("violet")).frame(width: 8, height: 8), "A tag from a shop's collection (change it in the shop)")
            sign(Text("Aa").font(.footnote.weight(.bold)).foregroundStyle(Theme.text("purple")), "A coloured heading: each shelf and part has its own colour")
            sign(GuideNumber(n: 1, size: 16), "How it works: the circle on a picture and its line")
        }
        .font(.subheadline)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("guide-signs")
    }

    private var progressBar: some View {
        ZStack(alignment: .leading) {
            Capsule().fill(Color.black.opacity(0.45))
            Capsule().fill(Color.white).frame(width: 9)
        }
        .frame(width: 18, height: 4)
        .padding(2)
        .background(Theme.tile(for: "Signs"), in: RoundedRectangle(cornerRadius: 2))
    }

    private func sign<Mark: View>(_ mark: Mark, _ words: String) -> some View {
        HStack(alignment: .center, spacing: 8) {
            mark.frame(width: 50, alignment: .center)
            Text(words).fixedSize(horizontal: false, vertical: true)
        }
    }
}
