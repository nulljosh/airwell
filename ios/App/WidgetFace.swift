import SwiftUI

/// The widget's face. Lives in the app too, so a DEBUG screen can show it for screenshots.
struct WidgetFace: View {
    enum Size { case small, medium }
    let size: Size
    let days: [Date]
    let palette: Palette
    var now: Date = .now

    var body: some View {
        let streak = Days.streak(days, now: now)
        let week = Days.week(days, now: now)
        let done = week.filter(\.done).count
        let ink = palette.isDark ? Color.white : Color.black
        Group {
            switch size {
            case .small:
                VStack(alignment: .leading, spacing: 0) {
                    Image(systemName: "wind").font(.system(size: 15, weight: .semibold)).foregroundStyle(palette.breath.color)
                    Spacer(minLength: 0)
                    Text(streak, format: .number).font(.system(size: 44, weight: .semibold, design: .rounded)).monospacedDigit()
                        .minimumScaleFactor(0.6).lineLimit(1)
                    Text("day streak").font(.footnote.weight(.medium)).foregroundStyle(ink.opacity(0.6))
                    dots(week, dot: 12).padding(.top, 10)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            case .medium:
                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 0) {
                        Image(systemName: "wind").font(.system(size: 15, weight: .semibold)).foregroundStyle(palette.breath.color)
                        Spacer(minLength: 0)
                        Text(streak, format: .number).font(.system(size: 52, weight: .semibold, design: .rounded)).monospacedDigit()
                            .minimumScaleFactor(0.6).lineLimit(1)
                        Text("day streak").font(.footnote.weight(.medium)).foregroundStyle(ink.opacity(0.6))
                    }
                    .frame(maxHeight: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 10) {
                        Text(String(localized: "\(done) of 7 days this week")).font(.footnote.weight(.medium)).foregroundStyle(ink.opacity(0.6))
                        HStack(spacing: 0) {
                            ForEach(week, id: \.day) { d in
                                VStack(spacing: 6) {
                                    Text(d.day, format: .dateTime.weekday(.narrow)).font(.caption2).foregroundStyle(ink.opacity(0.5))
                                    dot(d, size: 20)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                }
            }
        }
        .foregroundStyle(ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(localized: "\(streak) day streak, \(done) of 7 days this week"))
    }

    private func dots(_ week: [(day: Date, done: Bool)], dot size: CGFloat) -> some View {
        HStack(spacing: 5) { ForEach(week, id: \.day) { dot($0, size: size) } }
    }

    private func dot(_ d: (day: Date, done: Bool), size: CGFloat) -> some View {
        Circle().fill(palette.breath.color.opacity(d.done ? 1 : 0.16))
            .overlay {
                if Calendar.current.isDate(d.day, inSameDayAs: now) { Circle().strokeBorder(palette.breath.color, lineWidth: 1.5).padding(-3) }
            }
            .frame(width: size, height: size)
    }
}
