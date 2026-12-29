import Testing
@testable import Airwell

@Test func asksForARatingFromTheThirdSessionOncePerVersion() {
    #expect(!RatingPrompt.shouldAsk(sessions: 2, askedVersion: nil, version: "1.7"))
    #expect(RatingPrompt.shouldAsk(sessions: 3, askedVersion: nil, version: "1.7"))
    #expect(!RatingPrompt.shouldAsk(sessions: 40, askedVersion: "1.7", version: "1.7"))
    #expect(RatingPrompt.shouldAsk(sessions: 40, askedVersion: "1.6", version: "1.7"))
}
