# macOS development preferences

`scripts/macos-defaults.sh` owns an opt-in user preference profile. Bootstrap does
not apply it automatically. Run it as your normal user, without `sudo`:

```sh
rtk proxy bash scripts/macos-defaults.sh --check
rtk proxy bash scripts/macos-defaults.sh --apply
```

`--check` is read-only and exits 1 when any value or type differs. `--apply`
records the previous value and type of each changed key before writing, then
checks each write with `defaults read` and `defaults read-type`. A second apply
with no differences creates no backup and performs no writes.

| Area | Preference | Purpose |
| --- | --- | --- |
| Finder | Show extensions, path bar and status bar | Identify files, directories and available storage |
| Finder search | Start in the current folder | Keep searches within the current project |
| Mission Control | Disable recent-use ordering of Spaces | Keep desktop positions predictable |
| Keyboard | `KeyRepeat=2`, `InitialKeyRepeat=25` | Fast repeat with a moderate initial delay |
| Text services | Disable automatic capitalization, smart quotes/dashes, period insertion and spelling correction | Preserve typed commands and identifiers |
| Save panels | Start expanded | Make the destination directory visible |
| Rex | Keep the left sidebar open on all sessions | Show agent status on tabs and include idle agents in the Activity view |
| Rex Dock icon | Show the program activity badge | See how many tabs need attention while working in another app |

For CPU and memory monitoring, open Stats and choose **Basic** in its setup
assistant. This preset puts CPU and RAM in the menu bar. Click either percentage
to see the processes using the most of that resource.

App-specific settings can override global text preferences. These preferences do
not change the input source, text replacement dictionary or press-and-hold menu.
To adjust typing comfort, edit the two repeat values in the script and reapply.

## Japanese input on the local Mac

Run the Mozkey installer from the repository root:

```sh
rtk proxy bash scripts/install-mozkey.sh
```

On a new Mac, the script downloads the pinned Universal package, checks its
SHA-256, and runs the macOS installer with administrator privileges. If Mozkey
is already installed, it reports the installed version.

1. After a fresh install, log out and back in.
2. Choose **ひらがな（Mozkey）** in the menu bar's input menu. If it is missing,
   open **System Settings → Keyboard → Text Input → Edit → ＋ → Japanese**,
   add **ひらがな（Mozkey）**, then select it in the input menu.
3. In a new TextEdit document, type `nihon`, press Space, choose **日本**,
   and press Return. On a JIS keyboard, press **英数** and type `abc`.
   Check that it appears as Latin text. Press **かな** and confirm that the
   input menu shows **ひらがな（Mozkey）** again.

[Mozkey installation guide](https://github.com/koyasi777/mozkey#macos-のインストールと初期設定) ·
[Apple input source settings](https://support.apple.com/ja-jp/guide/mac-help/mchl84525d76/mac)

For technical writing, the English spelling dictionary's **候補のみ** mode
offers spellings such as `GitHub` while leaving automatic conversion alone.
For a Japanese reading that repeatedly yields the wrong first candidate,
right-click the preferred candidate during ordinary conversion and choose
**先頭に固定**. Back up important settings and user dictionaries before upgrades.
[Mozkey v1.2.0 release notes](https://github.com/koyasi777/mozkey/releases/tag/v1.2.0)

## Applying and recovering

The script does not restart apps. Reopen affected apps or log out and back in
when convenient; Finder, Dock and keyboard preferences may remain cached until
then. A successful readback confirms persisted values, not visible GUI behavior.
Preference keys are implementation details of macOS and should be rechecked
after OS upgrades.

Each changed apply prints a recovery command. Backups are private and live at
`${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/macos/before-*/undo.sh`, outside Git.
Inspect the relevant file, then run its printed command to restore only the keys
changed in that apply. Keys originally absent are deleted rather than replaced
with guessed defaults. Recovery overwrites subsequent edits to those same keys;
when undoing several runs, undo the most recent run first.

## Power and storage

For builds on external power, use **System Settings → Battery → Energy Mode →
On power adapter → Automatic** (labels vary by Mac). If the Mac only shows a Low
Power Mode selector, choose Never or Only on Battery as appropriate. The focused
CLI equivalent for disabling Low Power Mode on external power is:

```sh
rtk proxy sudo pmset -c lowpowermode 0
rtk proxy pmset -g custom
```

This requires local administrator authentication. Check that `AC Power` reports
`lowpowermode 0`; `-c` leaves battery settings unchanged. Restore a previous value
of 1 with `rtk proxy sudo pmset -c lowpowermode 1`. The defaults script does not
change sleep, charging, security, network services or update settings.

Before deleting files to reclaim space, inspect System Settings → General →
Storage and identify the owning application. Build outputs and VM disks may
contain current work. Use each tool's supported cleanup process only after
checking the exact targets. Keep Time Machine or another verified backup outside
the internal disk.

Apple references:

- [Energy modes](https://support.apple.com/en-us/101613)
- [Show filename extensions](https://support.apple.com/guide/mac-help/show-or-hide-filename-extensions-on-mac-mchlp2304/mac)
- [Show the path bar](https://support.apple.com/ja-jp/guide/mac-help/mchlp1774/mac)
- [Smart quotes and dashes](https://support.apple.com/guide/mac-help/use-smart-quotes-and-dashes-mh35735/mac)
- [Desktop and Dock settings](https://support.apple.com/ja-jp/guide/mac-help/mchlp1119/mac)

## Validation

```sh
rtk proxy bash -n scripts/macos-defaults.sh
rtk proxy shellcheck scripts/macos-defaults.sh
rtk proxy bash scripts/macos-defaults.sh --check
```

For profile changes, apply, check, and apply again to verify zero further writes.
Verify visible behavior after restarting the relevant app. Keep machine-specific
inspection results and backups outside the repository.
