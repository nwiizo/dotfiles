# Neovim の設定

複数の worktree やリポジトリを行き来しながら、コードの変更を読んで動作を確かめるための LazyVim 設定。以下の `<leader>` はスペースキーを指す。

## 日常のレビュー

コーディングエージェントに頼んだ変更は、その作業先の worktree でレビューする。対象のファイルを開いているなら、ノーマルモードで **`Space` → `g` → `R`**（最後は大文字）と押す。CodeDiff に、その worktree の未コミットの変更が並ぶ。

1. **ファイルを選ぶ。** 差分の一覧で読みたいファイルに移動し、`Enter` を押す。
2. **変更を読む。** 画面下の一行に操作キーが出る。`]c` で次の変更箇所へ、`]f` で次のファイルへ進み、`[c` と `[f` で戻る。`g?` で CodeDiff の操作一覧を開ける。
3. **元の編集画面に戻る。** CodeDiff のタブでノーマルモードの `q` を押す。挿入モードなら `Esc`、`q` の順に押す。
4. **動作を確かめる。** エージェントが変更を書き終えたら、手元の修正を `Ctrl-s` で保存し、対象の worktree でプロジェクトのテストを実行する。コミット前にはその worktree のファイルを開き、`<leader>gV` でステージした差分を読む。

### 別の worktree やリポジトリに移る

今の差分を開いたまま、**同じリポジトリなら `Space` → `g` → `w`** で worktree を選ぶ。別のリポジトリなら最後を大文字の `W` にして、プロジェクト、worktree の順に選ぶ。`Enter` で確定すると新しいレビュータブが開く。開いたタブは `gt` で次へ、`gT` で前へ移れる。

パスを指定する場合や、コミット済みの変更を読む場合は次のコマンドを使う。ここでは元のリポジトリを `~/src/app`、レビューする worktree を `~/src/app-login` とする。

| 確認したいこと | Neovim のコマンド |
| --- | --- |
| どの worktree でどのブランチを使っているか | `:!git -C ~/src/app worktree list` |
| その worktree にどんな未コミットの変更があるか | `:CodeDiff --repo ~/src/app-login` |
| `main` から分岐して以降、何をコミットしたか | `:CodeDiff --repo ~/src/app-login main...HEAD` |
| 次のコミットに何が入るか | `:CodeDiff --repo ~/src/app-login --staged` |

Claude Code や Codex を別の端末で起動した場合も同じ手順で読める。同じ worktree に複数人や複数のエージェントが書き込んだ場合、差分には全員の変更が含まれる。

周辺のコードも読みたいときは、`<leader>fp` で ghq 配下や最近開いたプロジェクトから対象を選び、`Ctrl-f` でファイルを探して開く。そこから `gd` で定義、`gr` で参照をたどり、`Ctrl-o` で前の位置に戻れる。

### Neovim から起動した Codex の変更を確認する

Codex に頼んだ変更は **`Space` → `o` → `d`**（`<leader>od`）でも開ける。実行中のセッションの作業ディレクトリを使うので、別のリポジトリを編集中でも、その会話の作業先へ直接移れる。

