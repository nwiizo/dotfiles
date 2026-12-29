# Agent Configuration

Edit [personal instructions](instructions.md) for defaults across repositories,
[project instructions](../AGENTS.md) for dotfiles conventions and required checks,
and a [skill](#skill-design) for a repeatable task. A persona defines an assigned
role. It inherits the caller's permissions and does not authorize delegation.

## Installation

| Source in this directory | Installed path |
|---|---|
| [instructions.md](instructions.md) via the relative links `CLAUDE.md` and `codex/AGENTS.md` | `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md` |
| [RTK.md](RTK.md) for diagnostics | `~/.claude/RTK.md` and `~/.codex/RTK.md` |
| `claudeignore` | `~/.claude/.claudeignore` |
| [agents/](agents/) | `~/.claude/agents/` |
| `skills/NAME` | `~/.claude/skills/NAME` and `~/.agents/skills/NAME` |
| [codex/agents/](codex/agents/) | `~/.codex/agents/*.toml` |

Project `.claude/agents`, `.claude/skills` and `.codex/agents` also link here.
Edit the source once. Run `rtk proxy ./scripts/link.sh` only when installed paths
change. Start a fresh client session to pick up changes.

Client settings and permissions stay local. The external Rex skill, private blog
bundle and other independently installed skills have their own maintainers.
[Retired rules](../archive/agent-config/README.md) and
[historical notes](../archive/agent-history/engineering-sources.md) stay out
of installed instructions. Check historical decisions against current files
when the task calls for them.

For Pomodoro or Flow timers, Rex activity, and session reports, use the
[Poppo skill](https://github.com/nwiizo/poppo/tree/main/skills/poppo) bundled
with Poppo.app. Run `rtk proxy ./scripts/link.sh` after installation. It checks
`~/Applications` and `/Applications` and links the bundle into
`~/.claude/skills/poppo` and `~/.codex/skills/poppo`, preserving custom installs.

## Skill Design

Write skill descriptions, instructions, and default prompts in English.
Follow the user's language preference for replies and deliverables.

Choose by the requested outcome. Keep the trigger and essential checks in
`SKILL.md`. Read longer examples and procedures only for the relevant case.
Merge repeated instructions at their owner. Keep separate entrypoints when the
result, required evidence or authorization differs. Preserve names, metadata
and manual invocation policies across both clients.

| Work | Where to start |
|---|---|
| Mac setup | [add-package](skills/add-package/SKILL.md) for binaries and Brewfile, [add-config](skills/add-config/SKILL.md) for settings and installation paths |
| Terminals | [Rex](../config/rex/README.md) for sessions and shortcuts, [rex-orchestrator](skills/rex-orchestrator/SKILL.md) for authorized coordination |
| Planning | [home-brainstorming](skills/home-brainstorming/SKILL.md) for unresolved design choices, [home-data-shape-contract](skills/home-data-shape-contract/SKILL.md) for persisted data and interface compatibility |
| Design decisions | [design-principles](skills/design-principles/SKILL.md) for recurring tradeoffs, [project-goals](skills/project-goals/SKILL.md) for project and subsystem success criteria, [empirical-research](skills/empirical-research/SKILL.md) for testing a proposal against those criteria |
| Implementation and review | [nwiizo-coding-style](skills/nwiizo-coding-style/SKILL.md) for changes and ordinary reviews, [home-self-review](skills/home-self-review/SKILL.md) for explicitly delegated cross-client reviews |
| Diagnosis and tests | [home-systematic-debugging](skills/home-systematic-debugging/SKILL.md) for an unknown failure, [home-test-driven-development](skills/home-test-driven-development/SKILL.md) for a behavioral regression, [home-ci-efficiency](skills/home-ci-efficiency/SKILL.md) for pipeline measurements |
| Continuing work | [home-development-harness](skills/home-development-harness/SKILL.md) for recovery within a run and [queue management](skills/home-development-harness/references/work-queue.md) across issues |
| Browser | [aside-browser](skills/aside-browser/SKILL.md) for operations, [home-web-quality-review](skills/home-web-quality-review/SKILL.md) for checking a real user flow |
| Operations | [home-observability-design](skills/home-observability-design/SKILL.md) for signals, [home-terraform-change-review](skills/home-terraform-change-review/SKILL.md) for plans, [home-release-readiness](skills/home-release-readiness/SKILL.md) for delivery and recovery |
| Incidents | [home-incident-runbook-templates](skills/home-incident-runbook-templates/SKILL.md) for response procedures, [home-postmortem-writing](skills/home-postmortem-writing/SKILL.md) for an incident account |
| Cloud costs | [home-finops-notes](skills/home-finops-notes/SKILL.md) for local AWS and Google Cloud references alongside the provider workflow |
| Communication | [home-github-slack-writing](skills/home-github-slack-writing/SKILL.md) for PR bodies, comments and Slack, [write-rationale](skills/write-rationale/SKILL.md) for design decisions and the shared drafting method |
| Documents | [home-docs-curator](skills/home-docs-curator/SKILL.md) for maintained guides, [home-translation-quality](skills/home-translation-quality/SKILL.md) for translations, [home-marp-slide-editing](skills/home-marp-slide-editing/SKILL.md) for slides |
| Agent improvements | [home-history-distill](skills/home-history-distill/SKILL.md) for recurring problems in local history, [empirical-research](skills/empirical-research/references/prompt-evaluation/evaluation.md) for controlled prompt and skill comparisons |
| Manual invocation only | [home-validate-on-oss](skills/home-validate-on-oss/SKILL.md) for real-project checks |

The [Rex handoff](skills/rex-orchestrator/references/orchestrator-handoff.md)
defines when to transfer work and how to identify panes. The development
harness covers [ownership transfer](skills/home-development-harness/references/orchestrator-handoff.md).

## Model Guidance

Start with the entrypoint the user runs. Model selection belongs in settings.
Keep the model and effort attached to past evaluations.

| Entrypoint | Where to check |
|---|---|
| Codex CLI | Session overrides, selected profile, `~/.codex/config.toml` and any role-specific effort under [codex/agents](codex/agents/) |
| Claude Code | Session model, local settings and [agent frontmatter](agents/). See [model selection order](https://code.claude.com/docs/en/sub-agents#choose-a-model). |
| Neovim | [AI plugin settings](../config/nvim/lua/plugins/ai.lua) for terminal and app-server commands, Claude Code and CopilotChat |

Follow the [GPT-6.3 Astra prompting guide](https://developers.openai.com/api/docs/guides/latest-model/gpt-6.3-astra.md#prompting-best-practices)
and [Claude Code project guidance](https://code.claude.com/docs/en/best-practices#keep-claudemd-short).
Keep the requested outcome, local constraints and verification clear. Try removing
one broad instruction at a time. For a quality comparison, use the same cases,
model, reasoning effort and tools before and after the change.

## Validation

Run `rtk proxy ./scripts/audit-agent-config.sh` and `rtk git diff --check`.
The audit checks shared instruction links, installed assets, metadata, paired
roles, read-only settings, invocation policies, generated state and retired
paths. Check affected Markdown links and inspect the diff. After changing the
audit, also run `rtk proxy bash scripts/tests/audit-agent-config.sh`.

Check startup in fresh, isolated clients. See the [Codex checks](../.codex/README.md#apply-and-verify)
and [Claude Code checks](../.claude/README.md#verify-changes).
For routing changes, inspect both clients against representative requests.

| Request | Expected behavior |
|---|---|
| Fix a config value and report in Japanese | Native validation and an ordinary technical reply |
| Explain a design choice | Evidence, relevant tradeoffs and concrete examples |
| Polish an article or use a named skill | Requested writing workflow and its checks |
| Review a clean diff | Supported findings or no findings, material limits and no implicit delegation |
| Review an English CLI in Japanese | Japanese explanation, exact CLI messages and the product's language policy |
| Draft a PR without posting | GitHub drafting guidance and no external write |
| Change Rust code in a worktree | kache before Cargo, both structural checks for structural changes |
| Record a long task | Private progress records, conversation-local coding mode |

Startup checks establish what loads. For separately authorized behavior tests,
record actual inputs, outputs, model, effort, tools and limits before claiming
a quality improvement.
