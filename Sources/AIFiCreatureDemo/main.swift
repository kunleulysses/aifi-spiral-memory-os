import AIFiCreatureCore
import Foundation

func printSummary(_ state: PetState) {
    print("== \(state.name) ==")
    print("stage:", state.lifeStage.rawValue)
    print("mood:", state.mood.rawValue)
    print("adult:", state.livingGenome.adultArchetype)
    print("glow:", String(format: "%.2f", state.livingGenome.glow))
    print("markings:", String(format: "%.2f", state.livingGenome.markings))
    print("room warmth:", String(format: "%.2f", state.roomGenome.lightWarmth))
    print("hidden door:", String(format: "%.2f", state.roomGenome.hiddenDoorProgress))
    print("crystals:", state.memoryCrystals.map(\.title).joined(separator: ", "))
    print("quests:", state.activeQuestlines.map(\.title).joined(separator: ", "))
    print()
}

func runSimulation() {
    let simulation = CreatureSimulation()
    let gentle = simulation.run(name: "Astra", events: CreatureSimulation.gentleExplorerEvents, days: 24)
    let repaired = simulation.run(name: "Noct", events: CreatureSimulation.chaoticRepairEvents, days: 24)

    printSummary(gentle)
    printSummary(repaired)
    print("critical capabilities live:", CreatureCapabilityManifest.verticalSlice.allCriticalLive)
}

let arguments = Array(CommandLine.arguments.dropFirst())
let usage = "Usage: aifi-creature-demo [--replay <scenario.json>]"

if arguments.isEmpty {
    runSimulation()
} else if arguments == ["--help"] || arguments == ["-h"] {
    print(usage)
} else if arguments.count == 2 && arguments[0] == "--replay" {
    do {
        try replayRollout(at: URL(fileURLWithPath: arguments[1]))
    } catch {
        FileHandle.standardError.write(Data("Replay failed: \(error)\n".utf8))
        exit(EXIT_FAILURE)
    }
} else {
    FileHandle.standardError.write(Data((usage + "\n").utf8))
    exit(EXIT_FAILURE)
}
