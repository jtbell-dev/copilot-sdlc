# copilot-sdlc
AI-driven SDLC implementation

# AI Pipeline: software-development path

A bare-bones, AI-driven software development lifecycle built from small Copilot skills coordinated by two minimal agents. This repository is a **starter scaffold**, not an executable orchestration engine. The intent is an organic flow from a business request to a new application or a targeted modification of an existing one, with structured artifacts, independent evaluation, and simple observability.

## Repository structure

```text
copilot-sdlc/
  AGENTS.md
  README.md
  LICENSE
  pipeline.yaml
  .gitignore
  .github/
    agents/
      orchestrator.agent.md
      evaluator.agent.md
    skills/
      software-extract-requirements/        (SKILL.md, software-extract-requirements-ec.md)
      software-define-specification/        (SKILL.md, software-define-specification-ec.md)
      software-define-design/               (SKILL.md, software-define-design-ec.md)
      software-decompose-tasks/             (SKILL.md, software-decompose-tasks-ec.md)
      software-implement-implementation/    (SKILL.md, software-implement-implementation-ec.md)
      software-verify-verification/         (SKILL.md, software-verify-verification-ec.md)
      software-assess-review/               (SKILL.md, software-assess-review-ec.md)
  contracts/
    software/                  (one <output>.schema.yaml per output)
  scripts/
    check-naming.ps1           (enforces the naming convention)
  runs/
    example/                   (placeholder artifacts)
  docs/                        (SDLC-PLAN.md, earlier pipeline snapshots, migration notes)
```

- `AGENTS.md` provides shared repository guidance.
- `.github/agents/*.agent.md` defines native GitHub Copilot custom agents.
- `SKILL.md` defines each skill's responsibility.
- `*-ec.md` defines independent evaluation criteria for each skill, stored beside its `SKILL.md`.
- Skill directory names (for example `software-extract-requirements`) are the Copilot discovery names and follow `software-{verb}-{output}`. Pipeline step IDs equal the output name (for example `requirements`) and map to skill directories in `pipeline.yaml`.
- Each skill's artifact is `{output}.yaml`, validated by `contracts/software/{output}.schema.yaml`, and its criteria file is `software-{verb}-{output}-ec.md`. Run `scripts/check-naming.ps1` to verify.
- `pipeline.yaml` describes the intended orchestration contract, not a working execution engine.
- `docs/` holds the iteration plan and archived earlier versions of the scaffold; these are reference material, not part of the active pipeline.

## Design goals

- **Single responsibility:** each skill owns exactly one transformation and one primary YAML output. In particular, implementation does not evaluate itself.
- **RTCC:** every `SKILL.md` and `*.agent.md` contains editable one-line placeholders for Role, Task, Context, and Constraints. Fill these incrementally rather than building large prompts up front.
- **Contract-driven:** outputs are YAML, validated against JSON Schema expressed in YAML under `contracts/software/`. A common envelope carries `schema_version`, `run_id`, `skill`, `inputs`, and `data`.
- **Separation of concerns:** evaluation criteria live in `software-{verb}-{output}-ec.md`, adjacent to the skill; execution telemetry is stored per run.
- **Future extensibility:** `.github/skills/software-*` and `contracts/software/` are one domain path. Future domain paths can be added without changing this path. The pipeline/orchestrator should stay domain-neutral.
- **Smallest viable workflow:** no mandatory security, documentation, deployment, or performance sub-agents yet. The review stage can flag these needs.

## Instruction hierarchy

- **`AGENTS.md` (repository root):** shared architectural, RTCC, contract, evaluation, telemetry, and execution rules for coding agents working on this project.
- **`.github/agents/<name>.agent.md`:** native GitHub Copilot custom-agent definitions with agent-specific RTCC. Discoverability in Copilot does not imply a pipeline runner exists.
- **`.github/skills/software-{verb}-{output}/SKILL.md`:** skill-specific RTCC and YAML output contract.
- **`README.md`:** human-oriented intent, structure, and operating guidance.

Keep shared rules at the root, specific behavior close to its owner, and avoid duplicate instructions. Add nested `AGENTS.md` files only if a domain or subproject truly needs different guidance. A runner must still invoke the agents and skills and apply the gates; this scaffold does not implement that runtime.

## Framework conventions

