---
name: home-data-shape-contract
description: Design database, file, API, event, CLI, and MCP tool inputs and outputs. Check compatibility when readers and writers run different versions.
---

# Trace a value from writer to reader

Inspect real input, stored values, readers, writers, and agreed requirements.
For an open design choice, compare [concrete before and after examples](references/samples.md).
Proceed with a specified format without reopening the decision.

## Preserve meaning across boundaries

- Name fields whose meanings or reasons for change differ. Decide where to
  validate external data and convert it to internal types or states. For
  stored derived values, identify the update source and how to recompute them.
- Read and write back missing, null, empty, and unknown fields or enum values.
  For example, can an old client edit one setting without erasing a newer one?
  Select relevant [edge cases](references/pitfalls.md), including time and numbers.
- For agent tools, use the [tool contract guide](references/agent-tools.md)
  to check authorization, partial results, side effects, and retries after
  an uncertain outcome.

## Verify mixed versions

1. For each migration phase, map which writers can supply values to which
   readers. Include delayed workers, replayed events, and readers after rollback.
2. Check lock and rewrite behavior for the target database version. Test partial
   dual writes, concurrent updates during backfill, interruption, and reruns
   in a verification environment. Production data changes require target-specific
   authorization.
3. Use old and new samples to report compatible, broken, and untested combinations.
   State when the old format can be retired and how to restore any data that
   a code rollback cannot recover.
