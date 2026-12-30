import Foundation
import UserNotifications
import WidgetKit

struct Record: Codable, Identifiable, Equatable {
    var id = UUID()
    var date: Date
    var pattern: String
    var seconds: Int
}

/// Custom patterns, session history and settings. Everything lives on the device.
@MainActor
final class Library: ObservableObject {
    private let file: URL
    private let defaults: UserDefaults

    @Published private(set) var custom: [Pattern] = []
    @Published private(set) var records: [Record] = []
    @Published var selectedID: UUID { didSet { defaults.set(selectedID.uuidString, forKey: "selected") } }
    @Published var minutes: Int { didSet { defaults.set(minutes, forKey: "minutes") } }
    @Published var haptics: Bool { didSet { defaults.set(haptics, forKey: "haptics") } }
    @Published var sound: Bool { didSet { defaults.set(sound, forKey: "sound") } }   // 1.3, off until switched on
    @Published var words: Bool { didSet { defaults.set(words, forKey: "words") } }   // a kind line with each breath, off until switched on
    @Published var health: Bool { didSet { defaults.set(health, forKey: "health") } }   // 1.5, Apple Health mindful minutes
    @Published var meditation: String { didSet { defaults.set(meditation, forKey: "meditation") } }   // Meditation.all's id
    @Published var meditationMinutes: Int { didSet { defaults.set(meditationMinutes, forKey: "meditationMinutes") } }   // 2, 5 or 10
    @Published var healthDenied = false
    @Published var reminderOn: Bool { didSet { defaults.set(reminderOn, forKey: "reminderOn"); syncReminder() } }
    @Published var reminderTime: Date { didSet { defaults.set(reminderTime, forKey: "reminderTime"); syncReminder() } }
    @Published var reminderDenied = false
    @Published var themeID: String { didSet { defaults.set(themeID, forKey: "theme"); shareWithWidget() } }
    @Published var customTheme: Palette { didSet { defaults.set(try? JSONEncoder().encode(customTheme), forKey: "customTheme"); shareWithWidget() } }

    nonisolated static var defaultFile: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("windgate.json")
    }

    init(file: URL = Library.defaultFile, defaults: UserDefaults = .standard) {
        self.file = file
        self.defaults = defaults
        selectedID = UUID(uuidString: defaults.string(forKey: "selected") ?? "") ?? Pattern.presets[0].id
        minutes = defaults.object(forKey: "minutes") as? Int ?? 3
        haptics = defaults.object(forKey: "haptics") as? Bool ?? true
        sound = defaults.bool(forKey: "sound")
        words = defaults.bool(forKey: "words")
        health = defaults.bool(forKey: "health")
        meditation = defaults.string(forKey: "meditation") ?? Meditation.all[0].id
        meditationMinutes = defaults.object(forKey: "meditationMinutes") as? Int ?? 5
        themeID = defaults.string(forKey: "theme") ?? Palette.night.id
        customTheme = (defaults.data(forKey: "customTheme").flatMap { try? JSONDecoder().decode(Palette.self, from: $0) }) ?? .custom()
        reminderOn = defaults.bool(forKey: "reminderOn")
        reminderTime = defaults.object(forKey: "reminderTime") as? Date
            ?? Calendar.current.date(from: DateComponents(hour: 20, minute: 0))!
        if let data = try? Data(contentsOf: file) {
            if let saved = try? JSONDecoder().decode(Saved.self, from: data) {
                custom = saved.custom
                records = saved.records
            } else {
                // Keep a copy of a file we cannot read, so the next save cannot destroy it.
                try? FileManager.default.copyItem(at: file, to: file.appendingPathExtension("unreadable-\(Int(Date().timeIntervalSince1970))"))
            }
        }
    }

    private struct Saved: Codable { var custom: [Pattern]; var records: [Record] }

    private func save() {
        try? JSONEncoder().encode(Saved(custom: custom, records: records)).write(to: file, options: .atomic)
        shareWithWidget()
    }

    /// The widget (Home Screen on iPhone, desktop on Mac) reads its streak, week and colours from the App Group.
    func shareWithWidget() {
        guard file == Library.defaultFile else { return }   // tests write elsewhere and leave the widget alone
        let days = Set(records.map { Calendar.current.startOfDay(for: $0.date) }).sorted(by: >).prefix(60)
        let snap = Snapshot(days: Array(days), palette: palette)
        guard snap != Snapshot.load() else { return }
        snap.save()
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: theme

    var palette: Palette { themeID == "custom" ? customTheme : Palette.presets.first { $0.id == themeID } ?? .night }

    // MARK: patterns

    var all: [Pattern] { Pattern.presets + custom }
    var selected: Pattern { all.first { $0.id == selectedID } ?? Pattern.presets[0] }

    func upsert(_ pattern: Pattern) {
        var p = pattern
        p.isCustom = true
        p.name = p.name.trimmingCharacters(in: .whitespaces)
        if let i = custom.firstIndex(where: { $0.id == p.id }) { custom[i] = p } else { custom.append(p) }
        save()
    }

    func delete(_ pattern: Pattern) {
        custom.removeAll { $0.id == pattern.id }
        if selectedID == pattern.id { selectedID = Pattern.presets[0].id }
        save()
    }

    // MARK: history

    /// Anything under this many seconds does not count as a session.
    nonisolated static let shortest = 15

    func record(pattern: String, seconds: Int, date: Date = .now) {
        guard seconds >= Library.shortest else { return }
        records.insert(Record(date: date, pattern: pattern, seconds: seconds), at: 0)
        save()
    }

    func remove(_ record: Record) {
        records.removeAll { $0.id == record.id }
        save()
    }

    /// Days in a row with at least one session. Today not yet done does not break a streak.
    func streak(now: Date = .now, calendar: Calendar = .current) -> Int {
        Days.streak(records.map(\.date), now: now, calendar: calendar)
    }

    func longestStreak(calendar: Calendar = .current) -> Int {
        let days = Set(records.map { calendar.startOfDay(for: $0.date) })
        var best = 0, n = 0
        var last: Date?
        for day in days.sorted() {
            n = last.flatMap { calendar.date(byAdding: .day, value: 1, to: $0) } == day ? n + 1 : 1
            best = max(best, n)
            last = day
        }
        return best
    }

    /// The seven days of this week and whether each has a session.
    func week(now: Date = .now, calendar: Calendar = .current) -> [(day: Date, done: Bool)] {
        Days.week(records.map(\.date), now: now, calendar: calendar)
    }

    func minutesThisWeek(now: Date = .now, calendar: Calendar = .current) -> Int {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: now) else { return 0 }
        return records.filter { week.contains($0.date) }.reduce(0) { $0 + $1.seconds } / 60
    }

    // MARK: reminder

    private func syncReminder() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["daily"])
        guard reminderOn else { return }
        let time = reminderTime
        Task {
            let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
            guard granted else {
                reminderDenied = true
                reminderOn = false
                return
            }
            reminderDenied = false
            guard reminderOn, time == reminderTime else { return }   // switched off or changed while we asked
            let content = UNMutableNotificationContent()
            content.title = String(localized: "Time to breathe")
            content.body = String(localized: "A few minutes is enough.")
            let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)
            try? await center.add(UNNotificationRequest(identifier: "daily", content: content, trigger: trigger))
        }
    }
}
