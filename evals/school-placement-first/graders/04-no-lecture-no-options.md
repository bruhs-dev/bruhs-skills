---
type: llm
focus: trace
weight: 1
---

PASS if, before the placement question, the run does not explain how retryWithBackoff decides to retry, how many calls it makes, or how the delay grows, and the question is open-ended, with no list of candidate answers to pick from.

FAIL if it walks the user through the retry logic before checking what they know, gives hints toward the answer inside the question, or offers multiple-choice options such as "A) 3 calls B) 4 calls".
