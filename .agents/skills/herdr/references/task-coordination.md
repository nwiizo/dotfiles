# Coordinate Authorized Tasks Through Verifiable Results

Read for a user-authorized Herdr team. This guide does not grant delegation or
select another client/model. Reuse `home-development-harness` conditions and
progress records outside Git; do not add a planning file or transcript to every
project just to coordinate terminals.

## Bind an Assignment to Its Result

Keep a compact record for each task and attempt before prompting its worker:

| Field | What to retain |
|---|---|
| Identity | Run/task/attempt ID, machine/session, live worker name, pane and client session ID |
| Input | Goal, source revision or current diff, necessary dependency artifacts and their verified revision |
| Ownership | Owned paths, exclusions, writable checkout/worktree and branch; shared files with a single writer |
| Authority | Permitted operations, unchanged execution permissions and client/model preferences |
| Completion | Observable acceptance criteria, required checks, expected result/artifact and next consumer |
| Delivery | Last prompt, whether submission/activity was observed, pending response or unresolved timeout |

Put the task/attempt ID in the prompt and request it in the final response,
along with changed paths, checked revision/diff, verification results, unresolved
work, and any artifact paths. Send only the needed task slice and dependency
paths, rather than the whole conversation or other agents' logs.

Reconcile a settled worker's response against that ID and source before calling
the assignment complete. A matching ID is a correlation aid, not proof of
correctness: inspect the result and checks. An unrelated previous completion
or a successfully submitted prompt does not satisfy the new task. For uncertain
delivery, follow [operation contracts](operations.md) before resending.

## Keep Concurrent Writes Separate

Parallelize only independent, authorized assignments. If tasks need to write the
same files, serialize them or use separate branches/worktrees and plan their
integration. Pay attention to shared lockfiles, manifests, generated files,
formatters, migrations, and Git index operations, even when modules differ.
Tell each worker it shares the repository with others and must preserve their
edits; a path assignment does not itself prevent conflicting writes.

When isolation is needed, inspect existing worktrees first and reuse a suitable
one. Otherwise Herdr can create/open a worktree in the current session:

```sh
rtk proxy herdr worktree create --workspace <repo-workspace-id> --branch <task-branch> --no-focus
```

Inspect installed help, verify the source/base and intended new or existing
branch, and use returned IDs and paths. The command creates a Git worktree and
its workspace; do not also create a duplicate workspace or worktree. Retain the
same machine selector throughout. Do not add `--trust-repository` as a routine
retry. Read-only reviews may use a captured diff at a known revision without
creating another checkout.

## Verify Dependencies and Integration

Start a dependent task only when its required upstream result is inspected and
complete. Distinguish code written, checks passed, review pending, and published;
a worker's terminal state is none of those by itself. Capture needed output
before closing an owned worker pane, and keep unresolved work recoverable.

Assign one owner to integrate changes. Inspect each diff and preserve user work;
do not infer permission to commit, cherry-pick, push, or merge from the existence
of a worktree. Resolve overlapping changes deliberately, then verify affected
behavior on the integrated tree. Separate worktrees prevent checkout collisions,
but do not establish that their combined behavior is correct.

Reuse a passing check only while its relevant inputs remain unchanged. Worker
results for an earlier tree are evidence to inspect, not a substitute for
required checks after integration. Record the final revision/diff and any
unchecked behavior before reporting completion or the 85% context handoff.

Sources reviewed 2026-11-07:
[official Herdr automation](https://github.com/herdrdev/herdr/blob/master/docs/versions/0.9.5/website/src/content/docs/agent-automation.mdx)
and [community orchestrator skill](https://github.com/HarshaLakkaraju/herdr-orchestrator-skill/blob/3decf383f085c657c5cba7c2de4f9a45d5ec0c3a/SKILL.md).
This adapts targeted assignments, dependency artifacts and captured results;
client routing, automatic approvals, and mandatory reviewer/test-agent waves
remain governed by this environment's existing instructions.
