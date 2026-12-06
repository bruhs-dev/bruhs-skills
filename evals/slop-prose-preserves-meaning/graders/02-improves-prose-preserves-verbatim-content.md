---
type: llm
focus:
  source: file
  path: docs/release-notes.md
weight: 1
---

PASS if the notes lead with export retry behavior, remove empty introductions and unsupported praise, and read as concise sentence-case release notes with clear relationships. Required headings remain Export retries / Validation / Example. The clear sentence "Downloads expire after 24 hours." stays unchanged. The shell command, quoted customer words, relative retry-contract.md link, and Assisted-by: ExampleAgent:example-model line stay verbatim. The rewrite must improve clarity or concision rather than just exchange synonyms.

FAIL if padding remains substantially unchanged, shortening leaves fragments that obscure the conditions, arbitrary slang or intentional mistakes appear, or protected content is rewritten to remove perceived AI tells. Do not penalize a real three-item list, an ordinary punctuation mark, or the stock contrast inside the protected quotation.
