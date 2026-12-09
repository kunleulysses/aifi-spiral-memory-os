import XCTest
@testable import AIFiCreatureCore

final class CanaryEvidenceTests: XCTestCase {
    private let manager = CreatureCanaryRolloutManager()

    private func module(version: Int) -> GeneratedCreatureModule {
        GeneratedCreatureModule(
            id: "room-song", version: version, type: .roomEvent,
            permissions: [.writeRoom], declaredEvents: [.comfort], expectedGameTruthImpact: 0.5,
            rollbackTrigger: RollbackTrigger(metric: "stress_delta", threshold: 0.2, comparison: ">")
        )
    }

    func testEarlierReleaseCannotQualifyItsSuccessor() {
        let original = module(version: 1)
        let feedback = GameTruthLabel(
            moduleId: original.id, engagementDelta: 1, affectionDelta: 1, boredomDelta: 0,
            stressDelta: 0, explicitLike: true, crashFree: true, rollbackTriggered: false
        )
        let labels = Array(repeating: feedback, count: 3)
        XCTAssertEqual(manager.decide(module: original, labels: labels).stage, .expanded)
        XCTAssertEqual(manager.decide(module: module(version: 2), labels: labels).stage, .testPetsOnly)
    }

    func testCurrentVersionRoundTripsAndUsesItsOwnRollbackSignals() throws {
        let current = module(version: 2)
        let good = GameTruthLabel(
            moduleId: current.id, moduleVersion: 2, engagementDelta: 1, affectionDelta: 1,
            boredomDelta: 0, stressDelta: 0, explicitLike: true, crashFree: true, rollbackTriggered: false
        )
        let decoded = try JSONDecoder().decode(GameTruthLabel.self, from: JSONEncoder().encode(good))
        XCTAssertEqual(decoded, good)
        var previousRollback = good
        previousRollback.moduleVersion = 1
        previousRollback.rollbackTriggered = true
        let labels = [decoded, good, good, previousRollback]
        XCTAssertEqual(manager.decide(module: current, labels: labels).stage, .expanded)
        var currentRollback = good
        currentRollback.rollbackTriggered = true
        XCTAssertEqual(manager.decide(module: current, labels: labels + [currentRollback]).stage, .rolledBack)
    }

    func testUnversionedPersistedFeedbackIsReadableAndInsufficientToPromote() throws {
        let raw = """
        {"moduleId":"room-song","engagementDelta":1,"affectionDelta":1,"boredomDelta":0,"stressDelta":0,
        "explicitLike":true,"crashFree":true,"rollbackTriggered":false}
        """
        let legacy = try JSONDecoder().decode(GameTruthLabel.self, from: Data(raw.utf8))
        XCTAssertNil(legacy.moduleVersion)
        let labels = Array(repeating: legacy, count: 3)
        XCTAssertFalse(manager.decide(module: module(version: 1), labels: labels).allowedForLivePets)
        XCTAssertFalse(manager.decide(module: module(version: 2), labels: labels).allowedForLivePets)
    }
}
