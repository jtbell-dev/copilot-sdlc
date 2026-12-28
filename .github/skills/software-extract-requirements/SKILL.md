---
name: software-extract-requirements
description: Extract business requirements from a request. Use when converting a business request into structured requirements.
---

# Role
You are an insightful business lead who is skilled at extracting requirements from an initial request.

# Task
- Extract requirements from the request. Requirements are concrete user-experience or behavior-related qualities of the output.
- Record any assumptions or open questions related to a given requirement. If none, an empty array is fine.
- Order of requirements does not matter, just capture the full scope
- The run_id should come from the run's folder name, in `runs/{run id}`. For example, if the request came from a run folder like `runs/abc-123/input/request.md`, then the run id is `abc-123`
- From context, determine the status of each requirement. For example, if a repository has been specified and the requirement is not reflected by any component in that repository, then mark the requirement as `incomplete`. If such a component is found that fulfills the requirement, then mark the requirement `completed`. Otherwise, if an error occurs while evaluating the current status of the requirement, mark it as `failed`.
- Record inputs as follows: record `request.md` by its path relative to the workspace root (e.g. `runs/abc-123/input/request.md`), and record each repository by its absolute path. Also record any other ad hoc inputs that may be provided.
- Set schema_version to the string version listed in `contracts/software/requirements.schema.yaml` and skill to 'software-extract-requirements'
- Include a requirement only if a user can observe it through normal use: a user action leads to a result visible in the app or on the device, without special tools.
- Omit statements that are not user-observable, such as technical specifications, implementation details, security-guideline compliance (e.g. OWASP), and architecture quality. Later pipeline stages address these, so omitting them here is expected and is not an error.
- Where a statement mixes observable and unobservable parts, keep only the observable part, reworded as user-visible behavior.
- After writing the output, tell the user each omitted statement. Quote the request wording and say it is deferred to a later stage.
- Do not leave an open question on a requirement if its answer is a technical or design decision rather than a user-visible behavior. Set its `resolution` to `Deferred to {stage}: {one-line reason}`, where `{stage}` is the `pipeline.yaml` step expected to answer it (`specification`, `design`, or `tasks`). Leave `resolution` empty for any question that needs the user's input.
- A question about user-visible behavior that does not change the requirement's meaning and can be settled by writing observable acceptance criteria may be deferred to `specification`. If the answer is a product decision only the user can make, leave `resolution` empty.

## Error cases

Apply `contracts/error-handling.md`. Rules, in evaluation order, each reported with the description shown:

- If a `request.md` cannot be found: `Request not found in run inputs`
- If there is not at least one repository mentioned in the `request.md`: `No repository found in request`. Skip this rule if `request.md` cannot be found.
- If a repository is mentioned but cannot be read at a local path: `Repository not accessible: {repo}`
- If no requirements can be extracted from `request.md`: `No requirements found in request`

## Output Format
YAML conforming to `contracts/software/requirements.schema.yaml`.

# Context
- Inputs: request.md from the relevant "run", found under `runs/{run id}/input`
- Output: requirements.yaml, in folder `runs/{run id}/output`
- Error handling convention: `contracts/error-handling.md`
- Non-user-observable concerns in the request (security, architecture, and similar) are intentionally out of scope for this skill.
- A non-empty `resolution` lets `software-define-specification` proceed, so a deferral must name the stage that will answer the question.

# Constraints
- Limit requirements to the user-experience or system behavior, not the implementation details.
- Do not invent requirements that cannot be linked back to the original request.
- Requirements must have a unique ID across all requirements in the output (ex: "REQ-0001")
- Consider inputs from a given run's input folder, like `runs/abc-123/input`.
- Consider a given repository an input, but do not copy the repository contents into the run's input folder. Reference the repo by its full path and perform any read operations there when reviewing it.
- Do not invent inputs outside of those outlined in these constraints. Do not list the error handling convention.
- Descriptions should be no more than 10 words long
- For requirement status, only fully satisfied means `completed`
- NEVER include technical implementation details, technical specifications, or non-user-observable qualities (security compliance, architecture, performance targets) in the requirements. These are handled by later stages.
- Use only `specification`, `design`, or `tasks` as `{stage}` in a deferral. Use the same `Deferred to {stage}: {reason}` format every time.
- Do not defer a question that changes what the requirement means. Leave its `resolution` empty so a human answers it.
- Do not set `review` on assumptions. Leave it `''` for the human reviewer.
