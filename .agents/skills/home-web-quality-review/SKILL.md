---
name: home-web-quality-review
description: Review or improve accessibility, performance, search visibility, and delivery by exercising real user journeys in a rendered web page.
---

# Find where the user can no longer proceed

Identify the URL, user, login state, device, input method, and visible success
condition. Reproduce with authorized test data and preserve live form input.
Follow [browser operations](../aside-browser/SKILL.md). For Aside, use the
[DOM, focus, and screenshot checks](references/aside-checks.md).

## Match evidence to the question

- **Keyboard access.** Navigate from the real starting point. Compare names,
  roles, states, and visible focus. Check focus return after closing dialogs
  and whether users can correct errors and resubmit without losing input.
- **Presentation.** Try narrow screens and zoom. Check whether controls remain
  reachable and reduced motion preserves understandable feedback.
- **Performance.** Match [visible behavior to measurements](../home-systematic-debugging/web-performance-evidence.md)
  and locate the operation causing the wait.
- **Search and delivery.** Distinguish [search visibility](references/search-visibility.md)
  from [browser delivery](references/browser-delivery.md). Preserve intentional
  noindex directives on private pages.

## Report or verify the fix

Trace a demonstrated problem to its source. Report location, reproduction,
impact, evidence, and untested environments. Say what each automated score,
screenshot, or accessibility tree establishes. No single observation proves
WCAG conformance or assistive technology behavior.

Return findings for review alone. For requested improvements, prefer native
HTML elements and add ARIA where needed. Repeat the complete operation under
the same input and display conditions.
