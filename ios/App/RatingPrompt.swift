import Foundation

/// When Airwell asks for an App Store rating: after a few finished sessions, once per version,
/// and only once the ending screen is closed. Apple limits how often its sheet really appears.
enum RatingPrompt {
    static let wins = 3
    static let askedKey = "ratingAskedVersion"

    static func shouldAsk(sessions: Int, askedVersion: String?, version: String) -> Bool {
        sessions >= wins && askedVersion != version
    }
}
