# Mac での操作

Be Focused Pro 2.6 で確認した手順。画面と保存形式を照合し、構造が異なる場合は
現在の表示を調べる。過去の CSV は現行のタスク一覧と区別する。

## 保存状態を確認する

画面に限定された依頼では、To Do と Done を開き直して照合する。
保存ファイルも確認できる場合は読み取り専用で扱う。変更前に個人用の非公開ディレクトリへ
日時を付けてコピーし、`cmp` で確認する。履歴やバックアップを Git に入れない。

```sh
store="$HOME/Library/Group Containers/85GN4K4XWZ.group.com.xwavesoft.pomodoromac/groupStorage.plist"
rtk proxy plutil -lint "$store"
rtk proxy plutil -extract children.2.children json -o - "$store" |
  rtk proxy jq -r '.[] | select(.className=="PMTasksContainer") | .children[] |
    select(.className=="PMTask") | [.id,.completionState,.title] | @tsv'
```

最初に `children.2.className` が `PMTasksList` であることを確認する。
`PMTask` の状態 0 は未完了、3 は完了。`PMDefaultTask` は別に扱う。
`PMPomodorosContainer.children` の `parentTaskID` がタスク ID に対応する。
作業の実測集計には `isRest == false` かつ `completionState == 3` を使う。
進行中の `timerObject` は過去の記録と分け、実行中はタスクの切り替えを避ける。

## アプリを操作する

System Events の対象を `process "Be Focused Pro"` に限定する。アプリが閉じていれば
更新時に起動する。アクセシビリティ権限が足りない場合は変更を保留し、理由を報告する。

```sh
rtk proxy osascript -e 'tell application "System Events" to tell process "Be Focused Pro" to get UI elements'
rtk proxy osascript -e 'tell application "System Events" to tell process "Be Focused Pro" to click menu item "Task Details" of menu "View" of menu bar 1'
rtk proxy osascript -e 'tell application "System Events" to tell process "Be Focused Pro" to get name of UI element 1 of every row of table 1 of scroll area 1 of window 1'
```

- Task Details は表示を切り替える。開いていれば再度押さない。一覧は To Do を選び、
  保存内容と照合する。ポップオーバーが閉じたら開き直し、行番号を取り直す。
- 追加は `Add task (⌘N)` ボタン。新しい先頭行の空の `text field 1` に名前を設定し、
  `AXConfirm` で確定する。指定順に並べるには末尾から追加する。
- 完了は対象行の `UI element 1` の名前が完全一致し、`checkbox 1` の値が 0 のときだけ
  そのチェックボックスを押す。隣のボタンはタイマーを操作する。毎回一覧を取り直す。
- Notes は対象行を選び、詳細ウィンドウの Title が一致することを確認して編集する。
  詳細表のラベルが Notes の行で `text area 1 of scroll area 1 of UI element 1` の
  フォーカスを有効にし、値を設定してフォーカスを外す。選択を戻して保存を確認する。
- タスク名やメモをシェルや AppleScript のコードに連結しない。文字列はデータとして渡す。
  画面全体へのキー送信や座標クリックを避け、元の選択が残る場合は戻す。

操作後は保存内容を再取得し、対象の状態、名前、メモ、過去の記録を照合する。
表示と保存が一致しないときは同期を待ち、再読込してから未反映分だけを扱う。
アプリのデータファイルや同期用のコピーを直接書き換えない。
