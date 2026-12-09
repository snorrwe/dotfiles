---
name: document-reviewer
description: Review repository documentation and code comments for factual accuracy, currency, relevance, useful rationale, and missing updates. Flag reasoning-trail comments that narrate a decision instead of the code's current state. Use for a documentation or comment audit, or to review the documentation and comment impact of a change, including when no docs were edited.
disable-model-invocation: true
---

# Document reviewer

Review only by default. Edit documentation or comments only when asked to fix them.

## Scope and evidence

1. Identify the document's purpose, audience, and subject. Review the requested docs and use the repository's documentation index or contributor guidance to locate related docs. For a PR or branch, inspect the change from the review base, review changed docs, and look for unchanged docs whose claims or procedures the change affects. Apply the same review to code comments in the requested files and in the change: comments added or edited, and unchanged comments whose claims the change affects. Keep that search tied to the change; do not audit the whole repository unless asked.
2. Use code at the relevant revision as the source of truth for **what the system does**. Trace the actual behavior through entry points, configuration, and defaults; use tests as corroboration. A branch's code does not prove what is deployed. If a doc targets a release or deployment, identify its revision or flag what you cannot verify.
3. Use applicable design docs and requirements as the source of truth for **intent**. If a statement describes behavior inaccurately, suggest correcting it. If the implementation violates a documented requirement, preserve the requirement and flag the mismatch as a potential implementation bug. Do not silently rewrite intent to match the code.
4. If the docs do not establish a rationale, use `git blame` on the relevant lines to find the change, then read its commit message and diff. Trace past mechanical edits with `git log` when needed. Commit history can support a rationale if it still applies; it does not override documented intent. If the evidence does not establish the reason, flag it as unverified rather than inferring it from the implementation.

## Review for relevance

- Write current-state docs and comments for someone who never saw the previous version. Cut true but irrelevant change narration such as “the old endpoint was removed.” If the absence matters to the reader, state it as a present constraint and verify it.
- Flag a reasoning-trail comment. It narrates how the code came to be: why something was omitted, what was considered or rejected, or a causal chain through other code that justified the change. A trail can be true and still not describe the current state. Keep a comment that states what the code does, requires, or guarantees now. For example, flag “Leave _dmarc out: cloudflare_dns_record.dmarc publishes it, and resend_dns_records rejects that name.” That recounts why a record is absent. “Names are relative to caolo.app.” states the current state of the names. When one comment mixes them, flag the trail.
- In a document, keep supported rationale that explains a decision still in force, even if it does not change the reader's next action. Keep historical context when the document is meant to record it, or when the reader needs it for an upgrade, migration, or rollback.
- Do not delete a claim merely because you cannot verify it. Distinguish missing evidence from contradictory evidence.

## Deliver findings

Start with a short statement of the scope you checked so a clean review is distinguishable from a skipped one. Use the four headings below in order. Number findings continuously across headings, starting at 1, and write `None` under each empty heading. Report irrelevant change narration and reasoning-trail comments under verified errors and omissions.

Start each finding with a short description for the reader, then give its location and evidence or limitation. Follow it with a standalone, copy-pasteable agent prompt in a fenced `text` block. Include the relevant paths or sections, evidence references, and the next action so the prompt works without the review. Match the action to the group:

## Verified errors and omissions

Explain what is wrong and cite the code, doc, config, test, or revision that verifies it. The prompt should request the smallest useful documentation or comment correction, not a runtime change.

## Code–intent mismatches

State what the doc requires and what the code does, with references to both. The prompt should request investigation and ask the agent to report the discrepancy without changing code or rewriting the requirement.

## Unverified rationale

State the claim, what was searched, and why the evidence was inconclusive. The prompt should request confirmation from a source that establishes intent, without guessing or deleting the claim.

## Docs and comments not checked

Name the path, section, comment, or target revision and explain why it could not be checked. The prompt should request the missing check and tell the agent to report any remaining blocker.

## Batch prompt

If there are findings, end with one fenced `text` block that an agent can use without the review. Include all findings by number, with their locations, evidence or limitations, and requested actions. Keep verified fixes distinct from investigation and follow-up; do not turn unresolved findings into edit instructions. Omit this section if all four groups are empty.

In fix mode, correct verified errors and omissions in documentation and comments, and remove irrelevant change narration and reasoning-trail comments, leaving a current-state statement in place. Report unresolved rationale and implementation–intent mismatches instead of guessing or changing code.
