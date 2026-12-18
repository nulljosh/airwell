import SwiftUI

/// One slice of a ring, `from` and `to` as fractions of a turn starting at the top.
private struct Arc: Shape {
    var from: Double, to: Double, gap: CGFloat

    func path(in rect: CGRect) -> Path {
        let r = min(rect.width, rect.height) / 2
        let inset = gap / 2 / max(r, 1)
        return Path { p in
            p.addArc(center: CGPoint(x: rect.midX, y: rect.midY), radius: r,
                     startAngle: .radians(from * 2 * .pi - .pi / 2 + inset),
                     endAngle: .radians(to * 2 * .pi - .pi / 2 - inset), clockwise: false)
        }
    }
}

/// A pattern drawn as a ring: one arc per phase, as long as the phase is.
struct PhaseRing: View {
    @Environment(\.palette) private var palette
    var pattern: Pattern
    var active: Phase?
    var idle = 0.28
    var lineWidth: CGFloat = 4

    var body: some View {
        ZStack {
            if pattern.segments.isEmpty {   // Open: one faint whole ring, nothing to follow
                Circle().stroke(palette.breath.color.opacity(idle), lineWidth: lineWidth)
            }
            ForEach(pattern.segments, id: \.phase) { s in
                Arc(from: s.from, to: s.to, gap: lineWidth * 2.5)
                    .stroke(palette.breath.color.opacity(s.phase == active ? 1 : idle), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            }
        }
        .padding(lineWidth / 2)
        .animation(.smooth(duration: 0.6), value: active)
        .accessibilityHidden(true)
    }
}

/// The breathing circle inside its ring. A dot rides the ring, once round per breath.
struct BreathCircle<Content: View>: View {
    @Environment(\.palette) private var palette
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var pattern: Pattern
    var tick: Tick?
    @ViewBuilder var content: Content

    var body: some View {
        let scale = tick?.scale ?? 0.7
        let full = (scale - Pattern.low) / (1 - Pattern.low)
        // Reduce Motion: the circle holds still and its halo brightens and dims instead.
        let size = (reduceMotion ? 0.75 : scale) * 0.88
        let halo = reduceMotion ? 0.06 + 0.3 * full : 0.16
        ZStack {
            PhaseRing(pattern: pattern, active: tick?.phase)
            if let tick, !reduceMotion {
                GeometryReader { g in
                    Circle().fill(palette.breath.color).frame(width: 14, height: 14)
                        .position(x: g.size.width / 2, y: 2)
                        .rotationEffect(.degrees(tick.turn * 360))
                }
            }
            Circle().fill(palette.breath.color.opacity(halo)).scaleEffect(size)
            Circle().fill(palette.breath.color.opacity(halo * 1.5)).scaleEffect(size * 0.89)
            Circle().fill(palette.breath.color).scaleEffect(size * 0.78)
            content.foregroundStyle(palette.onBreath.color)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 420)
    }
}

/// The app background with a faint light behind the circle.
struct GlowBackground: View {
    @Environment(\.palette) private var palette

    var body: some View {
        palette.background.color
            .overlay(RadialGradient(colors: [palette.breath.color.opacity(0.14), .clear], center: .center, startRadius: 0, endRadius: 420))
            .ignoresSafeArea()
    }
}
