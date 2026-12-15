# AI-Fi Spiral Memory OS

A Swift simulation turns a creature's treatment history into changes in mood, appearance, and its room. A separate Node backend can ask Qwen for proposed events. The Swift package runs its simulation and tests locally without an account.

## Try the core in five minutes

With Swift 6 on macOS 14 or later, run these commands from the repository root.

```sh
swift test
swift run aifi-creature-demo
```

The demo applies two treatment histories, advances each creature by 24 days, and prints both adults. In the verified run Astra became a Radiant Cartographer and Noct an Unwritten Familiar. Compare the two event sequences with the transition code to see where the outcomes diverge. [Simulation inputs](Sources/AIFiCreatureCore/Simulation.swift) · [State transitions](Sources/AIFiCreatureCore/CreatureEvolutionEngine.swift)

## One engineering decision to inspect

Can feedback for an earlier module release qualify its successor? The rollout evaluator matches both module ID and version before counting outcomes. A saved record without a version still decodes and stays out of rollout decisions. The regression suite exercises earlier-release approval, rollback isolation, and legacy records. [Rollout evaluator](Sources/AIFiCreatureCore/GeneratedModules.swift) · [Regression tests](Tests/AIFiCreatureCoreTests/CanaryEvidenceTests.swift)

### Replay a release decision

A room-song update is waiting to roll out. Its previous version already earned three good reviews. Give both versions' observations to the real Swift evaluator and watch what it does.

```sh
swift run aifi-creature-demo --replay docs/examples/canary-rollout.json
```

| Feedback available for version 2 | Decision |
| --- | --- |
| Three good outcomes for version 1, followed by one record with no version | Test pets only |
| Two good outcomes for version 2 | Test pets only |
| A third session raises stress | Hold |
| Two more good sessions bring the positive share to 4 of 5 | Expand |
| The next observation records a version 2 rollback | Roll back |

The [scenario file](docs/examples/canary-rollout.json) contains synthetic observations. To try a counterfactual, change the last observation’s `moduleVersion` from `2` to `1` and rerun. Version 2 stays expanded. Each row comes from feeding the accumulated observations into the same evaluator the tests call.

## Hackathon Track

Primary track: **MemoryAgent**

Secondary fit: **Agent Society**

## What It Does

The core loop is:

```text
experience -> spiral memory -> pattern or anti-pattern -> decision pressure -> action -> external truth -> updated memory
```

AI-Fi Spiral Memory OS can:

- Store treatment and outcome memories across sessions.
- Turn high-salience events into memory crystals.
- Use Qwen Cloud to generate memory events, repair quests, and module proposals.
- Label repeated negative outcomes as anti-pattern pressure.
- Validate generated modules before activation.
- Record outcome labels so self-improvement is accountable to external truth.
- Keep a strict finance boundary so this public demo cannot touch broker credentials or trading services.

## Qwen Cloud Integration

The backend uses Alibaba/Qwen Cloud through the OpenAI-compatible chat API.

Relevant file:

- [`backend/qwen-cloud-client.cjs`](backend/qwen-cloud-client.cjs)

Environment variables:

```bash
export DASHSCOPE_API_KEY="your-qwen-cloud-api-key"
export AIFI_QWEN_MODEL="qwen3.5-flash"
export AIFI_QWEN_CHAT_URL="https://dashscope-us.aliyuncs.com/compatible-mode/v1/chat/completions"
export AIFI_QWEN_TIMEOUT_MS=90000
export AIFI_QWEN_RETRIES=4
export AIFI_QWEN_IP_FAMILY=4
./scripts/run-demo-backend.sh
```

If no Qwen key is present, the backend uses a deterministic local fallback so judges can still run and test the project.

## Run Backend

```bash
./scripts/run-demo-backend.sh
```

Health check:

```bash
curl http://127.0.0.1:8787/creature/health
```

Generate a spiral memory event:

```bash
curl -s http://127.0.0.1:8787/creature/reality/generate \
  -H 'content-type: application/json' \
  -d '{"event":"the agent repeated a mistake and needs to form an anti-pattern"}'
```

The response identifies what produced this particular proposal. With no provider key configured, the request above returns these top-level fields.

```json
{
  "provider": "deterministic_fallback",
  "model": "local-spiral-memory-rules",
  "reason": "missing_qwen_key"
}
```

A successful Qwen request reports `provider` as `qwen_cloud`. Check the generation response when comparing runs. The health endpoint describes configuration, and a configured client can still fall back if its budget is exhausted or the request fails. This endpoint returns a proposal in `text`. The [HTTP handler](backend/creature-server.cjs) handles module submission and outcome recording on separate routes. [Provider selection and fallback](backend/qwen-cloud-client.cjs)

## Run Swift Core Tests

```bash
swift test
```

## Run Demo Simulation

```bash
swift run aifi-creature-demo
```

## Architecture

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Devpost Media And Demo Video

Gallery images are in [`media/devpost`](media/devpost).

The complete recording plan is in [`docs/VIDEO_DEMO_SCRIPT.md`](docs/VIDEO_DEMO_SCRIPT.md).

## Alibaba Cloud Deployment Proof

See [`docs/alibaba-cloud-deployment-proof.md`](docs/alibaba-cloud-deployment-proof.md).

## Finance Boundary

This repo intentionally excludes live finance infrastructure. See [`FINANCE_ISOLATION.md`](FINANCE_ISOLATION.md).

## Devpost Summary

Most agents remember facts. AI-Fi Spiral Memory OS remembers outcomes.

Positive experiences can become pattern candidates. Negative experiences become anti-pattern pressure. Qwen Cloud reasons over the memory field, proposes repair actions, and helps transform experience into safer future behavior.

The long-term vision is a memory operating system for autonomous agents in finance, robotics, logistics, healthcare operations, manufacturing, and any domain where agents need to mature over time.
