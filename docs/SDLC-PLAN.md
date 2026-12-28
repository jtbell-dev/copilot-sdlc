# SDLC Iteration Plan

Each iteration is one small experiment: write the instructions, run them, observe, then decide what to change. The owner writes all skill, evaluator, and orchestrator content (see `AGENTS.md`); Copilot advises only.

## Principles

- **Thin vertical slice first.** Get one real request through all seven steps, however crudely, before improving any single step.
- **One variable per iteration.** Change one thing at a time so the cause of a difference is clear.
- **Evidence before structure.** Add schema fields, agents, and states only after a real run shows they are needed.
- **Keep a learning log.** After each iteration, write 3 lines: what was expected, what happened, what changes next.

## Iteration 0: Baseline (setup only)

- Copy the latest pipeline snapshot to the working location; merge its `AGENTS.md` content with the author-owned-instructions preference.
- Settle the `verify.yaml` / `verification.yaml` naming.
- Pick a small real target: a modest change to an existing app, with a one- or two-sentence request.
- **Done when:** the folder layout is in place and the target is chosen.

## Iteration 1: Manual walk-through (no runner)

- **Goal:** learn what each stage should do.
- **Write:** one-paragraph Role, Task, Context, Constraints for `requirements`, `specification`, and `verify`. Leave the others as TODO.
- **Run:** invoke each skill by hand in Copilot chat; save the YAML to `runs/<id>/output/`.
- **Observe:** where output was vague, where intervention was needed, what the previous stage should have said.
- **Decision:** shared error-handling logic lives in `contracts/error-handling.md`, which each skill references as an input. Errors are recorded in each artifact's top-level `errors` array, and the next skill stops if that array is not empty. Moving the mechanical parts (gating the next step) into `pipeline.yaml` and the orchestrator is deferred until a runner exists.
- **Open issue:** new requirements may arise during human interaction and judgement (for example, while reviewing assumptions, open questions, or specification output). The pipeline needs a way to accommodate them, such as feeding them back into `requirements`. The approach is not decided and need not be solved in Iteration 1.
- **Done when:** three artifacts exist with a note on each gap.

## Iteration 2: Evaluation criteria

- **Goal:** learn what "good" means for these three skills.
- **Write:** `-ec.md` for the same three skills, informed by Iteration 1 gaps. Make each criterion measurable and add one Given-When-Then example.
- **Run:** score the saved artifacts by hand against the criteria.
- **Observe:** which criteria were unclear or could not be judged.
- **Done when:** the same artifact gets the same score twice.

## Iteration 3: Schemas and traceability

- **Goal:** make hand-offs checkable.
- **Write:** item shapes for the three schemas, with IDs (`REQ-001`, `SPEC-001`), references to upstream IDs, and an evidence field for `verify`.
- **Run:** validate the saved artifacts with an off-the-shelf JSON Schema validator.
- **Observe:** which fields were useful and which were ceremony.
- **Done when:** a `verify` result can be traced back to a requirement.

## Iteration 4: Remaining skills

- **Goal:** complete the chain.
- **Write:** `design`, `tasks`, `implement`, `review`, one at a time in that order; rerun the full chain after each.
- **Observe:** whether `implement` is honest about what it changed, and whether `verify` catches mistakes.
- **Done when:** one real change runs end to end through all 7 skills.

## Iteration 5: Evaluator agent

- **Goal:** separate judging from doing.
- **Write:** the `evaluator` RTCC and Decision Rules. It reads an artifact and its `-ec.md` and never edits.
- **Run:** compare its verdicts with the hand scores from Iteration 2.
- **Observe:** where it disagrees, and whether the criteria or the evaluator is at fault.
- **Done when:** it mostly agrees with the owner and the exceptions are understood.

## Iteration 6: Minimal runner and telemetry

- **Goal:** automate only what has already been done by hand.
- **Build:** a simple sequential script (about 100 lines) that loads steps from `pipeline.yaml`, invokes each skill, validates the schema, runs the evaluator, and appends to `events.jsonl`. Copilot may help with this code, since it is not a skill or agent definition.
- **Write:** a GQM note per metric. Example: goal = less rework; question = which skill causes the most corrections; metric = retries by originating skill.
- **Done when:** one command reruns the Iteration 4 scenario and produces comparable events.

## Iteration 7: Orchestrator and correction loop

- **Goal:** add control only where the runner shows a need.
- **Write:** the `orchestrator` RTCC and Decision Rules: when to retry, stop, or escalate; wire in `max_correction_attempts` and approval gates.
- **Observe:** whether the state machine matches real runs. Add states such as `awaiting_approval` only if a run needs them.
- **Done when:** a deliberately failing verification triggers a bounded correction and a recorded stop.

## Iteration 8: Broaden and improve

- Run 3 to 5 different requests, including one new application and one modification.
- Use telemetry to rank problems and fix the most expensive first.
- Consider optional agents (requirements analyst, development agent, improvement analyst) only if the data supports them.

## Copilot's role

- Review drafts against the README and `AGENTS.md` conventions.
- Suggest wording or criteria in chat for the owner to accept or reject.
- Help build non-instruction code such as the runner and validation script.
- Point out inconsistencies in the owner's criteria.
