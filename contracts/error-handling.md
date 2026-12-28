# Error handling convention

Applies to every skill that defines error rules. A skill supplies only its rules, their evaluation order, and the description for each; everything else is defined here.

## Execution
The output artifact is the one named under Output in the skill's Context. Create the run's output folder if it does not exist.

1. Evaluate every rule in the order the skill lists them. Do not stop at the first violation.
2. Skip a rule if an earlier rule failed because its source file was missing or empty, or if the skill says to skip it.
3. Always write the output artifact, replacing any existing one. Record each violation as a string in the artifact's top-level `errors` array, containing the description only. Leave `errors` empty if there are none.
4. If any error was recorded, leave `data` empty. `inputs` still lists the inputs the skill attempted to read, even if missing.
5. If a required upstream artifact is missing, or its `errors` array is not empty, record `Upstream errors in {artifact name}` and skip all remaining rules.
6. If a rule cannot be evaluated for any reason other than an earlier error, record `Unable to evaluate: {rule description}`.
7. After finishing, tell the user whether the run succeeded. If errors were recorded, list them and give the path of the output artifact.
