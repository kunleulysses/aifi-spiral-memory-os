import AIFiCreatureCore
import Foundation

private struct RolloutScenario: Decodable {
    struct Batch: Decodable {
        let name: String
        let labels: [GameTruthLabel]
    }

    let module: GeneratedCreatureModule
    let batches: [Batch]
}

func replayRollout(at url: URL) throws {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let scenario = try decoder.decode(RolloutScenario.self, from: Data(contentsOf: url))
    let manager = CreatureCanaryRolloutManager()
    var history: [GameTruthLabel] = []

    print("Canary replay | \(scenario.module.id) v\(scenario.module.version)")
    for batch in scenario.batches {
        history.append(contentsOf: batch.labels)
        let decision = manager.decide(module: scenario.module, labels: history)
        print("\(batch.name) -> \(decision.stage.rawValue) (\(decision.reason))")
    }
}