1. `<leader>om`（回答画面では `Alt-a`）でメニューを開き、タイトルの作業ディレクトリを確認する。セッションの起動前は現在のファイルからプロジェクトのルートを決める。
2. `<leader>oi` でそのプロジェクトの未保存ファイルを確認し、手元の修正を保存する。名前のないバッファも含めて探すには `<leader>fm` を使う。
3. `<leader>ov` で検証コマンドを入力する。画面下の端末で実行場所、出力、終了コードを確認する。`q` で端末を隠した後も、バッファ一覧から出力を読み返せる。
4. 修正が必要なら `<leader>ou` で同じ会話に依頼を追記する。エラーの該当箇所を選んで `<leader>os` で送ることもできる。[Codex のキーマップ](keymaps.md#codex-leadero-prefix)

## 複数のエージェントの進捗を確認する

どの作業が完了したか、どのエージェントが返答を待っているかを知りたいときは、Herdr の一覧を開く。

1. `Ctrl-g` で一覧を開く。別のプロジェクトで作業中のエージェントも見るには、大文字の `A` で全件表示に切り替える。
2. 左の一覧で `j` / `k` を押してエージェントを選び、右側で直近の出力を読む。質問や承認待ちに応答するときは `Enter` でその端末に入り、`Ctrl-g` で一覧に戻る。
3. 変更をレビューするには、ローカルのエージェントを選んで `d` を押す。その worktree の差分が Diffview で開く。左のファイル一覧で対象を選び、`Enter` で差分を読む。別のマシンで動くエージェントの差分は、そのマシン上で確認する。
4. `<leader>gq` で Diffview を閉じる。次のエージェントを見るには再び `Ctrl-g` を押す。一覧を見終えたら `q` で編集画面に戻る。

差分の行に指摘を書いて担当にまとめて返すときは、担当のいる Herdr ワークスペースで `Ctrl-Q` → `Ctrl-R` を押して herdr-reviewr を開く。`s` でコメントが担当の入力欄に入り、内容を確認してから送信できる。[worktree の切り替えとコメントの操作](../archive/herdr/README.md#reviewr)

## コードを読む・編集する

| 操作 | キーと動作 |
| --- | --- |
| 周辺のファイルを探す | `<leader>ff` または `Ctrl-p` でプロジェクト内を検索する。ディレクトリを直接開くと Oil で一覧を表示する。 |
| 本文を検索する | `<leader>sg` でプロジェクト内、`<leader>sG` で現在の作業ディレクトリ内を検索する。`<leader>sR` で直前の Telescope 検索を再開する。 |
| 定義や参照をたどる | `Space c L` で LSP を1時間有効にし、`gd` で定義へ、`Ctrl-o` で元の位置へ戻る。有効期限は再起動後も引き継ぐ。 |
| 編集中に差分を確認する | Gitsigns で変更箇所をたどる。ファイルの履歴は `<leader>gF` で Diffview に表示する。 |
| レビュー箇所を共有する | `<leader>gY` で現在行や選択範囲のパーマリンクをコピーする。`<leader>gB` でブラウザに開く。 |

ファイル名の入力ミスを許容する検索には fff、quickfix の絞り込みには Television を使う。複数箇所の同時編集には multicursor.nvim、表や代入文の整列には mini.align を使う。[キーマップ一覧](keymaps.md) · [Television の操作](../television/README.md)

### 保存と外部からの変更

通常のファイルは `:w` または `Ctrl-s` で保存する。ファイルを移動したり検証コマンドを実行したりしても、未保存の編集は自動で書き出さない。保存時の整形は `<leader>uf` で切り替える。quickfix 上の編集も、元のバッファで内容を確認してから保存する。

エージェントが編集中のファイルを書き換えると、Neovim はディスク上の変更を読み込む。手元に未保存の編集があれば両方をマージし、競合した箇所には双方の内容を残す。マージ結果を確認して保存する。[外部編集と競合の扱い](keymaps.md#aiエージェントによる外部編集)

### 画面の読み方

通知と右下の短いメッセージは不透明な背景で表示する。画面右下には Incline がファイル名と状態を表示する。`main.rs` のように複数の場所で使う名前には親ディレクトリも付く。オレンジ色の丸は未保存、`E2` はエラー 2 件、`W1` は警告 1 件を表す。操作中のウィンドウには、対応待ちや完了を知らせる Herdr の状態も表示する。

現在行の色で入力モードを見分け、画面上部で現在の関数などの見出しを確認できる。診断表示は `<leader>ud`、インレイヒントは `<leader>uh` で切り替える。コードは折り返さず、Markdown などの文章は画面幅で折り返す。今のウィンドウだけ変更するには `<leader>uw` を使う。スペルチェックは `<leader>us` で切り替えられる。

## 設定を変更する

このディレクトリが `~/.config/nvim` のリンク先。起動時に `init.lua` が `lua/config/lazy.lua` を読み、LazyVim 本体、Extras、`lua/plugins/` の順に設定を取り込む。設定を変更するときの規則は [AGENTS.md](AGENTS.md) にある。

| 変更したいもの | 編集するファイル |
| --- | --- |
| テーマ、Extras、プラグインの読み込み | [lazy.lua](lua/config/lazy.lua)、[colorscheme.lua](lua/plugins/colorscheme.lua)、[disabled.lua](lua/plugins/disabled.lua) |
| 保存、表示、キーマップ、外部変更の検出 | [options.lua](lua/config/options.lua)、[keymaps.lua](lua/config/keymaps.lua)、[autocmds.lua](lua/config/autocmds.lua) |
| Herdr、Codex、Claude Code、Copilot | [ai.lua](lua/plugins/ai.lua) |
| Git の差分と履歴、レビュー対象の選択、画面下の操作案内 | [git.lua](lua/plugins/git.lua)、[codediff_review.lua](lua/config/codediff_review.lua) |
| 検索とファイル操作、Television | [navigation.lua](lua/plugins/navigation.lua)、[television.lua](lua/config/television.lua) |
| 画面表示、診断、quickfix | [ui.lua](lua/plugins/ui.lua)、[diagnostics.lua](lua/plugins/diagnostics.lua) |
| 編集、補完、LSP と整形、言語別の設定 | [coding.lua](lua/plugins/coding.lua)、[completion.lua](lua/plugins/completion.lua)、[lsp.lua](lua/plugins/lsp.lua)、[lang.lua](lua/plugins/lang.lua) |

### オプションとプラグインの読み込み

`options.lua` には既定値から変えた項目を置く。自動保存は `autowrite=false`、画面下の固定表示は `laststatus=0` と `cmdheight=0`、置換のプレビューは `inccommand=split` で設定している。永続 Undo は有効で、スワップファイルは無効。文章の折り返しは `autocmds.lua` の `FileType` で設定する。補完候補は Blink が担当する。Copilot のインライン候補は `Space c L` で LSP を有効にした1時間だけ入力中に表示し、`Tab` で採用する。チャットは `Space a a`、手動の候補パネルは `:Copilot panel open` で開く。期限切れで Copilot が停止した後は `:Copilot enable` でパネル用の接続を再開できる。

プラグインの設定は `opts` に変更したい項目を書く。既存のコールバックを拡張するときは元の処理も呼び出す。Incline のイベント登録や Codex のコマンド作成など、初期化後に処理が必要な場合は `config` を使う。[lazy.nvim の設定仕様](https://lazy.folke.io/spec#spec-setup) · [LazyVim のカスタマイズ](https://www.lazyvim.org/configuration/plugins)

キーやコマンドから使うプラグインは `keys` と `cmd` で読み込む。ディレクトリを直接開けるように Oil は起動時に、Herdr の監視と Incline は `VeryLazy` で、better-escape は `User LazyVimKeymaps` で読み込む。

### 有効にしている LazyVim Extras

| 用途 | Extras |
| --- | --- |
| 言語 | `lang.rust`、`lang.go`、`lang.python`、`lang.typescript`、`lang.json`、`lang.yaml`、`lang.markdown`、`lang.terraform`、`lang.docker`、`lang.toml`、`lang.git` |
| 編集と表示 | `editor.inc-rename`、`editor.dial`、`coding.yanky`、`ui.treesitter-context` |
| テストとデバッグ | `test.core`、`dap.core` |
| AI 補助 | `ai.copilot-chat` |

Go の補完・定義ジャンプ・テスト・デバッグには `lang.go` の標準設定を使う。Rust のテストには `lang.rust` の `rustaceanvim.neotest` を使う。Extras を追加するときは `:LazyExtras` で名前を確認し、`lua/config/lazy.lua` の `spec` に追記する。[Go の設定](https://www.lazyvim.org/extras/lang/go)

## インストールと更新

Neovim 0.12 以降を使う。検索には ripgrep、Git の操作には Lazygit、Herdr の一覧には Herdr CLI が必要になる。Node.js、Rust、Go のツールも使う機能に合わせて用意する。ローカルプラグインの `herdr.nvim`、`codex.nvim`、`cargo.nvim`、`marp.nvim` は `~/ghq/github.com/nwiizo/` に配置する。[Herdr のセットアップ](../archive/herdr/README.md)

dotfiles のルートで次を実行する。`link.sh` は既存の設定があればバックアップしてからリンクを作る。リンク済みの設定を編集したときは Neovim を再起動する。

```sh
cd ~/ghq/github.com/nwiizo/dotfiles
./scripts/link.sh
nvim
```

通常のプラグインは `lazy-lock.json` でリビジョンを管理する。`:Lazy restore` で記録済みのリビジョンに戻せる。ローカルプラグインは各リポジトリで管理する。更新時の確認項目、ビルド方法、分離環境での検証は [メンテナンス](maintenance.md) を参照。過去の採用理由と互換性の調査は [プラグイン調査](plugin-research.md) と [設定の確認記録](plugin-config-review.md) にある。
