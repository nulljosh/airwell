import Foundation

/// Guided meditations (roadmap, 2026-11-29): the same rule as the web app. Each line gets an equal
/// share of the sitting, so the longer the sitting, the longer the quiet after each line.
enum Meditation {
    /// One guided sitting: its name, and the lines said in order.
    struct Guided: Identifiable, Hashable {
        var id: String
        var name: String
        var lines: [String]

        /// The line to show with `left` of `total` seconds to go.
        func line(left: Double, total: Double) -> String {
            lines[Meditation.lineIndex(left: left, total: total, count: lines.count)]
        }
    }

    /// The same four as `MEDITATIONS` in the web app.
    static let all: [Guided] = [
        Guided(id: "body", name: "Body scan", lines: [
            "Sit or lie down, and let yourself be held up.", "Notice your feet. Warm or cool, heavy or light.", "Let your legs rest.",
            "Feel your back against whatever is behind it.", "Let your belly move on its own.", "Let your hands be still.", "Drop your shoulders a little.",
            "Loosen your jaw.", "Let your eyes be soft.", "Feel your whole body, breathing.",
        ]),
        Guided(id: "count", name: "Counting breaths", lines: [
            "Let your breath find its own pace.", "Count one on the next breath out.", "Then two, then three, all the way to ten.", "At ten, start again at one.",
            "If you lose count, you have noticed. Start again at one.", "No need to hurry to ten.", "Let the counting grow quiet.", "Now let the numbers go, and just breathe.",
        ]),
        Guided(id: "kind", name: "Kindness", lines: [
            "Think of someone who is easy to love.", "Wish them well. May you be safe.", "May you be at ease.", "Now turn the same words to yourself.", "May I be safe.", "May I be at ease.",
            "Think of someone you pass by and hardly know.", "May you be at ease, too.", "Let the wish go out as far as it likes.", "Rest in the quiet after it.",
        ]),
        Guided(id: "let", name: "Letting go", lines: [
            "Let the day be as it was.", "Notice what is still holding on.", "You do not have to solve it now.", "Breathe in, and see it clearly.", "Breathe out, and loosen your grip.",
            "Thoughts will come. Let them pass like cars on a street.", "Come back to the breath, as often as you need.", "There is nothing to carry for this minute.",
        ]),
    ]

    /// The sitting with this id, or the first one if the id is unknown.
    static func named(_ id: String) -> Guided { all.first { $0.id == id } ?? all[0] }

    /// Which line to show with `left` of `total` seconds to go.
    static func lineIndex(left: Double, total: Double, count: Int) -> Int {
        guard count > 0, total > 0 else { return 0 }
        let passed = (total - left) / total
        return min(count - 1, max(0, Int(floor(passed * Double(count)))))
    }
}
