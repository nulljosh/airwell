import Testing
import Foundation
import SwiftUI
@testable import Airwell

@Test func boxCyclesThroughFourPhases() {
    let box = Pattern.presets[0]
    #expect(box.cycle == 16)
    #expect(box.tick(at: 0).phase == .inhale)
    #expect(box.tick(at: 4).phase == .holdIn)
    #expect(box.tick(at: 8).phase == .exhale)
    #expect(box.tick(at: 12).phase == .holdOut)
    #expect(box.tick(at: 16).phase == .inhale, "wraps")
}

@Test func zeroPhasesAreSkipped() {
    let relax = Pattern.presets[2]
    #expect(relax.tick(at: 4).phase == .exhale)
    #expect(relax.summary == "4 · 6")
}

@Test func circleGrowsAndShrinks() {
    let p = Pattern.presets[1]
    #expect(p.tick(at: 0).scale == Pattern.low)
    #expect(p.tick(at: 4).scale == 1)
    #expect(p.tick(at: 18.999).scale < 0.5)
    #expect(p.tick(at: 2).scale > Pattern.low)
}

@Test func openTimerHasNoPattern() {
    let open = Pattern.presets.first { $0.isOpen }!
    #expect(open.segments.isEmpty)
    #expect(open.summary == L("Timer only"))
    for t in stride(from: 0.0, through: 125, by: 7.5) {
        let k = open.tick(at: t)
        #expect(k.phase == .rest)
        #expect(k.scale >= 0.68 - 1e-9 && k.scale <= 0.76 + 1e-9)   // 0.72 ± 0.04 lands a hair outside in floating point
        #expect(k.turn >= 0 && k.turn < 1)
    }
}

@Test func validation() {
    #expect(!Pattern(name: " ", inhale: 4, holdIn: 0, exhale: 4, holdOut: 0).isValid)
    #expect(!Pattern(name: "x", inhale: 0, holdIn: 0, exhale: 4, holdOut: 0).isValid)
    #expect(Pattern(name: "x", inhale: 4, holdIn: 0, exhale: 4, holdOut: 0).isValid)
}

@MainActor
private func library(_ dir: URL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")) -> Library {
    Library(file: dir, defaults: UserDefaults(suiteName: UUID().uuidString)!)
}

@MainActor @Test func customPatternsPersistAndDelete() {
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
    let lib = library(file)
    let p = Pattern(name: " Mine ", inhale: 3, holdIn: 1, exhale: 5, holdOut: 0)
    lib.upsert(p)
    lib.selectedID = p.id
    #expect(Library(file: file, defaults: UserDefaults(suiteName: UUID().uuidString)!).custom.first?.name == "Mine")
    lib.delete(p)
    #expect(lib.custom.isEmpty)
    #expect(lib.selected.id == Pattern.presets[0].id, "falls back to a preset")
}

@MainActor @Test func streakCountsConsecutiveDays() {
    let lib = library()
    let cal = Calendar.current
    let now = Date()
    func day(_ n: Int) -> Date { cal.date(byAdding: .day, value: -n, to: now)! }
    #expect(lib.streak(now: now) == 0)
    lib.record(pattern: "Box", seconds: 60, date: day(1))
    #expect(lib.streak(now: now) == 1, "yesterday keeps it alive")
    lib.record(pattern: "Box", seconds: 60, date: day(0))
    lib.record(pattern: "Box", seconds: 60, date: day(2))
    lib.record(pattern: "Box", seconds: 60, date: day(4))
    #expect(lib.streak(now: now) == 3, "gap at day 3 ends it")
}

@MainActor @Test func tooShortSessionsAreNotRecorded() {
    let lib = library()
    lib.record(pattern: "Box", seconds: 5)
    #expect(lib.records.isEmpty)
}

@MainActor @Test func runnerFiresPhasesAndEnds() {
    let r = Runner()
    var phases: [Phase] = []
    var ended: (String, Int, Bool)?
    r.onPhase = { phases.append($0) }
    r.onEnd = { ended = ($0, $1, $2) }
    let t0 = Date()
    r.begin(Pattern.presets[2], minutes: 1, now: t0)
    r.step(now: t0.addingTimeInterval(5))
    #expect(phases == [.inhale, .exhale])
    r.step(now: t0.addingTimeInterval(61))
    #expect(ended?.0 == "Relax" && ended?.1 == 60 && ended?.2 == true)
    #expect(!r.running)
}

