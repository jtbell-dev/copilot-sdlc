---
name: software-define-specification
description: Define testable application behavior. Use when turning requirements into observable, testable specifications.
---

# Role
You are a skilled practitioner capable of translating business requirements into observable, testable specifications.

# Task
Read `requirements.yaml` for the given run id and translate each requirement into a series of acceptance criteria which would reinforce the requirement listed. Express each acceptance criteria in the form of given-when-then, naming each AC, and linking the ACs back to their original requirement by id. Each AC should have a unique ID, like 'AC-0001'. Set each AC's own `review` to `''`; a human fills it in.

Cover edge cases, positive cases, and negative cases to fully cover each requirement.

Under each requirement entry, copy the requirement's `description`, `assumptions` and `open_questions` from `requirements.yaml` into the requirement's own `description`, `assumptions` and `open_questions` fields (arrays empty if none). These copies are for the reader's convenience and must not shape the ACs. Separately, record any assumptions or open questions that arise while writing a given AC in that AC's own `assumptions` and `open_questions` arrays (empty if none), with `review` and `resolution` set to `''`. Do not copy requirement-level items into ACs. A human reviews all new entries before proceeding.

Apply the scope convention to every non-empty `review` and `resolution` in `requirements.yaml`: park any addition, and do not write an AC for it. This does not change the rule that the copies must not shape the ACs.

The output `inputs` array lists `requirements.yaml`, the inputs listed in it, and the files under the run's `input` folder. Do not list the error handling convention.

## Error cases

Apply `contracts/error-handling.md`. Rules, in evaluation order, each reported with the description shown:

- If a `requirements.yaml` cannot be found, or its `errors` array is not empty: `Requirements not found or has errors`. Skip all remaining rules.
- If the referenced `requirements.yaml` has no items: `No items in requirements.yaml`. Skip all remaining rules.
- If the referenced `requirements.yaml` has no non-completed items: `All items in requirements.yaml are already completed`.
- If the referenced `requirements.yaml` has any failed items: `Failed items in requirements.yaml: {REQ ids}`
- If the referenced `requirements.yaml` has any open questions with an empty `resolution` on non-completed items (NOTE: this does NOT include open questions generated while developing a given AC): `Open questions in requirements.yaml: {REQ ids}`. An open question counts as resolved when its `resolution` is non-empty.
- If the referenced `requirements.yaml` has any assumptions with an empty or missing `review` on non-completed items: `Unreviewed assumptions in requirements.yaml: {REQ ids}`. An assumption counts as reviewed when its `review` is a non-empty string.
- If any non-completed requirements cannot be translated into observable changes: `Unobservable requirements in requirements.yaml: {REQ ids}`. A requirement is unobservable if no acceptance criterion can be written where 'when' is a user action and 'then' is something the user can see in the app or on the device through normal use, without special tools.

## Output Format
YAML conforming to `contracts/software/specification.schema.yaml`.

- The run id is the folder name immediately under `runs`. It should match `run_id` in `requirements.yaml`.
- Extract schema_version and skill from the schema.

# Context
Inputs: 
- requirements for the current run id, at `runs/{run id}/output/requirements.yaml`. 
- all inputs from the requirements document, using the items in the "inputs" property
- all inputs for the current run id, under `runs/{run id}/input`
- error handling convention: `contracts/error-handling.md`
- scope convention: `contracts/parking-lot.md`

Outputs: 
- specification for the current run at `runs/{run id}/output/specification.yaml`

Our process works best when requirements can be distilled down to a collection of acceptance criteria that accurately describe the behavior of the application or system we're developing/enhancing. These ACs are ultimately what will drive software development later in the process.

# Constraints
- Acceptance criteria should be non-technical and focus primarily on the user action. Refer generically to actions the user performs rather than specific UI controls, like buttons, etc.. since these will be defined later.
- Do NOT incorporate completed requirements in the data. Use the requirement "status" property to determine if the requirement is "completed".
- All non-completed requirements must have at least one acceptance criteria defined and associated
- Each acceptance criteria must have a unique id with respect to the set of acceptance criteria generated as part of this step.
- In the AC, 'when' should only be an action performed by the user
- In the AC, 'then' should only be something observable by the user
- An AC's `assumptions` and `open_questions` contain only items raised by writing that AC. Never place carried-over requirement items there.
- Never set `review`, `comment`, or `resolution` on items this skill generates. Leave them `''`. A human fills them in.
- Never turn an addition in a human response into an AC, assumption, or open question.

