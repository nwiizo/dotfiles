---
name: home-docs-curator
description: Organize README, AGENTS.md, CLAUDE.md, and related guides so a new reader can find the maintained source, apply a change, and verify the result.
---

# Help a reader complete the task

Follow the reader's entry point to the source, generated artifacts, installation
target, and checks. Compare the instructions against current commands, settings,
and links. Keep private records separate.

## Choose content by reader need

| Reader's goal | Include |
|---|---|
| First use | Prerequisites, shortest working path, and visible results along the way |
| Change a setting | Source, conditional steps, application, verification, and recovery |
| Look up a value | Exact name, default, scope, and precedence |
| Understand a decision | Original constraints and evidence, plus conditions still relevant. Check history only when the reason matters and flag missing evidence |

Maintain each procedure in one place. Link to it directly from other entry
points and say when it applies. Before merging documents, inspect inbound
links, commands, installed paths, and manual invocation policies. Move any
unique guidance to its owner. Keep local facts that change agent decisions.
For model changes, trace the actual CLI, editor integration, or persona
settings. Retain the model used in historical evaluations.

## Read from the beginning

Assume no knowledge of the conversation. Follow changed links and check the
examples against their expected results. Review the diff and identify untested
steps. For dotfiles agent assets, use the [validation guide](../../README.md#validation)
and distinguish static checks from observations in each client.
