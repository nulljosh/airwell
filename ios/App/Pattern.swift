import Foundation

enum Phase: String {
    case inhale, holdIn, exhale, holdOut
    case rest   // 1.4: the open timer, no pattern to follow

    var label: String {
        switch self {
        case .inhale: String(localized: "Breathe in")
        case .exhale: String(localized: "Breathe out")
        case .holdIn, .holdOut: String(localized: "Hold")
        case .rest: String(localized: "Be still")
        }
    }
}

/// Where a session is inside one breath cycle.
struct Tick: Equatable {
    var phase: Phase
    var remaining: Double   // seconds left in this phase
    var scale: Double       // circle size, 0.45 (empty) to 1 (full)
    var turn: Double        // how far through the whole breath, 0 to 1
}

struct Pattern: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var inhale: Double
    var holdIn: Double
    var exhale: Double
    var holdOut: Double
    var isCustom = false

    static let low = 0.45

    /// 1.4: "Open", the timer with no pattern. A built-in, so it is known by its id, not a stored flag
    /// (a new stored key would break decoding the custom patterns people already saved).
    static let openID = UUID(uuidString: "00000000-0000-0000-0000-000000000005")!
    var isOpen: Bool { id == Pattern.openID }

    /// Built-in names are translated, names you typed are shown as is.
    var title: String { isCustom ? name : L(name) }

    /// What it is good for, in a few words.
    var purpose: String {
        if isCustom { return L("Your own rhythm") }
        switch name {
        case "Box": return L("Steady focus")
        case "4-7-8": return L("Wind down for sleep")
        case "Relax": return L("Let go of tension")
        case "Open": return L("Sit quietly")
        default: return L("Even and balanced")
        }
    }

    /// The phases this pattern uses, zeros left out.
    private var steps: [(phase: Phase, length: Double)] {
        [(.inhale, inhale), (.holdIn, holdIn), (.exhale, exhale), (.holdOut, holdOut)].filter { $0.1 > 0 }
    }

    /// Each phase as a slice of the whole breath, 0 to 1.
    var segments: [(phase: Phase, from: Double, to: Double)] {
        var at = 0.0
        return steps.map { s in
            defer { at += s.length / cycle }
            return (s.phase, at, at + s.length / cycle)
        }
    }

    var cycle: Double { inhale + holdIn + exhale + holdOut }
    var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && inhale > 0 && exhale > 0 }

    /// "4 · 7 · 8", zeros left out.
    var summary: String {
        if isOpen { return L("Timer only") }
        let all: [Double] = [inhale, holdIn, exhale, holdOut]
        let parts: [String] = all.filter { $0 > 0 }.map { Pattern.format($0) }
        return parts.joined(separator: " · ")
    }

    static func format(_ n: Double) -> String { n == n.rounded() ? String(Int(n)) : String(n) }

    func tick(at t: Double) -> Tick {
        // Open: no phases to count. The circle swells a little every 12 s and the dot goes round once a
        // minute, so the screen is alive without telling you how to breathe.
        if isOpen {
            return Tick(phase: .rest, remaining: 0, scale: 0.72 + 0.04 * sin(t * 2 * .pi / 12),
                        turn: (t / 60).truncatingRemainder(dividingBy: 1))
        }
        var t = t.truncatingRemainder(dividingBy: cycle)
        let turn = t / cycle
        for (phase, length) in steps {
            if t < length {
                return Tick(phase: phase, remaining: length - t, scale: Pattern.scale(phase, t / length), turn: turn)
            }
            t -= length
        }
        return Tick(phase: .inhale, remaining: inhale, scale: Pattern.low, turn: 0)
    }

    private static func scale(_ phase: Phase, _ p: Double) -> Double {
        let eased: Double = p * p * (3 - 2 * p)
        let span: Double = 1 - low
        switch phase {
        case .inhale: return low + span * eased
        case .holdIn: return 1
        case .exhale: return 1 - span * eased
        case .holdOut: return low
        case .rest: return 0.72
        }
    }

    static let presets: [Pattern] = [
        Pattern(id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!, name: "Box", inhale: 4, holdIn: 4, exhale: 4, holdOut: 4),
        Pattern(id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!, name: "4-7-8", inhale: 4, holdIn: 7, exhale: 8, holdOut: 0),
        Pattern(id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!, name: "Relax", inhale: 4, holdIn: 0, exhale: 6, holdOut: 0),
        Pattern(id: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!, name: "Coherent", inhale: 5.5, holdIn: 0, exhale: 5.5, holdOut: 0),
        Pattern(id: openID, name: "Open", inhale: 0, holdIn: 0, exhale: 0, holdOut: 0),
    ]
}
