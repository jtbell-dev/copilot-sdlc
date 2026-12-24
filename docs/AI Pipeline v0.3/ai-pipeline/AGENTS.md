# AI Pipeline Guidelines

## Architecture
- Follow SOLID principles, prioritizing single responsibility.
- Keep skills atomic, reusable, and independently testable.
- Keep orchestration separate from skill execution.
- Prefer domain-agnostic infrastructure.

## Instructions
- Use RTCC: Role, Task, Context, Constraints.
- Keep instructions concise and explicit.
- Do not duplicate shared instructions in individual agents.
- Do not expand responsibilities beyond the assigned task.

## Contracts
- Prefer YAML for structured outputs.
- Follow the applicable schema in `contracts/`.
- Preserve identifiers and traceability between stages.
- Never fabricate missing information.

## Evaluation
- Evaluate each skill against its corresponding `-ec.md` file.
- Keep evaluation independent from execution.
- Report failures rather than silently correcting outputs.

## Observability
- Record execution events in JSONL.
- Capture duration, tokens, retries, and evaluation results when available.
- Record only metrics that are actually available.
- Avoid sensitive data in telemetry.

## Execution
- Follow `pipeline.yaml` for workflow sequencing.
- Respect approval gates and retry limits.
- Prefer minimal changes to existing applications.
- Never claim an action succeeded without evidence.

## Instruction scope
- This root `AGENTS.md` defines shared repository guidance.
- `agents/<name>/AGENT.md` defines each pipeline agent's specific role, task, context, constraints, and output.
- `skills/software/<name>/SKILL.md` defines each skill's single transformation.
- Keep agent-specific and skill-specific instructions local; do not duplicate them here.
- The singular `AGENT.md` files are pipeline-specific definitions, not a universal coding-agent configuration format. The eventual runner must explicitly load them.
