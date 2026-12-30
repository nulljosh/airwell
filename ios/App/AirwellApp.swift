import StoreKit
import SwiftUI

@main
struct AirwellApp: App {
    @StateObject private var library = Library()
    @StateObject private var runner = Runner()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(library)
                .environmentObject(runner)
                .environment(\.palette, library.palette)
                .preferredColorScheme(library.palette.isDark ? .dark : .light)
                #if os(macOS)
                .frame(minWidth: 760, minHeight: 560)
                #endif
        }
        #if os(macOS)
        .defaultSize(width: 900, height: 640)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {}   // one session, one window
            PageCommands()
        }
        #endif
    }
}

struct RootView: View {
    @EnvironmentObject var library: Library
    @EnvironmentObject var runner: Runner
    @Environment(\.palette) private var palette
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.requestReview) private var requestReview
    @ObservedObject private var pro = ProStore.shared
    @State private var tab = UserDefaults.standard.integer(forKey: "tab") // launch argument, for screenshots
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false

    #if os(macOS)
    static let isMac = true
    #else
    static let isMac = false
    #endif

    var body: some View {
        ZStack {
            if runner.active {
                SessionView().transition(.opacity)
            } else if hasSeenWelcome || !Self.isMac {
                #if os(macOS)
                MacTabs(tab: $tab)
                    .focusedSceneValue(\.page, $tab)
                    .transition(.opacity)
                #else
                TabView(selection: $tab) {
                    Tab("Breathe", systemImage: "wind", value: 0) { BreatheView() }
                    Tab("Patterns", systemImage: "waveform.path", value: 1) { PatternsView() }
                    Tab("Progress", systemImage: "flame", value: 2) { ProgressTab() }
                    Tab("Settings", systemImage: "gearshape", value: 3) { SettingsView() }
                }
                .tint(palette.breath.color)
                .transition(.opacity)
                #endif
            }
            #if DEBUG && os(iOS)
            if UserDefaults.standard.bool(forKey: "widgets") { WidgetGallery().zIndex(2) }   // screenshots: `-widgets YES`
            #endif
            if !hasSeenWelcome {
                WelcomeView { withAnimation(.smooth) { hasSeenWelcome = true } }
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .proPlans($pro.showingPlans)
        .animation(.smooth, value: library.themeID)
        .animation(.smooth(duration: 0.5), value: runner.active)
        .onChange(of: runner.finished) { ended, now in
            if ended != nil && now == nil { askForRating() }   // the ending screen was just closed
        }
        .sensoryFeedback(trigger: runner.running) { _, running in library.haptics && running ? .impact(weight: .medium) : nil }
        #if os(iOS)
        .onChange(of: scenePhase) { _, phase in if phase == .background { runner.pause() } }
        #endif
        .onAppear {
            library.shareWithWidget()   // so the widget has the streak even before the next session
            runner.onPhase = { [library] phase in
                AccessibilityNotification.Announcement(phase.label).post()
                if library.haptics { Haptics.pulse(phase) }
                if library.sound { Chime.play(phase) }
            }
            runner.onEnd = { [library] name, seconds, done in
                library.record(pattern: name, seconds: seconds)
                if library.health && seconds >= Library.shortest { Health.save(seconds: seconds) }   // the same sessions the app counts
                if done && library.haptics { Haptics.done() }
                if done && library.sound { Chime.play(.rest) }   // a bell when the time is up
            }
            #if DEBUG
            // Screenshots: `-demo 12` opens twelve seconds into a one minute session.
            let demo = UserDefaults.standard.double(forKey: "demo")
            let guided = UserDefaults.standard.bool(forKey: "meditate") ? Meditation.named(library.meditation) : nil
            if demo > 0 { runner.begin(guided == nil ? library.selected : Pattern.presets.last!, minutes: 1, now: .now - demo, meditation: guided) }
            #endif
        }
    }

    /// Let the main screen settle, then show Apple's rating sheet.
    private func askForRating() {
        let defaults = UserDefaults.standard
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        guard defaults.double(forKey: "demo") == 0,   // never while screenshots are being taken
              RatingPrompt.shouldAsk(sessions: library.records.count, askedVersion: defaults.string(forKey: RatingPrompt.askedKey), version: version)
        else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1))
            guard !runner.active, !pro.showingPlans else { return }
            defaults.set(version, forKey: RatingPrompt.askedKey)
            requestReview()
        }
    }
}

