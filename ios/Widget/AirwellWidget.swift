import SwiftUI
import WidgetKit

/// Streak and this week on the Home Screen, in the app's theme. Reads the App Group, never the network.
struct Entry: TimelineEntry {
    let date: Date
    let snapshot: Snapshot
}

struct Provider: TimelineProvider {
    static let sample = Snapshot(days: (0..<4).map { Calendar.current.date(byAdding: .day, value: -$0, to: .now)! }, palette: .night)

    func placeholder(in context: Context) -> Entry { Entry(date: .now, snapshot: Provider.sample) }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(Entry(date: .now, snapshot: context.isPreview ? Provider.sample : Snapshot.load() ?? Provider.sample))
    }

    /// The streak and the week only change at midnight unless the app reloads us, so one entry per day.
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let snap = Snapshot.load() ?? Snapshot(days: [], palette: .night)
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        let entries = [Entry(date: .now, snapshot: snap)]
            + (1...2).map { Entry(date: cal.date(byAdding: .day, value: $0, to: today)!, snapshot: snap) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct AirwellWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: Entry

    var body: some View {
        WidgetFace(size: family == .systemMedium ? .medium : .small, days: entry.snapshot.days, palette: entry.snapshot.palette, now: entry.date)
            .containerBackground(entry.snapshot.palette.background.color, for: .widget)
    }
}

@main
struct AirwellWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "streak", provider: Provider()) { AirwellWidgetView(entry: $0) }
            .configurationDisplayName("Streak")
            .description("Your streak and this week.")
            .supportedFamilies([.systemSmall, .systemMedium])
    }
}
