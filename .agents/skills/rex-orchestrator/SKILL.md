---
name: rex-orchestrator
description: Rex のペインで Claude Code や Codex の作業調整を委任されたときに、宛先、入力、完了、後任への引き継ぎを管理する。明示された監視役にも使う。
---

# Rex で作業を引き継ぐ

通常の端末操作は導入済みの `rex` スキルに従う。ペインは block、タブは window に対応する。
エージェントの調整は委任された範囲で行う。監視用ペインの起動は本人が依頼した場合に限る。

調整役と監視役は起動時に[引き継ぎ手順](references/orchestrator-handoff.md)を読み、
コンテキスト使用率を取得する。割り当て時と監視時にも確認する。
使用率 80% またはそれより早い警告で引き継ぎを始め、85% と圧縮の前に後任一人へ担当を移す。
この移行は調整の委任に含まれる。権限と作業範囲を維持し、監視役は調整役に合図するだけにする。

## Identify Panes and Agents

Rex 1.0.2-preview.2（2026-12-19 確認）ではエージェントの登録簿がない。
更新後は `rtk proxy rex api list` で確認する。以下の `B` は実際の block ID に置き換える。

| 確認したいこと | コマンド | 照合する値 |
|---|---|---|
| 配置と ID | `rtk proxy rex session inspect --json` | 各 window の `layout` |
| 実行プロセス | `rtk proxy rex block call -b B process` | `.foreground` の `pid`、`name`、`cwd` |
| 作業状態 | `rtk proxy rex block call -b B program_status` | `.records[]` の `state`、`app`、`owner.pid` |
| セッション | `rtk proxy rex block call -b B program_resume_records` | 該当する `argv` の `codex resume <id>` など。空の場合もある |
| 起動引数 | `rtk proxy ps -o args= -p PID` | 前景の PID と秘密情報を除いた引数 |
| 入力欄と使用率 | `rtk proxy rex capture -b B --trim --unwrap \| rtk proxy tail -n 40` | 画面下部とフッター |

- `REX_BLOCK` がなければ `rtk proxy ps -o ppid= -p PID` で親をたどり、前景 PID と照合する。
- PATH にない場合は `"$REX_BIN_DIR/rex"` か
  `~/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex` を探す。
- Claude Code でソケット接続が `operation not permitted` になる場合は、現在のセッションで許可済みの実行方法だけを使う。

## Submit Input Safely

新しいペインには `--focus=false` を指定する。送信直前に相手の ID、プロセスと画面を照合する。
自分のペインには送らない。空欄の目安は Codex の `Ask Codex to do anything`、Claude Code の `❯` だけの行。
人の下書きがあれば消さずに次の確認を待つ。空欄を確認してから `rtk proxy rex send --submit -b B 'text'` を使う。

Codex の `Messages to be submitted after next tool call` は送信待ちを示す。
到達が不明なら画面と履歴を照合してから再送を判断する。

## 作業の完了を確認する

`working` なら進行を追う。予期しない `blocked` や待機は画面を確認し、判断が必要な点を依頼元へ戻す。
`done` はターンの終了を示す。回答、担当した差分、必須チェックを照合してから完了を伝える。
引き継ぎ後に閉じられるのは、担当移行と本人確認を終えた前任のペインだけで、後任が操作する。
