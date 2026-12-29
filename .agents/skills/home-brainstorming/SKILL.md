---
name: home-brainstorming
description: 仕様や案を対話で絞る。利用者が望む動作や優先順位が未確定で、選択肢を比較したいときや設計インタビューを依頼されたときに使う。
---

# Turn an Idea into a Decision

Start from a recent example and the decisions already made. Identify what the
user wanted, what happened and which uncertainty changes the design. Check
facts first. In a requested interview, ask one material question at a time,
starting with decisions that constrain the others.

Compare plausible options against the same outcome and constraints. Include
the existing workflow when it may suffice. Explain the tradeoff that decides
the recommendation, the behavior to verify and the condition that would
reverse the choice. For a recurring tradeoff use [design principles](../design-principles/SKILL.md).
For a requested experiment use [empirical research](../empirical-research/SKILL.md).

Break work into independently verifiable slices when useful, preserving the
whole requested scope. Continue into implementation if it was requested and
the important choices are resolved. A design-only request ends with the design;
save a document only when requested or required by the repository.

Use the [visual companion](visual-companion.md) only for an accepted visual workflow.
For explicitly requested independent design review, use `home-design-reviewer`.
Pass the proposal or document, original constraints, settled decisions and
requested next step. Ask for read-only findings on material gaps with their
consequences. A readiness judgment grants no implementation authority.
