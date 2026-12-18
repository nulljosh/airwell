import SwiftUI

extension ProPlan {
    static let app = ProPlan(
        name: "Airwell Pro", base: "com.nulljosh.breathe.pro", firstVersion: "1.7", firstBuild: "202612181900",
        symbol: "wind",
        points: [("As many patterns of your own as you like", "waveform.path"),
                 ("Design your own theme, colour by colour", "paintpalette")],
        alwaysFree: "Every built-in pattern, one of your own, your streak and history, the widget, reminders and Apple Health stay free.",
        privacy: URL(string: "https://airwell.jaybulb.com/privacy")!)
}
