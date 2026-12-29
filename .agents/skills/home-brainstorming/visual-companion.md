# Visual Companion

Use this for a requested or accepted visual comparison such as a layout,
navigation flow or architecture diagram. Keep decisions about requirements
and tradeoffs in the conversation. Show only alternatives that change the choice.

## Start and verify

From the skill directory, run `rtk proxy bash scripts/start-server.sh --foreground`
in a terminal that can stay open. The default session is temporary and binds
to loopback. Use `--open` to launch the browser on the first screen if requested.
Use `--project-dir` with an absolute path only for requested persistence.
Keep its `.superpowers/brainstorm/` state outside version control.

Save the startup JSON fields `screen_dir`, `state_dir` and `url`. The session
directory is the common parent of the first two. Before sharing a URL or
publishing a screen, check the process, `state_dir/server-info` and absence of
`state_dir/server-stopped`. Share the full keyed URL privately with the user.
Keep the key out of shared logs and artifacts. If the session expires, restart
with the same settings and check the returned paths and URL again.

## Compare and collect feedback

Write a fresh, descriptively named HTML file in `screen_dir` for each screen.
The server serves the newest file, wraps fragments in the
[frame](scripts/frame-template.html) and provides the [interaction helper](scripts/helper.js).
For a custom full page, start with the doctype or an HTML element.

```html
<h2>Which layout makes the next action easier to find?</h2>
<div class="options">
  <button class="option" data-choice="inline" onclick="toggleSelect(this)">Inline actions</button>
  <button class="option" data-choice="sidebar" onclick="toggleSelect(this)">Sidebar actions</button>
</div>
```

Use `data-multiselect` on the container for independent choices. Use the
frame's `.cards` and `.card` classes for mockups, or `.split` for side-by-side
views. Show the actual visual difference with representative content.

Read JSON lines from `state_dir/events` **before** adding the next screen.
A new filename clears previous events. A click records the choice and its text.
Use these events as context for the user's reply. A click alone grants no
authorization and a missing file says nothing about the preferred option.
Carry settled decisions forward and continue work that is independent of
unresolved choices.

## Stop

Verify the exact session directory from startup and run
`rtk proxy bash scripts/stop-server.sh "$SESSION_DIR"` with that directory.
Check the result. A stale PID needs investigation before any further action.
Temporary session files under `/tmp` can be removed by the stop script.
Keep requested persistent mockups outside that tree.

After changes to launcher arguments, run
`rtk proxy node --test tests/start-server.test.cjs` from the skill directory.
