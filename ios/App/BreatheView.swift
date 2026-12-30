import SwiftUI

struct BreatheView: View {
    @EnvironmentObject var library: Library
    @EnvironmentObject var runner: Runner
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.verticalSizeClass) private var height
    @AppStorage("meditate") private var meditating = false   // kept, so a meditation ends back on Meditate

    var body: some View {
        let layout = height == .compact ? AnyLayout(HStackLayout(spacing: 24)) : AnyLayout(VStackLayout(spacing: 32))
        ZStack {
            GlowBackground()
            #if os(macOS)
            // Side by side, as a Mac window is wide: the circle, then what to do with it.
            HStack(spacing: 48) {
                circle
                VStack(spacing: 32) {
                    header
                    controls
                }
                .frame(width: 280)
            }
            .padding(32)
            #else
            layout {
                header.frame(maxWidth: .infinity)
                circle
                controls.frame(maxWidth: 480)
            }
            .padding(24)
            #endif
        }
        .sensoryFeedback(trigger: library.minutes) { _, _ in library.haptics ? .selection : nil }
    }

    private var circle: some View {
        BreathCircle(pattern: library.selected) {
            Image(systemName: "wind").font(.largeTitle)
                .symbolEffect(.pulse, isActive: !reduceMotion)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityHidden(true)
    }

    private var header: some View {
        VStack(spacing: 8) {
            Menu {
                if meditating {
                    Picker("Meditation", selection: $library.meditation) {
                        ForEach(Meditation.all) { Text(L($0.name)).tag($0.id) }
                    }
                } else {
                    Picker("Pattern", selection: $library.selectedID) {
                        ForEach(library.all) { Text($0.title).tag($0.id) }
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Text(heading).font(.largeTitle.weight(.semibold)).foregroundStyle(Color.primary)
                    Image(systemName: "chevron.up.chevron.down").font(.headline).foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)
            .accessibilityHint(meditating ? Text("Choose a meditation") : Text("Choose a breathing pattern"))
            VStack(spacing: 2) {
                if meditating {
                    Text("A few words along the way")
                } else {
                    Text(library.selected.purpose)
                    Text(library.selected.summary).monospacedDigit()
                }
            }
            .foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .animation(.smooth, value: library.selectedID)
    }

    private var heading: String {
        meditating ? L(Meditation.named(library.meditation).name) : library.selected.title
    }

    private var controls: some View {
        VStack(spacing: 16) {
            Picker("What to do", selection: $meditating) {
                Text("Breathe").tag(false)
                Text("Meditate").tag(true)
            }
            .pickerStyle(.segmented).labelsHidden()
            if meditating {
                Picker("Length", selection: $library.meditationMinutes) {
                    ForEach([2, 5, 10], id: \.self) { Text("\($0) min").tag($0) }
                }
                .pickerStyle(.segmented).labelsHidden()
            } else {
                Picker("Length", selection: $library.minutes) {
                    ForEach([1, 3, 5, 10], id: \.self) { Text("\($0) min").tag($0) }
                }
                .pickerStyle(.segmented).labelsHidden()
            }
            MainButton(title: "Begin") { begin() }
        }
    }

    private func begin() {
        if meditating {
            // A guided sitting runs on Open, the plain timer with no breaths, and shows its lines instead.
            let open = Pattern.presets.first { $0.isOpen } ?? Pattern.presets[0]
            runner.begin(open, minutes: library.meditationMinutes, meditation: Meditation.named(library.meditation))
        } else {
            runner.begin(library.selected, minutes: library.minutes)
        }
    }
}
