import SwiftUI

/// A running session, then its ending. Nothing else is on screen.
struct SessionView: View {
    @EnvironmentObject var library: Library
    @EnvironmentObject var runner: Runner
    @Environment(\.verticalSizeClass) private var height

    var body: some View {
        ZStack {
            GlowBackground()
            if let seconds = runner.finished {
                EndingView(seconds: seconds).transition(.opacity)
            } else if let pattern = runner.pattern {
                session(pattern).transition(.opacity)
            }
        }
        .animation(.smooth(duration: 0.6), value: runner.finished)
    }

    private func session(_ pattern: Pattern) -> some View {
        let layout = height == .compact ? AnyLayout(HStackLayout(spacing: 24)) : AnyLayout(VStackLayout(spacing: 32))
        return layout {
            VStack(spacing: 8) {
                Text(runner.paused ? L("Paused") : runner.tick?.phase.label ?? "")
                    .font(.largeTitle.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.5)
                    .contentTransition(.opacity)
                    .animation(.smooth(duration: 0.3), value: runner.tick?.phase)
                Text(timeLeft).font(.headline).monospacedDigit().foregroundStyle(.secondary)
                if let line = words(pattern) {
                    Text(L(line))
                        .font(.title3).multilineTextAlignment(.center).lineLimit(2, reservesSpace: true)
                        .contentTransition(.opacity)
                        .animation(.smooth(duration: 0.3), value: line)
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            circle(pattern).frame(maxHeight: .infinity)
            HStack(spacing: 32) {
                button("End", "xmark") { runner.stop() }
                    .keyboardShortcut(.cancelAction)
                button(runner.paused ? "Resume" : "Pause", runner.paused ? "play.fill" : "pause.fill") {
                    if runner.paused { runner.resume() } else { runner.pause() }
                }
                .keyboardShortcut(.space, modifiers: [])
            }
            .frame(maxWidth: .infinity)
        }
        .padding(24)
    }

    /// The line under the timer: the meditation's line, or a breath's word when Words with each breath is on.
    private func words(_ pattern: Pattern) -> String? {
        if let meditation = runner.meditation { return meditation.line(left: runner.left, total: runner.total) }
        guard library.words, !pattern.isOpen else { return nil }   // Open has no breaths to put words to
        return EndingView.lines[runner.breaths % EndingView.lines.count]
    }

    private func circle(_ pattern: Pattern) -> some View {
        let count = Int((runner.tick?.remaining ?? 0).rounded(.up))
        return BreathCircle(pattern: pattern, tick: runner.tick) {
            if !pattern.isOpen {   // Open has no phase to count down; the time left is above
                Text(count, format: .number).font(.largeTitle.weight(.semibold)).monospacedDigit()
                    .contentTransition(.numericText(countsDown: true))
                    .animation(.snappy, value: count)
            }
        }
        .opacity(runner.paused ? 0.5 : 1)
        .animation(.smooth, value: runner.paused)
        .accessibilityElement()
        .accessibilityLabel(runner.tick?.phase.label ?? "")
        .accessibilityValue(pattern.isOpen ? timeLeft : String(localized: "\(count) seconds"))
        .accessibilityAddTraits(.updatesFrequently)
    }

    private func button(_ title: LocalizedStringKey, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol).labelStyle(.iconOnly)
                .font(.title3.weight(.semibold)).frame(width: 48, height: 48)
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(.glass).buttonBorderShape(.circle)
    }

    private var timeLeft: String {
        let s = Int(runner.left.rounded(.up))
        return String(localized: "\(Duration.seconds(s).formatted(.time(pattern: .minuteSecond))) left")
    }
}

/// After a session: one kind line, what you did, and the week so far.
struct EndingView: View {
    @EnvironmentObject var library: Library
    @EnvironmentObject var runner: Runner
    @Environment(\.palette) private var palette
    var seconds: Int

    /// Also shown one per breath during a session, when Words with each breath is on.
    static let lines = ["This breath is enough.", "I can slow down.", "One thing at a time.",
                        "I am here, and that is enough.", "I can begin again.", "I carry this calm with me."]

    private var name: String {
        if let meditation = runner.meditation { return L(meditation.name) }
        return runner.pattern?.title ?? ""
    }

    var body: some View {
        VStack(spacing: 24) {
            GeometryReader { g in
                ScrollView {
                    VStack(spacing: 48) {
                        VStack(spacing: 12) {
                            Text(L(Self.lines[library.records.count % Self.lines.count]))
                                .font(.largeTitle.weight(.semibold)).multilineTextAlignment(.center)
                                .accessibilityAddTraits(.isHeader)
                            Text("\(name) · \(Duration.seconds(seconds).formatted(.units(allowed: [.minutes, .seconds], width: .wide)))" as String)
                                .font(.headline).foregroundStyle(.secondary)
                        }
                        StreakCard()
                    }
                    .frame(maxWidth: .infinity, minHeight: g.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            MainButton(title: "Done") { runner.dismiss() }
        }
        .padding(24)
        .frame(maxWidth: 560)
    }
}

/// The one big button on a screen.
struct MainButton: View {
    @Environment(\.palette) private var palette
    #if os(macOS)
    @Environment(\.appearsActive) private var appearsActive
    #endif
    var title: LocalizedStringKey
    var action: () -> Void

    var body: some View {
        #if os(macOS)
        // A Mac push button: its own width, and Return presses it.
        Button(action: action) {
            // A background window draws the button grey, so the ink follows it.
            Text(title).frame(minWidth: 140).foregroundStyle(appearsActive ? palette.accent.ink.color : Color.primary)
        }
        .buttonStyle(.borderedProminent).tint(palette.accent.color).controlSize(.extraLarge)
        .keyboardShortcut(.defaultAction)
        #else
        Button(action: action) {
            Text(title).font(.headline).frame(maxWidth: .infinity, minHeight: 36)
                .foregroundStyle(palette.accent.ink.color)
        }
        .buttonStyle(.borderedProminent).buttonBorderShape(.capsule)
        .tint(palette.accent.color).controlSize(.large)
        #endif
    }
}
