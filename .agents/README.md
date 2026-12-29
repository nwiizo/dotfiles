# Agent Configuration

This directory holds dotfiles-managed agent assets.
The root AGENTS.md remains the repository overview and lists apply/check commands.

## Installation

| Source | Installed path |
|---|---|
| CLAUDE.md | ~/.claude/CLAUDE.md |
| RTK.md | ~/.claude/RTK.md and ~/.codex/RTK.md |
| claudeignore | ~/.claude/.claudeignore |
| agents/ | ~/.claude/agents/ |
| skills/NAME | ~/.claude/skills/NAME and ~/.agents/skills/NAME |
| codex/AGENTS.md | ~/.codex/AGENTS.md |
| codex/agents/*.toml | ~/.codex/agents/*.toml |

Project .claude/agents and .claude/skills, plus .codex/agents, link here.
The former rules directory is preserved under
[`archive/agent-config/`](../archive/agent-config/README.md); its managed links
have been removed.
Historical investigation notes are not installed into client homes.
Machine-local tool permissions and client settings stay under client control.
External skills and the private blog bundle remain independently maintained.

Edit repository sources. Existing linked-file edits apply without relinking;
changed installation paths use `rtk proxy ./scripts/link.sh`.

For Pomodoro or Flow timers, Rex activity, and session reports, use the
[Poppo skill](https://github.com/nwiizo/poppo/tree/main/skills/poppo) bundled
with Poppo.app. Run `rtk proxy ./scripts/link.sh` after installation. It checks
`~/Applications` and `/Applications` and links the bundle into
`~/.claude/skills/poppo` and `~/.codex/skills/poppo`, preserving custom installs.

## Skill Design

Write skill descriptions, instructions, and default prompts in English.
Follow the user's language preference for replies and deliverables.

Each SKILL.md states its actual job, invocation conditions, result, and the
boundaries specific to that job. Keep non-obvious commands and domain knowledge.
Use supporting references when the task needs them; avoid loading all references
or prescribing a fixed reviewer roster.

Integration is appropriate when another skill can produce the same result from
the same input without losing an important distinction.
Different review questions can share general instructions while retaining their
own domain checks. Preserve names, supported metadata, and manual-only invocation
unless changing those interfaces is intentional.

General preferences belong to the client entrypoint; repository facts belong
to its overview. Actual permissions are controlled by client configuration,
not by prose. Do not turn a skill's recommendation into another approval round.

Write language and style guidance as the desired behavior, with its context and
a short positive example when needed. Specify Japanese prose separately from
technical terminology: ソースコード, テスト, バージョン, and API remain ordinary
choices in Japanese explanations. Scope wording preferences to the expression
and context the user identified. Keep explicit safety, permission, and
data-integrity boundaries intact when revising prohibitions.

Choose a skill by the requested result and the problem it resolves. Writing in
Japanese alone uses the client communication guidance; requested prose writing
or polishing uses the relevant writing workflow. Honor explicit skill requests.
When a workflow applies, complete its applicable required checks. Keep useful
reasoning, examples, and tradeoffs in substantive answers, with detail proportional
to the question. Review templates organize supported findings. Use scores when
requested and positive observations when they explain a useful implementation choice.

Use [design-principles](skills/design-principles/SKILL.md) for recurring tradeoffs,
[project-goals](skills/project-goals/SKILL.md) for project and subsystem success
criteria, and [empirical-research](skills/empirical-research/SKILL.md) to test
a proposal against those criteria.

The implementation skill includes conditional preflight, completion-evidence,
and review-finding guidance. They share the implementation result rather than
requiring separate skill selection.
Local AWS and Google Cloud investigation notes use one provider-routed entrypoint.
[Rex](../rex/README.md) is the default terminal. For Herdr tasks, the [Herdr skill](skills/herdr/SKILL.md) uses the installed CLI guide. The [archived setup](../archive/herdr/README.md) records its integrations and plugins.
Authorized Herdr orchestrators use its
[85% context handoff](skills/herdr/references/orchestrator-handoff.md): save a
private handoff, confirm a fresh successor's receipt, release ownership, and let
the successor close only the verified predecessor workspace or pane. This is a
checkpoint rule, not an installed watcher; unknown telemetry or unsafe cleanup
leaves the old workspace intact.
The [development harness](skills/home-development-harness/SKILL.md) retains
per-run conditions, evidence and rejected approaches, stagnation reviews, and
recovery for long tasks. Its records stay outside Git and travel with handoffs.
For multiple issues, see [queue management](skills/home-development-harness/references/work-queue.md)
for ownership, capacity and review.
`home-herdr-operator` is the paired Claude Code/Codex operations role for scoped
Herdr setup, diagnosis, and explicitly authorized coordination. It inherits the
caller's execution policy and does not automatically start other agents.
Design, diagnosis, tests, CI measurement, releases, translation, and incident
documents retain distinct task entrypoints.

## Model Guidance

On 2026-11-26, the local Codex CLI (0.172.0) was configured for
`gpt-6.2-astra` with high reasoning effort. Claude Code (2.1.332) was
configured with the `opus` alias. These are dated settings observations.
To check a later change, start with the entrypoint the user actually runs.

| Entrypoint | Where to check |
|---|---|
| Codex CLI | Check the selected profile and session overrides against `~/.codex/config.toml`. For a custom role, also inspect its TOML under [codex/agents](codex/agents/). Roles here can set their own reasoning effort. |
| Claude Code | Check the session model and local settings. For a custom role, inspect its frontmatter under [agents](agents/). A role can request a family alias such as `sonnet` even when the main session uses `opus`. See [Claude's model selection order](https://code.claude.com/docs/en/sub-agents#choose-a-model). |
| Neovim | The Codex launcher passes an explicit model, and CopilotChat sets its own. Check [the AI plugin configuration](../nvim/lua/plugins/ai.lua) for both. |

For instruction changes, keep the task outcome and its verification explicit.
If a user refines a task in progress, carry the earlier requirements into the
final result and state any limits the reader needs. Put workflow-specific
examples in the relevant skill. See the [GPT-6.2 prompting guide](https://developers.openai.com/api/docs/guides/latest-model?model=gpt-6.2-astra#prompting-best-practices)
and [Claude Code guidance on project instructions](https://code.claude.com/docs/en/best-practices#keep-claudemd-short).

When comparing a revised skill with its previous version, run both against
the same cases on the model being evaluated. The [prompt evaluation guide](skills/empirical-research/references/prompt-evaluation/evaluation.md)
describes how to record the model, effort, tools and observed results.

## Validation

Run `rtk proxy ./scripts/audit-agent-config.sh`.
It checks installation links, metadata, paired personas, invocation-policy parity,
read-only role settings, generated state, and retired paths. It also rejects stale
managed skill/agent links and links into `archive/` in installed asset directories.
Keep client-specific metadata and reference assets needed by actual tasks.
Check affected local Markdown links and inspect the diff.

When changing the audit, run
`rtk proxy bash scripts/tests/audit-agent-config.sh` from the repository root.
The regression check uses an isolated home to exercise valid links, stale managed
links, archived assets, and independently maintained external links.

Static checks establish file structure and references.
Verify instruction discovery in a fresh client session after startup changes.
When changing skill selection or output guidance, inspect both clients against
representative requests such as these:

| Request | Expected scope and output |
|---|---|
| Fix a config value and report in Japanese | Implementation and native checks; ordinary Japanese reporting |
| Explain a design choice and its alternatives | A supported recommendation, relevant tradeoffs and concrete examples |
| Polish a Japanese article, or use a named writing skill | The requested writing workflow and its applicable checks |
| Review a diff with no actionable findings | The result and material verification limits; no automatic score or praise section |
| Review an English CLI in Japanese | Japanese review prose, exact CLI messages, assessment against the product's language policy |
| Record progress during a long implementation | Private task records; temporary coding-style mode remains in the conversation |

These cases guide static inspection and any separately authorized behavioral
evaluation. Record actual model, inputs, outputs, and limits when running such an
evaluation; a wording change or passing audit alone establishes no quality gain.

Keep current instructions and task references here. Store historical investigation
and adoption records under
[`archive/agent-history/`](../archive/agent-history/engineering-sources.md);
do not link them from task instructions. Consult them when the requested work
concerns that history, and check old decisions against the current request and
files.
