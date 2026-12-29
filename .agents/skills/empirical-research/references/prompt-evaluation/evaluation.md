# Compare Prompts and Skills

For static cleanup, check metadata, references and representative routing in
the affected clients. Report what loaded. Assess output quality only from
executed cases.

## Fix the comparison before execution

- Choose an ordinary request and a boundary where the intended behavior changes.
  Include a neighboring request that should use another skill when testing routing.
  Freeze the raw inputs, observable criteria and critical requirements. A failed
  critical requirement outweighs the score on other criteria.
- Record the client, model or unresolved alias, effort, tools, inherited guidance
  and which instructions actually loaded. If the model also changed, run the
  old instructions on the new model before comparing the revised instructions.
  An inherited skill shared by both runs cannot serve as a no-skill baseline.
- For explicitly authorized independent evaluation, use the
  [isolated setup](dispatch.md). Otherwise stay within the current task's
  permissions. Keep unavailable execution separate from observed failures.

## Validate the Acceptance Check

When a checker or model judge determines acceptance, validate that instrument
before using its scores to select an instruction version. Ordinary static
wording edits do not require building a grader.

- Use a known-good result and a plausible defective result for the same request.
  The defective result should work on ordinary input but violate the boundary
  being evaluated. Confirm the checker accepts the good result and rejects the
  defect for the intended reason; a checker crash or broken fixture is not detection.
- Accept different implementations that meet the request. Do not require code
  fences, a helper function, exact wording, or a particular structure unless
  that form is itself required. Test fixtures and output extraction are part
  of the instrument and can be wrong too.
- For a model judge, fix the rubric, model, and relevant settings. Hide candidate
  labels and expected answers, and vary presentation order when comparing pairs.
  Require a concrete artifact location or observable result for each finding.
  Check that the judge separates the reference results; this establishes only
  that distinction, not general accuracy. Prefer executable checks for behavior
  they can establish.
- Treat a missing, malformed, skipped, or unknown check as unobserved or an
  instrument error, not success. Report it separately from a candidate failure.
  If the instrument is wrong, correct it and rescore every affected version
  using retained artifacts; do not patch only the losing candidate's score.

Keep reference answers and hidden acceptance checks with the evaluator, outside
the implementer's readable workspace. They must check requirements justified by
the request and raw artifacts, not undisclosed implementation preferences.

## Judge the Candidate

- Mark each criterion met, unmet, or unobserved. Identify safety and authority
  requirements whose failure invalidates an otherwise useful result.
- Verify artifacts and command outcomes directly. Self-reported clarity and
  retries can explain a failure but do not establish correctness.
- Treat reasonable discretion as expected model behavior, not automatically as
  an instruction gap. Add guidance only when a choice caused a concrete problem.
- Compare tool use and duration only when input, environment, and task are
  comparable. More reads may reflect a harder task; timing is not a measure of
  cognitive load or instruction quality.
- Do not invent missing usage metrics or turn a few checklist items into a
  precise-looking model accuracy estimate.
- Establish the requested behavior and safety before comparing size or cost.
  A smaller stub is not an improvement. Keep test presence, test execution,
  and demonstrated defect detection separate; a keyword match or test count
  does not establish the latter two.

Rerun affected cases after a meaningful change. If repeated failures point to
a flawed task or missing capability, revisit that premise instead of adding
more prohibitions. Keep any changed acceptance criteria explicit and establish
a new comparison when the task changes.

For repeated rounds, keep a small per-target ledger of observed failures:
pattern, representative evidence, general fix rule, and rounds seen. Before
editing, identify the affected fixed criterion or observed execution problem.
If a pattern returns, inspect why the existing correction did not address it
before adding another rule. Change one causal theme at a time and reset the
test inputs between rounds. Add an unused case when checking generalization.

Stop when the required behaviors are supported, a material blocker prevents
further evidence, or additional evaluation no longer justifies its cost.
Report the change, tested cases, outcomes by version, supporting artifacts and
limits. Distinguish regressions from missing data, timeouts and grader errors.
Include grader calibration and rescoring when used. Limit conclusions to the
tested cases and say if only the revised version ran.