@MainActor @Test func wordsStartOffAndFollowEachBreath() {
    let defaults = UserDefaults(suiteName: UUID().uuidString)!
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
    let lib = Library(file: file, defaults: defaults)
    #expect(!lib.words)
    lib.words = true
    #expect(Library(file: file, defaults: defaults).words)

    let r = Runner()
    let t0 = Date()
    r.begin(Pattern.presets[2], minutes: 1, now: t0)
    #expect(r.breaths == 0)
    r.step(now: t0.addingTimeInterval(9))
    #expect(r.breaths == 0, "the same words in and out")
    r.step(now: t0.addingTimeInterval(11))
    #expect(r.breaths == 1)
    r.stop(now: t0.addingTimeInterval(11))
    r.begin(Pattern.presets.first { $0.isOpen }!, minutes: 1, now: t0)
    r.step(now: t0.addingTimeInterval(30))
    #expect(r.breaths == 0, "Open has no breaths")
}

@MainActor @Test func endingEarlyReportsSecondsBreathed() {
    let r = Runner()
    var ended: (String, Int, Bool)?
    r.onEnd = { ended = ($0, $1, $2) }
    let t0 = Date()
    r.begin(Pattern.presets[0], minutes: 3, now: t0)
    r.stop(now: t0.addingTimeInterval(42))
    #expect(ended?.1 == 42 && ended?.2 == false)
}

@Test func everyPresetIsReadable() {
    for p in Palette.presets {
        #expect(p.onBreath.contrast(with: p.breath) >= 4.5, "text on the circle, \(p.name)")
        #expect(p.accent.ink.contrast(with: p.accent) >= 4.5, "button label, \(p.name)")
    }
    #expect(RGB(1, 1, 0.6).ink == RGB(0, 0, 0), "light colours get black text")
    #expect(RGB(0.1, 0.1, 0.3).ink == RGB(1, 1, 1), "dark colours get white text")
    #expect(Palette.night.isDark && !Palette.paper.isDark)
}

@MainActor @Test func themePersists() {
    let defaults = UserDefaults(suiteName: UUID().uuidString)!
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
    let a = Library(file: file, defaults: defaults)
    #expect(a.palette.id == "night")
    a.customTheme.accent = RGB(0.2, 0.4, 0.6)
    a.themeID = "custom"
    let b = Library(file: file, defaults: defaults)
    #expect(b.palette.id == "custom" && b.palette.accent == RGB(0.2, 0.4, 0.6))
}

@Test func wideGamutColoursAreClamped() {
    let p3 = RGB(Color(.displayP3, red: 1, green: 0, blue: 0))
    #expect((0...1).contains(p3.r) && (0...1).contains(p3.g) && (0...1).contains(p3.b))
}

@MainActor @Test func pausedTimeDoesNotCount() {
    let r = Runner()
    var ended: Int?
    r.onEnd = { _, seconds, _ in ended = seconds }
    let t0 = Date()
    r.begin(Pattern.presets[0], minutes: 1, now: t0)
    r.pause(now: t0.addingTimeInterval(20))
    r.step(now: t0.addingTimeInterval(500))
    #expect(r.running && r.paused, "a paused session never runs out")
    r.resume(now: t0.addingTimeInterval(500))
    r.stop(now: t0.addingTimeInterval(510))
    #expect(ended == 30 && r.finished == 30 && r.active)
    r.dismiss()
    #expect(!r.active)
}

@Test func segmentsFillTheRing() {
    let s = Pattern.presets[1].segments
    #expect(s.map(\.phase) == [.inhale, .holdIn, .exhale])
    #expect(s.first?.from == 0 && abs((s.last?.to ?? 0) - 1) < 1e-9)
}

@MainActor @Test func weekAndLongestStreak() {
    let lib = library()
    let cal = Calendar.current
    #expect(lib.longestStreak() == 0)
    for n in [0, 5, 6, 7] { lib.record(pattern: "Box", seconds: 60, date: cal.date(byAdding: .day, value: -n, to: .now)!) }
    #expect(lib.longestStreak() == 3)
    #expect(lib.week().count == 7)
    #expect(lib.week().first { cal.isDateInToday($0.day) }?.done == true)
}

@MainActor @Test func soundAndHealthStartOffAndPersist() {
    let defaults = UserDefaults(suiteName: UUID().uuidString)!
    let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
    let lib = Library(file: file, defaults: defaults)
    #expect(!lib.sound && !lib.health)
    lib.health = true
    #expect(Library(file: file, defaults: defaults).health)
}

