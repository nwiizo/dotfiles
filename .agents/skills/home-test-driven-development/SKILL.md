---
name: home-test-driven-development
description: Use TDD for requested regression tests, reproducible defects, and significant behavior changes with a practical test seam. Validate configuration natively.
---

# Keep a test that detects the defect

## Identify what should make the test fail

Pick an observable return value, error, saved state, or external effect.
Derive the expected result independently from a requirement or known example.
The test should fail on a wrong result and survive internal rearrangement
that preserves behavior.

For retry deduplication, start with empty storage and submit the same ID twice.
Check that one record exists. Submit another ID and expect two records.
This catches an implementation that discards every submission after the first.

## Demonstrate failure and verify the fix

1. Use the smallest existing test environment that exercises the operation.
   Substitute external boundaries as needed while keeping the behavior under
   test real. Avoid production APIs introduced solely for tests.
2. Run the test before the change. Confirm that the intended behavioral
   difference caused the failure. If it passes immediately, fails to compile,
   or breaks during setup, revisit the reproduction and assertion.
3. Make the correction. Rerun the focused test and required neighboring checks.
   Preserve behavior through cleanup. Keep existing assertions unless the
   requirement has changed.

For an existing fix, use a safe pre-change reproduction when available.
Reintroduce a defect in an isolated copy only if detection remains uncertain.
If a new test requires disproportionate setup, replay the actual CLI or UI
operation. Use native validation for configuration and content review for
prose. Report the failure before, the result after, and any missing evidence.

## Select test conditions

- For generated tests, justify the property and input domain. Include known
  examples and retain the smallest failing input. Round-trip equality applies
  only to lossless formats.
- For configuration or login tests, isolate each child process's platform
  home and config directories. Remove inherited authentication overrides.
  A temporary home may still share the OS credential store. Use a controlled
  executable for login tests and keep explicitly requested real-account checks
  separate.
