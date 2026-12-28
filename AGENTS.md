# AI Pipeline Guidelines

## Author-owned instructions
- The repository owner writes the content of every skill (`SKILL.md`), skill evaluation-criteria file (`*-ec.md`), and agent definition (`*.agent.md`) by hand.
- Never create, edit, fill in, or replace TODO placeholders in these files without explicit consent from the owner for that specific change.
- Suggestions are welcome: propose wording, structure, or criteria in chat and let the owner decide and apply them.
- Applies to every copy and version of these files, including those under `docs/`.

## Architecture
- Follow SOLID principles, prioritizing single responsibility.
- Keep skills atomic, reusable, and independently testable.
- Keep orchestration separate from skill execution.
- Prefer domain-agnostic infrastructure.

## Naming
- Skills are named `software-{verb}-{output}` (directory and `name:` match), for example `software-verify-verification`.
- A skill's artifact is `{output}.yaml`, validated by `contracts/software/{output}.schema.yaml`; its criteria file is `software-{verb}-{output}-ec.md`.
- Pipeline step IDs equal `{output}`, except step `development`, which runs `software-develop-solution` (output `solution`); the artifact's `skill:` field holds the full skill name.
- Run `scripts/check-naming.ps1` after adding or renaming skills, schemas, or artifacts.

## Instructions
- Use RTCC: Role, Task, Context, Constraints.
- Keep instructions concise and explicit.
- Do not duplicate shared instructions in individual agents.
- Do not expand responsibilities beyond the assigned task.

## Contracts
- AI-proposed behavior may enter artifacts for human confirmation. Behavior a human adds in a review, resolution, comment, or other response is recorded in `PARKING-LOT.md` per `contracts/parking-lot.md` and not carried forward.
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
- `.github/agents/<name>.agent.md` defines each pipeline agent's specific role, task, context, constraints, and output.
- `.github/skills/software-<stage>/SKILL.md` defines each skill's single transformation.
- Keep agent-specific and skill-specific instructions local; do not duplicate them here.
- `.github/agents/*.agent.md` are native GitHub Copilot custom agents. Being discoverable does not mean pipeline execution exists; the eventual runner must still invoke them.

## Framework conventions
- Use RTCC for skills and agent definitions; avoid introducing competing prompt mnemonics without a demonstrated need.
- Apply contract-first design: declare required inputs and validate YAML outputs against the matching schema before handoff.
- Use the explicit pipeline state machine for sequencing; use OODA-style observe, orient, decide, act only for bounded recovery decisions.
- Express evaluation criteria as measurable outcomes, optionally with Given-When-Then examples.
- Apply Goal-Question-Metric (GQM) to telemetry: state the improvement goal, the question it answers, and the observable metric.
- Keep framework conventions here rather than duplicating them in every skill.
