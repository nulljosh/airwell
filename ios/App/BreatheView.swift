import SwiftUI

struct BreatheView: View {
    @EnvironmentObject var library: Library
    @EnvironmentObject var runner: Runner
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.verticalSizeClass) private var height

    var body: some View {
        let layout = height == .compact ? AnyLayout(HStackLayout(spacing: 24)) : AnyLayout(VStackLayout(spacing: 32))
        ZStack {
            GlowBackground()
            layout {
                header.frame(maxWidth: .infinity)
                BreathCircle(pattern: library.selected) {
                    Image(systemName: "wind").font(.largeTitle)
                        .symbolEffect(.pulse, isActive: !reduceMotion)
                }
                .frame(maxHeight: .infinity)
                .accessibilityHidden(true)
                controls.frame(maxWidth: 480)
            }
            .padding(24)
        }
        .sensoryFeedback(trigger: library.minutes) { _, _ in library.haptics ? .selection : nil }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Menu {
                Picker("Pattern", selection: $library.selectedID) {
                    ForEach(library.all) { Text($0.title).tag($0.id) }
                }
            } label: {
                HStack(spacing: 8) {
                    Text(library.selected.title).font(.largeTitle.weight(.semibold)).foregroundStyle(Color.primary)
                    Image(systemName: "chevron.up.chevron.down").font(.headline).foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text("Choose a breathing pattern"))
            VStack(spacing: 2) {
                Text(library.selected.purpose)
                Text(library.selected.summary).monospacedDigit()
            }
            .foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .animation(.smooth, value: library.selectedID)
    }

    private var controls: some View {
        VStack(spacing: 16) {
            Picker("Length", selection: $library.minutes) {
                ForEach([1, 3, 5, 10], id: \.self) { Text("\($0) min").tag($0) }
            }
            .pickerStyle(.segmented).labelsHidden()
            MainButton(title: "Begin") { runner.begin(library.selected, minutes: library.minutes) }
        }
    }
}
