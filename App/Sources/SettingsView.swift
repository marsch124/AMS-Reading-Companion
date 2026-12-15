import ReadingCore
import SwiftUI
import UniformTypeIdentifiers

/// Settings: How it works, What's new, the three book lists, and the version.
/// Nothing here needs a Cancel: the two buttons act at once, so one Done button closes the page.
struct SettingsView: View {
    @EnvironmentObject private var model: ReadingModel
    @Environment(\.dismiss) private var dismiss
    @State private var pickingFile = false
    @State private var listFile: ShelfListFile?
    @State private var listType: UTType = .pdf
    @State private var savingList = false
    @State private var listNote: String?
    // For pictures: `-page shelves`, `-page kinds`, `-page putaway` start with that page open (with `-settings`).
    @State private var choosingShelves = ProcessInfo.processInfo.arguments.contains("shelves")
    @State private var editingKinds = ProcessInfo.processInfo.arguments.contains("kinds")
    @State private var showingChanges = false
    @State private var showingPutAway = ProcessInfo.processInfo.arguments.contains("putaway")
    // For pictures: `-settings -page guide` starts on How it works.
    @State private var showingGuide = ProcessInfo.processInfo.arguments.contains("guide")

    private var version: String {
        let info = Bundle.main.infoDictionary
        let number = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "AMS Reading Companion \(number) (\(build))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink("How it works") { GuidePage() }
                        .accessibilityIdentifier("howItWorks")
                    NavigationLink("What's new") { NewsPage() }
                        .accessibilityIdentifier("whatsNew")
                }

                Section {
                    Button("Main screen and shelves") { choosingShelves = true }
                        .foregroundStyle(Theme.text("purple"))
                        .accessibilityIdentifier("settings-shelves")
                    if !model.data.putAwayBooks.isEmpty {
                        Button("Put away · \(model.data.putAwayBooks.count)") { showingPutAway = true }
                            .foregroundStyle(Theme.text("purple"))
                            .accessibilityIdentifier("settings-putaway")
                    }
                    Button("Kinds of notes") { editingKinds = true }
                        .foregroundStyle(Theme.text("orange"))
                        .accessibilityIdentifier("settings-kinds")
                    Button("What changed") { showingChanges = true }
                        .foregroundStyle(Theme.text("green"))
                        .accessibilityIdentifier("settings-changes")
                } header: {
                    Text("Your shelf")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Theme.text("purple"))
                        .textCase(nil)
                }

                Section {
                    listRow(.apple, key: "apple")
                    listRow(.kindle, key: "kindle")
                    listRow(.kobo, key: "kobo")
                    if model.isMac, !model.readOnly {
                        Button(model.readingLists ? "Reading the lists…" : "Refresh") { model.readLists() }
                            .buttonStyle(FilledButton(colour: "purple"))
                            .disabled(model.readingLists)
                            .accessibilityIdentifier("refresh-lists")
                    }
                    if !model.readOnly {
                        Button("Import Kindle list…") { pickingFile = true }
                            .foregroundStyle(Theme.text("purple"))
                            .accessibilityIdentifier("import-kindle-file")
                    }
                    if let note = model.fileNote {
                        Text(note)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier("import-file-note")
                    }
                    if model.isMac {
                        // A row, not the footer: the Mac cuts a list footer off after one line.
                        Text("This Mac reads the lists each time AMS Reading opens. After buying a book, open the store's Mac app once so it knows the book.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("lists-help")
                    }
                } header: {
                    Text("Book lists")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Theme.text("purple"))
                        .textCase(nil)
                } footer: {
                    VStack(alignment: .leading, spacing: 4) {
                        if !model.isMac {
                            Text("The lists are read on your Mac and arrive here through iCloud.")
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if !model.cloudOn {
                            Text("iCloud Drive is off on this device, so the shelf stays on this device only.")
                                .foregroundStyle(Theme.text("red"))
                                .accessibilityIdentifier("cloud-off")
                        }
                        Text(version)
                            .accessibilityIdentifier("versionLine")
                    }
                }

                Section {
                    Text("Every book with its stores, status and stars — to keep or to print.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 10) {
                        Button("PDF") { startSaving(ShelfListFile.pdf(model.data), .pdf) }
                            .buttonStyle(FilledButton(colour: "purple"))
                            .accessibilityIdentifier("settings-list-pdf")
                        Button("Table") { startSaving(ShelfListFile.table(model.data), .commaSeparatedText) }
                            .buttonStyle(FilledButton(colour: "purple"))
                            .accessibilityIdentifier("settings-list-table")
                    }
                    if let note = listNote {
                        Text(note)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier("settings-list-note")
                    }
                } header: {
                    Text("Save the shelf as a list")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Theme.text("purple"))
                        .textCase(nil)
                }
            }
            .sheet(isPresented: $choosingShelves) { ShelvesChoicePage() }
            .sheet(isPresented: $editingKinds) { NoteKindsPage() }
            .sheet(isPresented: $showingChanges) { ChangesPage() }
            .sheet(isPresented: $showingPutAway) { PutAwayPage() }
            .navigationTitle("Settings")
            .navigationDestination(isPresented: $showingGuide) { GuidePage() }
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .buttonStyle(FilledButton(colour: "purple"))
                        .keyboardShortcut(.cancelAction)
                        .accessibilityIdentifier("settingsDone")
                }
            }
            .fileImporter(isPresented: $pickingFile, allowedContentTypes: [.pdf, .commaSeparatedText, .json, .plainText, .tabSeparatedText]) { result in
                if case .success(let url) = result { model.importKindleFile(url) }
            }
            .fileExporter(isPresented: $savingList, document: listFile ?? ShelfListFile(data: Data()),
                          contentType: listType, defaultFilename: ShelfListFile.defaultName()) { result in
                switch result {
                case .success: listNote = "The list is saved."
                case .failure: listNote = "The list could not be saved."
                }
            }
        }
        #if os(macOS)
        .frame(width: 560, height: 580)
        #endif
    }

    private func startSaving(_ file: ShelfListFile, _ type: UTType) {
        listNote = nil
        listFile = file
        listType = type
        savingList = true
    }

    private func listRow(_ store: BookStore, key: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            StoreDot(store: store)
            VStack(alignment: .leading, spacing: 1) {
                Text(store.name)
                Text(line(key))
                    .font(.footnote)
                    .foregroundStyle(model.storeTrouble[key] == nil ? Color.secondary : Theme.text("red"))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("import-\(key)")
    }

    private func line(_ key: String) -> String {
        if let trouble = model.storeTrouble[key] { return trouble }
        guard let note = model.data.imports[key] else {
            return key == "kindle" ? "No Kindle books yet. Import your Kindle list, or add books by hand." : "Not read yet."
        }
        let when = DateFormatter()
        when.dateFormat = "d MMM yyyy, HH:mm"
        let books = note.count == 1 ? "1 book" : "\(note.count) books"
        return key == "kindle"
            ? "\(books) on the shelf · last change \(when.string(from: note.date))"
            : "\(books) · read \(when.string(from: note.date))"
    }
}

