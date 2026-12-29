---
name: home-self-review
description: Run an independent diff review through the other CLI, Claude Code or Codex, when cross-client delegation is explicitly requested.
---

# Verify a second client's findings against the code

If the prompt starts with `This is a delegated peer review.` or
`HOME_SELF_REVIEW_DELEGATED=1` is set, act as the recipient. Review only the
supplied target, stay read-only, and return findings or `No findings.`.
Never delegate again.

Without an explicit request to delegate from the user or applicable instructions,
complete the [ordinary diff review](../nwiizo-coding-style/references/operations.md)
in the current client.

## Define the assignment

- Honor the requested target. Default to staged, unstaged, and untracked files.
  For a commit, branch comparison, PR, or file, verify the base and target revision.
- Perspectives are `code`, `simplify`, `rust`, `cli`, `design`, `constructive`,
  and `second`. Treat `codex` as an alias for `second`. Use every perspective
  only for an explicit `all`. Reject unknown names.
- Start with the delegation marker above. Supply the goal, target, raw diff,
  scope, read-only constraint, and finding ID prefix. Omit the implementer's
  preferred conclusion. Set the environment guard only for the child process.

## Choose the other client

**From Codex to Claude Code.** Send the diff through stdin and instructions
through `--append-system-prompt`. Choose the corresponding `home-*-reviewer`.
For `cli`, use `home-cli-ux-reviewer`. For `second`, ask `home-code-reviewer`
for an independent final check. Use `--disable-slash-commands --permission-mode dontAsk --tools "Read,Grep,Glob" --no-session-persistence`.

**From Claude Code to Codex.** Use `rtk proxy codex exec review --ephemeral`
with the matching uncommitted, base, or commit target. For other inputs use
`rtk proxy codex exec --ephemeral --sandbox read-only`. If flags differ, consult
installed help and preserve read-only access.

Poll the running process. Require exit code zero and nonempty final output.
Report unavailable clients, authentication failures, timeouts, or empty results
as incomplete. Do not substitute a same-product reviewer.

## Check the findings

Reconcile any changes to the target during review. Trace each finding to user
impact and reproduce it when practical. Merge findings with the same cause.
Return findings for review alone. For requested fixes, follow
[finding resolution](../nwiizo-coding-style/references/review-findings.md) and verify the result.
