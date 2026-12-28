# Parking lot convention

Applies to every skill that reads human-authored responses from an input artifact: `review`, `resolution`, `comment`, or any other human-filled field. It does not apply to `request.md`, which defines the baseline scope.

AI-proposed behavior may appear in artifacts for human confirmation. Behavior a human adds beyond what the AI asked is parked.

## Classifying a response
Compare the response with the item it answers (the assumption, open question, or acceptance criterion).

| Response | Treatment |
|---|---|
| Affirmative (yes, correct, true, keep) | Item accepted. |
| Negative (no, out of scope, drop) | Item rejected. Drop it and anything that depends only on it. Do not park it. |
| Answer to an open question: picks an option or supplies a value or detail for exactly what the question asked, whether behavioral or implementation | Question resolved. In scope in full, as canon. Later stages, notably design, may question or influence it. |
| Addition: any behavior, field, rule, or constraint beyond what the item or question asked for | Park it, even if the same response also affirms or answers. A replacement offered with a negative is an addition. |
| Commentary: rationale, process notes, who will verify | No action. |

If the sentiment cannot be determined, do not treat the item as accepted. Name it in the final message.

## Procedure
1. Leave the addition out of the output artifact, including its assumptions and open questions.
2. Append a row to `runs/{run id}/output/PARKING-LOT.md`, creating it with the header if missing. Never edit or delete existing rows.
3. Number rows `PL-0001` upward from the highest existing ID.
4. Skip a row if the same `Statement` and `Raised by` already exist (reruns).
5. Parked items are not errors and never block the next step.
6. After finishing, tell the user which items were parked.

## Format
| ID | Statement | Raised by | Related | Reason |
|---|---|---|---|---|
| PL-0001 | One sentence, phrased as a user request | human {field}: {artifact} {id} | {REQ/AC ids} | Quote of the response text |