private let settingsColour = "purple"

struct GuidePage: View {
    // For pictures: `-zoom <picture name>` starts with that part shown bigger.
    @State private var zoomed: GuideSection? = ProcessInfo.processInfo.arguments.firstIndex(of: "-zoom").flatMap { i in
        i + 1 < ProcessInfo.processInfo.arguments.count
            ? Guide.sections.first { $0.picture == ProcessInfo.processInfo.arguments[i + 1] } : nil }
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    #endif

    var body: some View {
        ScrollViewReader { reader in
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                Link("Course: learn it with a practice screen", destination: URL(string: "https://claude.ai/artifact/JD2od3Mi35gxhsLJpxggu3")!)
                    .font(.headline)
                    .foregroundStyle(Theme.text(settingsColour))
                    .accessibilityIdentifier("guide-course")
                Text("Each part shows the real screen with made-up books. The numbers on a picture match the lines under it.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                ForEach(Guide.sections) { section in
                    GuidePartView(section: section) { zoomed = $0 }
                }
                SignsView().id("signs")
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        // For pictures: `-signs` starts at "Signs in this app".
        .task {
            if ProcessInfo.processInfo.arguments.contains("-signs") {
                try? await Task.sleep(nanoseconds: 800_000_000)
                reader.scrollTo("signs", anchor: .top)
            }
        }
        }
        .navigationTitle("How it works")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: sheetItem) { GuideViewer(section: $0) }
        .fullScreenCover(item: coverItem) { GuideViewer(section: $0) }
        #else
        .sheet(item: $zoomed) { GuideViewer(section: $0) }
        #endif
        .accessibilityIdentifier("guidePage")
    }

    #if os(iOS)
    // On iPad a sheet is a small form sheet, no bigger than the page: there the bigger picture covers the screen.
    private var sheetItem: Binding<GuideSection?> {
        Binding(get: { sizeClass == .regular ? nil : zoomed }, set: { zoomed = $0 })
    }

    private var coverItem: Binding<GuideSection?> {
        Binding(get: { sizeClass == .regular ? zoomed : nil }, set: { zoomed = $0 })
    }
    #endif
}

struct NewsPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(Guide.news) { release in
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Version \(release.version)")
                            .font(.headline)
                            .foregroundStyle(Theme.text(settingsColour))
                        Text(release.date)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        ForEach(release.items, id: \.self) { item in
                            HStack(alignment: .firstTextBaseline, spacing: 7) {
                                Circle().fill(Theme.text(settingsColour)).frame(width: 5, height: 5)
                                    .alignmentGuide(.firstTextBaseline) { $0[.bottom] + 3 }
                                Text(item).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("What's new")
        .accessibilityIdentifier("newsPage")
    }
}
