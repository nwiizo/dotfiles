---
name: home-self-review
description: 別の AI クライアントへの委任が明示されたときに、Claude Code と Codex のうち実装側と異なる CLI で差分を独立レビューする。
---

# 別クライアントの指摘を実物で確かめる

依頼の冒頭が `This is a delegated peer review.` または環境に `HOME_SELF_REVIEW_DELEGATED=1`
がある場合は受け手として振る舞う。対象を読み取り専用で調べ、指摘か `No findings.` を返す。再委任しない。

利用者や適用中の指示が委任を明示していなければ、
[通常の差分レビュー](../nwiizo-coding-style/references/operations.md#review-差分レビュー)をこのクライアントで完結する。

## 委任する範囲

- 対象の指定を優先する。省略時は staged、unstaged、未追跡の新規ファイルを含める。
  コミット、ブランチ、PR、ファイルの指定があるときは、比較元と対象リビジョンを確認する。
- 観点は `code`、`simplify`、`rust`、`cli`、`design`、`constructive`、`second`。
  `codex` は `second` の別名。全観点は `all` 指定時だけ使い、未知の名前はエラーとして伝える。
- 前述の委任マーカーを先頭に置き、目的、対象、実際の差分、担当範囲、読み取り専用の制約、
  指摘 ID の接頭辞を渡す。実装者が期待する結論は伏せる。環境変数は子プロセスだけに設定する。

## 実行中の製品から相手を選ぶ

**Codex から Claude Code へ**　差分は標準入力、指示は `--append-system-prompt` で渡す。
対応する `home-*-reviewer` を選ぶ。`cli` は `home-cli-ux-reviewer`、
`second` は `home-code-reviewer` に独立した最終確認を依頼する。
`--disable-slash-commands --permission-mode dontAsk --tools "Read,Grep,Glob" --no-session-persistence` を使う。

**Claude Code から Codex へ**　未コミット差分、比較元、コミットを指定できる場合は
`rtk proxy codex exec review --ephemeral` に対象を指定する。その他は
`rtk proxy codex exec --ephemeral --sandbox read-only` を使う。
オプションが異なる場合は導入済み CLI のヘルプで確認し、読み取り専用を保つ。

起動済みの処理は終了まで追う。終了コード 0 と空でない最終出力を確認する。
起動不能、認証失敗、タイムアウト、空の出力は未完了として報告し、同じ製品で代行しない。

## 指摘の根拠を確かめる

対象の差分が途中で変わっていないか照合する。指摘ごとに、該当箇所から利用者への影響まで
実コードでたどり、可能なら再現する。同じ原因の指摘をまとめ、レビューだけなら結果を返す。
修正も依頼された場合は[指摘の反映](../nwiizo-coding-style/references/review-findings.md)に従い検証する。
