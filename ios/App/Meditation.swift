import Foundation

/// Guided meditations (roadmap, 2026-11-29): the same rule as the web app. Each line gets an equal
/// share of the sitting, so the longer the sitting, the longer the quiet after each line.
enum Meditation {
    /// Which line to show with `left` of `total` seconds to go.
    static func lineIndex(left: Double, total: Double, count: Int) -> Int {
        guard count > 0, total > 0 else { return 0 }
        let passed = (total - left) / total
        return min(count - 1, max(0, Int(floor(passed * Double(count)))))
    }
}