@Test func meditationGivesEveryLineItsTurnInOrder() {
    for count in [4, 8, 10] {
        var seen: [Int] = []
        for left in stride(from: 120, through: 1, by: -1) {
            let i = Meditation.lineIndex(left: Double(left), total: 120, count: count)
            if seen.last != i { seen.append(i) }
        }
        #expect(seen == Array(0..<count), "\(count) lines")
    }
}

@Test func fourGuidedMeditationsAndTheirFirstLine() {
    #expect(Meditation.all.map(\.id) == ["body", "count", "kind", "let"])
    #expect(Meditation.named("kind").line(left: 120, total: 120) == "Think of someone who is easy to love.")
    #expect(Meditation.named("unknown").id == "body")
}

@MainActor @Test func peopleFromBeforePlansKeepEverything() {
    for old in ["1.0", "1.2", "1.6", "202612070149", "202612181250", "202612221320"] { #expect(ProPlan.app.hadItBefore(old)) }
    for new in ["1.7", "1.10", "202612281700"] { #expect(!ProPlan.app.hadItBefore(new)) }
}

// MARK: trying to break it

@MainActor @Test func aSessionSurvivesAnyOrderOfTaps() {
    var seed: UInt64 = 7
    func next(_ n: Int) -> Int { seed = seed &* 6364136223846793005 &+ 1; return Int((seed >> 33) % UInt64(n)) }
    let runner = Runner()
    var ended: [Int] = []
    runner.onEnd = { _, seconds, _ in ended.append(seconds) }
    var now = Date(timeIntervalSince1970: 1_000_000)
    for _ in 0..<5000 {
        now += Double([-3600, -1, 0, 1, 7, 45, 700, 90_000][next(8)])   // the clock jumps, both ways
        switch next(6) {
        case 0: runner.begin(Pattern.presets[next(Pattern.presets.count)], minutes: [1, 3, 5, 10][next(4)], now: now)
        case 1: runner.pause(now: now)
        case 2: runner.resume(now: now)
        case 3: runner.stop(now: now)
        case 4: runner.dismiss()
        default: runner.step(now: now)
        }
        #expect(runner.left >= 0 && runner.left <= max(runner.total, 0))
        #expect(runner.breaths >= 0)
        if let tick = runner.tick { #expect(tick.scale.isFinite && tick.turn.isFinite && tick.remaining >= 0) }
    }
    runner.stop(now: now)
    #expect(ended.allSatisfy { $0 >= 0 && $0 <= 600 })
}

@Test func oddPatternsNeverGiveNonsense() {
    let odd = [Pattern(name: "a", inhale: 1, holdIn: 0, exhale: 1, holdOut: 0, isCustom: true),
               Pattern(name: "b", inhale: 60, holdIn: 60, exhale: 60, holdOut: 60, isCustom: true),
               Pattern(name: "c", inhale: 0, holdIn: 0, exhale: 0, holdOut: 0, isCustom: true)]   // only a damaged file could hold this one
    for p in odd + Pattern.presets {
        for t in [0, 0.001, 0.999, 1, 2, 3599.5, 1e9] {
            let tick = p.tick(at: t)
            #expect((Pattern.low...1).contains(tick.scale), "\(p.name) at \(t)")
            #expect(tick.remaining >= 0)
        }
    }
}

@MainActor @Test func damagedOrHugeSavedDataDoesNotStopTheApp() throws {
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    for (i, junk) in ["", "{", "[]", "{\"custom\":null}", String(repeating: "x", count: 100_000)].enumerated() {
        let file = dir.appendingPathComponent("\(i).json")
        try Data(junk.utf8).write(to: file)
        let broken = Library(file: file, defaults: UserDefaults(suiteName: UUID().uuidString)!)
        #expect(broken.records.isEmpty && broken.custom.isEmpty)
        broken.record(pattern: "Box", seconds: 60)
        #expect(Library(file: file, defaults: UserDefaults(suiteName: UUID().uuidString)!).records.count == 1)
    }
    let big = library(dir)
    for i in 0..<1000 { big.record(pattern: "100% %@ %lld", seconds: 60, date: .now - Double(i) * 86_400) }
    #expect(big.streak() == 1000 && big.longestStreak() == 1000)
    #expect(L("100% %@ %lld") == "100% %@ %lld")   // a name you typed shows as typed in the history
}