#if os(macOS)
extension FocusedValues {
    @Entry var page: Binding<Int>?
}

/// The same pages from the menu bar: ⌘1 to ⌘3 in View, and Settings… with ⌘, in the app menu.
private struct PageCommands: Commands {
    @FocusedBinding(\.page) private var page

    var body: some Commands {
        CommandGroup(replacing: .appSettings) {
            Button("Settings…") { page = 3 }.keyboardShortcut(",").disabled(page == nil)
        }
        CommandGroup(before: .toolbar) {
            Button("Breathe") { page = 0 }.keyboardShortcut("1").disabled(page == nil)
            Button("Patterns") { page = 1 }.keyboardShortcut("2").disabled(page == nil)
            Button("Progress") { page = 2 }.keyboardShortcut("3").disabled(page == nil)
            Divider()
        }
    }
}

/// The Mac's four pages with their switcher along the bottom.
private struct MacTabs: View {
    @Environment(\.palette) private var palette
    @Binding var tab: Int

    private let items: [(title: LocalizedStringKey, symbol: String)] =
        [("Breathe", "wind"), ("Patterns", "waveform.path"), ("Progress", "flame"), ("Settings", "gearshape")]

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case 1: PatternsView()
                case 2: ProgressTab()
                case 3: SettingsView()
                default: BreatheView().navigationTitle("Airwell")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            HStack(spacing: 4) {
                ForEach(items.indices, id: \.self) { i in
                    Button { tab = i } label: {
                        Label(items[i].title, systemImage: items[i].symbol)
                            .frame(width: 112, height: 28)
                        .foregroundStyle(tab == i ? palette.breath.color : .secondary)
                        .background(Color.primary.opacity(tab == i ? 0.08 : 0), in: RoundedRectangle(cornerRadius: 7))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(tab == i ? .isSelected : [])
                }
            }
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(.bar)
        }
        .background(palette.background.color)
    }
}
#endif

/// First launch only: the Stocks-style welcome. One screen, one button.
struct WelcomeView: View {
    @Environment(\.palette) private var palette
    var onContinue: () -> Void

    var body: some View {
        ZStack {
            palette.background.color.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 48) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Welcome to").foregroundStyle(palette.accent.color)
                            Text("Airwell")
                        }
                        .font(.largeTitle.bold())
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isHeader)
                        VStack(alignment: .leading, spacing: 32) {
                            row("wind", "Guided patterns", "Box, 4-7-8, Relax and Coherent, or make your own.")
                            row("hand.tap", "Feel each breath", "A soft tap marks every change, so your eyes can rest.")
                            row("flame", "Keep a streak", "Sessions are logged so you can watch the days add up.")
                        }
                    }
                    .padding(.top, 96)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.basedOnSize)
                Label("Everything stays on this device. No account, no tracking.", systemImage: "lock.fill")
                    .font(.footnote).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                MainButton(title: "Continue", action: onContinue)
                    .padding(.bottom, 8)
                    .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: 520)
            .padding(.horizontal, 32)
        }
    }

    private func row(_ symbol: String, _ title: LocalizedStringKey, _ body: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: symbol).font(.title).foregroundStyle(palette.accent.color).frame(width: 44)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(body).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG && os(iOS)
/// The widget at Home Screen size, in a dark theme and a light one, for the CI screenshots.
private struct WidgetGallery: View {
    let days = [0, 1, 2, 4, 5].map { Calendar.current.date(byAdding: .day, value: -$0, to: .now)! }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                ForEach([Palette.night, Palette.paper]) { p in
                    HStack(spacing: 22) {
                        tile(.small, p, width: 170)
                        tile(.small, Palette.presets.first { $0.id == (p.isDark ? "forest" : "ember") }!, width: 170)
                    }
                    tile(.medium, p, width: 362)
                }
            }
            .padding(.vertical, 60)
            .frame(maxWidth: .infinity)
        }
        .background(Color(white: 0.55))
    }

    func tile(_ size: WidgetFace.Size, _ p: Palette, width: CGFloat) -> some View {
        WidgetFace(size: size, days: days, palette: p)
            .padding(16)
            .frame(width: width, height: 170)
            .background(p.background.color, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
#endif