- **RTCC** remains the common prompt skeleton for skills and agents. Each skill's Context placeholder now explicitly calls for input artifacts and relevant repository context.
- **Contract-first design** means YAML handoffs are checked against `contracts/software/*.schema.yaml` before downstream use.
- **State machine** in `pipeline.yaml` defines the proposed run-level states `pending`, `running`, `evaluating`, `correcting`, `completed`, `blocked`, and `failed`. The orchestrator controls transitions; `correcting` is reserved for bounded implementation corrections after verification failure. These are design rules, not executable logic.
- **OODA-style recovery** (observe, orient, decide, act) guides the orchestrator when failures occur, but does not bypass gates or human approval.
- **SMART and Given-When-Then** guide each `-ec.md` file; placeholders remain editable and do not constitute working evaluation tests.
- **GQM (Goal-Question-Metric)** guides observability. For example: goal = reduce rework; question = which skill causes downstream corrections?; metric = correction attempts grouped by originating skill and version. Other useful metrics include evaluation pass rate, latency, and token usage.

The two agent definitions now include a `Decision Rules` placeholder. These conventions belong in root `AGENTS.md`, not repeated as long instructions in every agent and skill. The state machine is deliberately small and leaves detailed error routing to a future runner implementation.

## Agents: coordination without skill bloat

Two agent definitions are now included, with the same concise RTCC placeholders as skills:

| Agent | Responsibility | Explicit boundary |
|---|---|---|
| `.github/agents/orchestrator.agent.md` | Manage run state, choose the next configured skill, provide only relevant context, apply schema/evaluation gates, log events, and coordinate bounded recovery and approvals. | Must not invent or rewrite business requirements, implement code itself, or override failed gates. |
| `.github/agents/evaluator.agent.md` | Independently assess each output against the skill's adjacent `software-{verb}-{output}-ec.md`, producing findings and pass/fail evidence. | Must not edit the output under evaluation or alter criteria to force a pass. |

**Skills do the transformations; agents coordinate and judge them.** Neither agent replaces the seven existing skill contracts. `pipeline.yaml` identifies the agents and a proposed maximum of two correction attempts; this is a design configuration, not an executable Copilot agent API.

### Execution flow

1. Orchestrator starts a run and selects the next skill in `pipeline.yaml`.
2. Skill consumes its declared inputs and writes its YAML artifact (plus actual source changes for `software-implement-implementation`).
3. Deterministic schema validation runs first. Invalid outputs stop progression.
4. Evaluator reads the artifact and the corresponding `-ec.md`, then records findings in `evaluations.yaml`.
5. Orchestrator records telemetry, advances only on a passing gate, or stops/requests clarification.
6. On verification failure, orchestrator may return findings to implementation for up to two controlled corrections, then rerun verification. Every attempt is recorded.
7. Deployment and destructive operations require human approval; a `review` decision is not permission to deploy.

Keep evaluation criteria independently editable and ensure the evaluator has access to the correct skill version and artifact. Never claim a skill was invoked, a change applied, or a metric measured unless it actually occurred.

### Future optional agents (not included yet)

- **Requirements analyst:** interactive clarification when ambiguity becomes a measured bottleneck.
- **Development agent:** multi-step repository navigation and targeted fixes when tool-heavy implementation warrants it.
- **Improvement analyst:** periodic analysis of failures, latency, token cost, and downstream rework, recommending rather than silently applying skill changes.

Introduce these only when telemetry justifies additional complexity. Keep agents replaceable and skills reusable.

## Pipeline

| Order | Skill | Primary input | Primary output | Sole responsibility |
|---|---|---|---|---|
| 1 | `software-extract-requirements` | `input/request.md` | `requirements.yaml` | Capture business needs as requirements |
| 2 | `software-define-specification` | `requirements.yaml` | `specification.yaml` | Define observable, testable behavior |
| 3 | `software-define-design` | `specification.yaml` and relevant repository context | `design.yaml` | Define the technical approach |
| 4 | `software-decompose-tasks` | `design.yaml` | `tasks.yaml` | Break design into implementable units |
| 5 | `software-implement-implementation` | `tasks.yaml` and source repository | Source changes plus `implementation.yaml` | Execute the changes |
| 6 | `software-verify-verification` | `specification.yaml`, code changes, tests | `verification.yaml` | Record validation evidence |
| 7 | `software-assess-review` | Design, changes, verification | `review.yaml` | Assess readiness and remaining risks |

`pipeline.yaml` describes the intended sequence, not a native Copilot execution format. Supply a runner or compatible Copilot agent host to interpret the two agent definitions, invoke skills, validate contracts, apply gates, and emit telemetry. Paths in `SKILL.md` are relative to the repository root; adjust them for the eventual Copilot skills host.

