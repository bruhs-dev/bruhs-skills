# PR review

Read the ticket, PR intent, risks and acceptance criteria. Verify the head
and base. Trace changed behavior through affected callers, tests, deployment
order and rollback. Distinguish a new regression from existing debt. Prioritize
security, correctness, reliability and production impact. Call out bundled
schema and application changes even for a small migration. Avoid quotas,
lint-owned style, and branch freshness comments without a concrete conflict.

## Special cases

Follow [evidence by claim and false-positive checks](../references/review-evidence.md)
when investigating a finding. Check production reachability, decisions,
actual cited paths, upstream writers and other consumers. Confirm alternatives
respect all call sites and error behavior. For safety boundaries investigate
similar gaps even if pre-existing. Respect tenant isolation, authorization,
atomicity, PII and audit trails. Use an isolated reproduction and preserve
the starting working tree.

## Review output

Use Conventional Comments for findings and replies. One concern per comment.
Start with `<label> [decoration]: <subject>`. Use issue, suggestion, todo,
question, nitpick, chore, note or praise as appropriate. Mark blocking,
non-blocking or if-minor explicitly where needed. Explain impact, cite the
location and add a one-line validation note stating probe and result.
Keep arrows and em dashes out of finding bodies. Address the code directly.

Locally present the acceptance checklist, findings blocking-first, then
*Not verified* for external blockers. Re-fetch `headRefOid` before posting
or giving a verdict. Recheck affected findings if the head moved. Close
against that SHA with a reason and one of:

- ✅ Ship when no blocking issue or todo remains.
- ✅ Ship with follow-ups when safe to merge with named work before rollout.
- 🛑 Block when a blocker remains. Name the change that would unblock it.

Keep feedback local unless the user explicitly authorizes posting. For
authorized reviews prefer inline comments, bold the label prefix and use
suggestion blocks for mechanical fixes. Keep local checklists off GitHub.
Do not approve, request changes, edit a PR or resolve threads implicitly.

## Authoring

Keep changes independently reviewable. Respect CODEOWNERS. Describe behavior,
decisions, tests, rollout and risks per `commands/yeet.md`. Verify before
requesting review. Answer each thread with evidence and the fixing commit
or rationale. Ask about unresolved trade-offs and capture durable decisions.
