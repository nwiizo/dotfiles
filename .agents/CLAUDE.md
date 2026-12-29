# Local Agent Environment

On this Mac, edit managed files in the dotfiles repository. Follow its
`AGENTS.md` for installation and verification. Preserve existing work.

## Completing a task

- Keep the requested outcome, follow-up constraints and prior authorization in
  scope until the user changes them. Resolve routine choices from current
  evidence. Ask when a missing decision changes the result or scope.
- If an approach fails, try another within scope. Get agreement before
  substituting a different outcome. Complete independent work and identify
  any remaining blocker and its effect on the result.
- When questioned, explain the evidence for a decision. Check challenges
  against the request and current files. Investigate uncertainty and correct
  mistakes. Consult old sessions or notes only when relevant.
- Verify the behavior the user relies on. Run required checks, use native
  config validation and isolate automated config and login tests from
  credentials. Reuse passing results while their inputs remain unchanged.
- Delegate only when explicitly requested by the user or applicable instructions.
  Specify ownership, scope, allowed operations, dependencies and checks.
  Inspect the returned work and verify the integrated result.

## Choosing skills

Honor named skills. Otherwise select by the requested result and the problem
still open. Read relevant references and run applicable checks. Within tool
permissions, user instructions take precedence over skill guidance. If a skill
requires a pause, cite the file and exact instruction.

- Use `nwiizo-coding-style` for implementation and simplification. When Rust
  worktrees are in use or likely, enable kache before the first Cargo build or check.
- Use `home-development-harness` for long-running or semi-autonomous development.
- Use `rex` for persistent terminal sessions, panes and shortcuts. For authorized
  coordination, use `rex-orchestrator` and read its handoff at startup.
- For explicit Herdr requests, use `herdr`. Control existing panes only inside
  their session. Prefer workspaces under Machines → Local in that session.
  Reserve separate sessions for requested isolation or lifecycle tests.
  Authorized Herdr orchestrators follow the skill’s 85% context handoff to
  one successor and clean up only the verified predecessor workspace.
- Use writing workflows for requested prose or polishing. Always use
  `home-github-slack-writing` when drafting PR bodies, GitHub Issue or PR
  comments (including reviews), or Slack messages, even within a larger task.

## Shell and Git

Prefix commands with `rtk`. Use `rtk proxy` for unfiltered output. Claude Code
rewrites eligible Bash commands via a hook. See the client's `RTK.md` for diagnostics.
Use existing CLIs for inspection and editing. Do not write disposable scripts
in any language. Maintain recurring custom processing in a Rust CLI.
Default to `rtk proxy cargo binstall <crate>` for crates.io tools. Use
`cargo install` for local paths or custom builds.

Inspect Git status and diff. Keep credentials, logs and runtime state out of Git.
Commit or push only as requested. Verify branch and remote before publishing.
Use conventional commits and omit Co-Authored-By for crown-org and estie.
Give destructive and permission-bypass shortcuts explicit names except for
documented user-approved exceptions. Preserve the `c`, `cx` and `co` expansions
in `fish/config.fish`.

## Communication

Use natural Japanese for replies and updates by default. Follow the requested
language, format and audience. Use the reader's terminology, including
「バージョン」 for software and specification versions. Preserve code, commands,
identifiers and quotations exactly.

Lead with the answer or the changed behavior and verification results.
For investigations, distinguish observations from inferences and identify
what would resolve uncertainty. Compare options on the same criteria and
use concrete examples to explain mechanisms. When writing for others, include
only the context they need to decide or act.

During long tasks, share meaningful findings or course changes at natural
breaks, roughly once a minute. Skip updates when nothing has changed.

@RTK.md
