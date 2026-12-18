import Foundation

/// Streak and week math over the days that had a session. Shared by the app and the widget.
enum Days {
    /// Days in a row with at least one session. Today not yet done does not break a streak.
    static func streak(_ dates: [Date], now: Date = .now, calendar: Calendar = .current) -> Int {
        let days = Set(dates.map { calendar.startOfDay(for: $0) })
        var day = calendar.startOfDay(for: now)
        if !days.contains(day) { day = calendar.date(byAdding: .day, value: -1, to: day)! }
        var n = 0
        while days.contains(day) {
            n += 1
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
        return n
    }

    /// The seven days of this week and whether each has a session.
    static func week(_ dates: [Date], now: Date = .now, calendar: Calendar = .current) -> [(day: Date, done: Bool)] {
        guard let first = calendar.dateInterval(of: .weekOfYear, for: now)?.start else { return [] }
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: first) }
            .map { day in (day, dates.contains { calendar.isDate($0, inSameDayAs: day) }) }
    }
}

/// What the widget shows, written by the app into the shared App Group.
struct Snapshot: Codable, Equatable {
    static let group = "group.com.nulljosh.breathe"
    var days: [Date]      // one per day with a session, newest first, at most 60
    var palette: Palette

    static func load() -> Snapshot? {
        UserDefaults(suiteName: group)?.data(forKey: "snapshot").flatMap { try? JSONDecoder().decode(Snapshot.self, from: $0) }
    }

    func save() {
        UserDefaults(suiteName: Snapshot.group)?.set(try? JSONEncoder().encode(self), forKey: "snapshot")
    }
}
