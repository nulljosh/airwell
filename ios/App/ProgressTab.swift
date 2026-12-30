import SwiftUI

struct ProgressTab: View {
    @EnvironmentObject var library: Library
    @Environment(\.palette) private var palette
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        NavigationStack {
            PageList {
                Section {
                    StreakCard().padding(.vertical, 8)
                    .listRowBackground(Color.clear).listRowSeparator(.hidden)
                    stats
                    .listRowBackground(Color.clear)
                }
                Section("History") {
                    if library.records.isEmpty {
                        Text("No sessions yet. Your first one is a minute away.").foregroundStyle(.secondary)
                    }
                    ForEach(library.records.prefix(60)) { r in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(L(r.pattern))
                                Text(r.date.formatted(date: .abbreviated, time: .shortened)).font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(duration(r.seconds)).foregroundStyle(.secondary).monospacedDigit()
                        }
                        .accessibilityElement(children: .combine)
                        .swipeActions { Button("Delete", role: .destructive) { library.remove(r) } }
                        .contextMenu { Button("Delete", role: .destructive) { library.remove(r) } }   // for a mouse
                    }
                }
                .listRowBackground(palette.card)
            }
            .scrollContentBackground(.hidden)
            .background(palette.background.color)
            .navigationTitle("Progress")
        }
    }

    @ViewBuilder private var tiles: some View {
        stat(library.longestStreak(), "longest streak")
        stat(library.minutesThisWeek(), "min this week")
        stat(library.records.count, "sessions")
    }

    /// Big text: stack the tiles so labels never break mid-word.
    @ViewBuilder private var stats: some View {
        if typeSize.isAccessibilitySize { VStack(spacing: 16) { tiles } } else { HStack { tiles } }
    }

    private func stat(_ value: Int, _ label: LocalizedStringKey) -> some View {
        VStack(spacing: 4) {
            Text(value, format: .number).font(.title.weight(.semibold)).monospacedDigit()
                .contentTransition(.numericText())
            Text(label).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .animation(.smooth, value: value)
        .accessibilityElement(children: .combine)
    }

    private func duration(_ s: Int) -> String {
        Duration.seconds(s).formatted(.units(allowed: [.minutes, .seconds], width: .abbreviated))
    }
}

/// Days in a row, with this week's days ticked off.
struct StreakCard: View {
    @EnvironmentObject var library: Library
    @Environment(\.palette) private var palette
    @ScaledMetric(relativeTo: .largeTitle) private var bigNumber = 72.0

    var body: some View {
        let week = library.week()
        let done = week.filter(\.done).count
        VStack(spacing: 24) {
            VStack(spacing: 0) {
                Text(library.streak(), format: .number).font(.system(size: bigNumber, weight: .semibold)).monospacedDigit()
                    .contentTransition(.numericText())
                Text("day streak").font(.headline).foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            HStack(spacing: 0) {
                ForEach(week, id: \.day) { d in
                    VStack(spacing: 8) {
                        Text(d.day, format: .dateTime.weekday(.narrow)).font(.footnote).foregroundStyle(.secondary)
                        ZStack {
                            Circle().fill(palette.breath.color.opacity(d.done ? 1 : 0.12))
                            if d.done { Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(palette.onBreath.color) }
                            if Calendar.current.isDateInToday(d.day) { Circle().strokeBorder(palette.breath.color, lineWidth: 2).padding(-4) }
                        }
                        .frame(width: 30, height: 30)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityElement()
            .accessibilityLabel(String(localized: "\(done) of 7 days this week"))
        }
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
    }
}
