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
        }
        #if os(macOS)
        .defaultSize(width: 480, height: 760)
        #endif
    }
}

struct RootView: View {
    @EnvironmentObject var library: Library
    @EnvironmentObject var runner: Runner
    @Environment(\.palette) private var palette
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = UserDefaults.standard.integer(forKey: "tab") // launch argument, for screenshots
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false

    var body: some View {
        ZStack {
            if runner.active {
                SessionView().transition(.opacity)
            } else {
                TabView(selection: $tab) {
                    Tab("Breathe", systemImage: "wind", value: 0) { BreatheView() }
                    Tab("Patterns", systemImage: "waveform.path", value: 1) { PatternsView() }
                    Tab("Progress", systemImage: "flame", value: 2) { ProgressTab() }
                    Tab("Settings", systemImage: "gearshape", value: 3) { SettingsView() }
                }
                .tint(palette.breath.color)
                .transition(.opacity)
            }
            if !hasSeenWelcome {
                WelcomeView { withAnimation(.smooth) { hasSeenWelcome = true } }
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .animation(.smooth, value: library.themeID)
        .animation(.smooth(duration: 0.5), value: runner.active)
        .sensoryFeedback(trigger: runner.running) { _, running in library.haptics && running ? .impact(weight: .medium) : nil }
        #if os(iOS)
        .onChange(of: scenePhase) { _, phase in if phase == .background { runner.pause() } }
        #endif
        .onAppear {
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
            if demo > 0 { runner.begin(library.selected, minutes: 1, now: .now - demo) }
            #endif
        }
    }
}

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
                    .frame(maxWidth: 520, alignment: .leading)
                }
                .scrollBounceBehavior(.basedOnSize)
                Label("Everything stays on this device. No account, no tracking.", systemImage: "lock.fill")
                    .font(.footnote).foregroundStyle(.secondary)
                    .padding(.vertical, 16)
                Button(action: onContinue) {
                    Text("Continue").font(.headline).frame(maxWidth: .infinity, minHeight: 50)
                        .foregroundStyle(palette.accent.ink.color)
                }
                .buttonStyle(.borderedProminent).buttonBorderShape(.capsule)
                .tint(palette.accent.color)
                .padding(.bottom, 8)
                .frame(maxWidth: 520)
            }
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