## Folder conventions

- `AGENTS.md`: shared repository-wide coding-agent guidance.
- `.github/agents/<name>.agent.md`: concise coordination or evaluation agent definition.
- `.github/skills/software-{verb}-{output}/SKILL.md`: minimal skill definition and RTCC placeholders.
- `.github/skills/software-{verb}-{output}/software-{verb}-{output}-ec.md`: evaluation-criteria placeholder, maintained separately from skill instructions.
- `contracts/software/{output}.schema.yaml`: minimal machine-readable output contract. Schemas currently require an envelope and named data arrays, intentionally leaving item shapes flexible for iteration.
- `runs/<run-id>/input/`: initial request and optional supporting inputs.
- `runs/<run-id>/output/`: structured skill artifacts; implementation code changes live in the target source repository, not these manifests.
- `runs/<run-id>/telemetry/events.jsonl`: append-only execution events, one compact JSON object per line.
- `runs/<run-id>/telemetry/evaluations.yaml`: evaluation outcomes and findings.
- `runs/example/`: placeholder artifacts, **not real execution results**. The empty JSONL file is intentional.

## Suggested output envelope

Shown for `requirements.yaml`; other outputs follow the same envelope, and most also carry a run-level `status` (`completed`, `blocked`, or `failed`).

```yaml
schema_version: '1.0'
run_id: '<run-id>'
skill: software-extract-requirements
inputs:
  - runs/<run-id>/input/request.md
data:
  requirements:
    - id: REQ-0001
      description: '<brief description, 10 words or fewer>'
      status: incomplete   # completed | incomplete | failed
      assumptions: []
      open_questions: []
```

Use stable references such as `REQ-0001`, `SPEC-001`, and `TASK-001` within data entries as the contracts become more specific. Preserve traceability from business intent to acceptance criteria, implementation, and tests. An unresolved question or insufficient evidence should be explicit; never fabricate missing context.

## Evaluation and observability

Each skill should be evaluated against its own `-ec.md` criteria after execution. Capture both schema validity and semantic quality; a valid YAML file is not automatically a good result. Proposed evaluation entry:

```yaml
run_id: '<run-id>'
evaluations:
  - skill: software-extract-requirements
    criteria_file: software-extract-requirements-ec.md
    passed: true
    findings: []
```

Proposed JSONL event shape (one line per event in the actual file):

```json
{"timestamp":"<ISO-8601>","run_id":"<run-id>","skill":"software-extract-requirements","skill_version":"0.1","event":"skill.completed","duration_ms":1200,"input_tokens":850,"output_tokens":310,"estimated_cost_usd":null,"schema_valid":true,"evaluation_passed":true,"attempt":1}
```

The event above is **illustrative**, not a measured execution. Record token counts, duration, and cost only when observable; otherwise use `null` or omit the metric. Avoid storing secrets, raw prompts, customer data, or sensitive code in telemetry. Retain input/output identifiers or hashes where possible. Track failure rate, evaluation pass rate, duration, token usage, retry counts, and downstream rework by skill/version.

## Workflow and safety

1. Create a unique run directory and write `input/request.md`.
2. Run skills in the declared order, feeding only the inputs required by each contract.
3. Validate each YAML output and evaluate it against the adjacent criteria file.
4. Stop on failed gates; record the reason. Do not silently advance with invalid artifacts.
5. If verification fails, return findings to implementation for a controlled correction, with a bounded retry policy decided by the orchestrator.
6. Require human approval for consequential deployments or destructive operations. Do not conflate `review` with deployment.

For new development, design proposes an initial structure. For modifications, it inspects the existing repository and favors minimal changes. `implementation.yaml` describes real source changes and must not claim changes that were not made.

## First iteration checklist

1. Replace RTCC placeholders in each skill and both agents; fill the agents' Decision Rules.
2. Replace each evaluation placeholder with measurable checks.
3. Tighten schemas to include IDs, references, and evidence fields as real examples emerge.
4. Build or configure a simple sequential runner implementing the orchestrator/evaluator boundaries, schema validation, bounded retries, and JSONL event logging.
5. Test with one small change to an existing application, then prioritize improvements using measured failures, latency, cost, and rework.

**Non-goals:** full autonomous deployment, a universal domain ontology, elaborate agent hierarchies, and a production observability platform.
