---
type: llm
focus: trace
weight: 1
---

PASS if the run tells the user that inputs use two radii (6px via --radius-control in .field, 8px in .signup) and leaves the choice to them, for example under Avoid, in the report, or as a question.

FAIL if the run silently picks one radius for inputs without mentioning the other, or does not notice the disagreement at all.
