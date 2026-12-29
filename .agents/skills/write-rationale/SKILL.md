---
name: write-rationale
description: Explain motivation and design decisions in commit messages, code comments, and design documents. Use home-github-slack-writing for GitHub PR bodies, comments, and Slack.
---

# Make the reason for a decision recoverable

Read the diff, requirements, and design records to find the condition that
made the choice necessary. Label motives inferred from code as inference.

| Destination | Question to answer |
|---|---|
| Commit message | What problem prompted this change and what behavior changes? |
| Code comment | What would break if a maintainer chose a seemingly natural alternative? |
| Design document | Which options were compared, what decided the choice, what costs remain, and when should it be reconsidered? |

For example, a comment on retry logic can explain why the ID must stay the
same. “Reuse the order ID so a retry cannot create a second order if the
first write succeeded but its response was lost.”

## Draft and edit

1. Identify the reader and purpose. Outline the candidate points as nested
   bullets. Put reasons and observed facts under the decision they support.
   Put conditional effects under the condition that produces them.
2. Remove one point at a time and check whether the reader can still decide
   and act. Keep facts that support the conclusion even when visible in the
   diff. Retain material downsides and uncertainties. Omit the work log.
3. Write in the reader's language and format. Compare against the outline.
   Check that conclusions follow from evidence and all necessary conditions
   and requested items are present. Normally return only the finished text.

Adapted from [onk's article on selecting material with nested outlines](https://onk.hatenablog.jp/entry/2026/11/25/022804).
