import Foundation
#if os(iOS)
import HealthKit
#endif

/// Mindful minutes in Apple Health. Write only: Airwell never reads anything back,
/// and nothing is saved until the person turns it on in Settings and allows it.
@MainActor
enum Health {
    #if os(iOS)
    private static let store = HKHealthStore()
    private static let mindful = HKCategoryType(.mindfulSession)

    /// Health exists on iPhone, not on Mac or iPad without the Health app.
    static var available: Bool { HKHealthStore.isHealthDataAvailable() }
    static var allowed: Bool { available && store.authorizationStatus(for: mindful) == .sharingAuthorized }

    /// Shows the system sheet the first time; true when writing is allowed.
    static func authorize() async -> Bool {
        guard available else { return false }
        do { try await store.requestAuthorization(toShare: [mindful], read: []) } catch { return false }
        return allowed
    }

    /// One mindful session, ending now.
    static func save(seconds: Int, end: Date = .now) {
        guard allowed, seconds > 0 else { return }
        let sample = HKCategorySample(type: mindful, value: HKCategoryValue.notApplicable.rawValue,
                                      start: end.addingTimeInterval(-Double(seconds)), end: end)
        store.save(sample) { _, _ in }
    }
    #else
    static var available: Bool { false }
    static var allowed: Bool { false }
    static func authorize() async -> Bool { false }
    static func save(seconds: Int, end: Date = .now) {}
    #endif
}
