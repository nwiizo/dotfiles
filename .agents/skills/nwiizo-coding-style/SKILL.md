---
name: nwiizo-coding-style
description: 機能追加、不具合修正、簡素化を既存の仕組みで行い、利用者の操作で確かめる。差分レビュー、全体監査、Rust の構造診断、継続モードの操作にも使う。
license: MIT
---

# 利用者の操作から変更範囲を決める

スキル名だけの呼び出し、モード指定、レビューや監査などの操作は、
先に[継続モードと操作](#継続モードと操作)で扱いを決める。

入力を一つ選び、どの入口から誰が使い、成功時と失敗時に何を受け取るかを追う。
導入済みのバージョンでそのまま実現できれば、実際の使い方を確かめて示す。
変更が要るなら、製品の標準機能、プロジェクト内の実装、標準ライブラリ、
OS や導入済みの依存を調べ、足りない部分を実装する。

## 依頼に合う進め方

| 依頼 | 先に確かめること | 変更後の確認 |
|---|---|---|
| 機能追加 | 具体的な入力と期待する結果。保存形式や公開する値が変わるなら[読み書きの互換性](../home-data-shape-contract/SKILL.md) | 入口から結果を読み戻し、従来の既定動作も試す |
| 不具合修正 | 原因不明なら[再現と切り分け](../home-systematic-debugging/SKILL.md)。同じ規則を使う別の経路も探す | 規則を定める箇所で直し、元の失敗と他の呼び出し元の挙動を確認する |
| 簡素化・置き換え | 受け付ける値と拒否する値、エラー、順序、副作用を記録する | 同じ入力で比較する。古い経路の削除前に、設定や保存データからの参照も確認する |
| 性能改善 | [測定条件と基準値](../home-systematic-debugging/performance-experiments.md)を決める | 同じ仕事が完了したことを確かめてから差を測る |

再現可能な不具合や重要な動作変更に適したテストがあれば、修正前に
[失敗を確認する](../home-test-driven-development/SKILL.md)。
設定はネイティブの検証を通し、遅延読み込みの機能は操作まで試す。
インストールは PATH 上の実体で確認する。ログインコードや認証情報は本人の端末に留め、
模擬応答、実際の認証先、サービスの応答を区別する。

## 実装の判断

値の出所と変更箇所を追いやすい名前と制御の流れを選ぶ。
転送だけの層や同期が必要な派生状態は減らす。内部 API をまとめて移行できるなら、
呼び出し元とテストを移して旧経路を外す。呼び出し元が一つでも、
失敗の再現や権限の分離を担う境界には役割がある。
検証、復旧、安全性、アクセシビリティ、必要な性能を保つ。
意図的に残す制限は、既存の書式か
`nwiizo-coding-style: <limit>; <condition and action for revisiting>` で理由の分かる場所に残す。

- 要求と実装が食い違うときは[判断の根拠](references/decision-evidence.md)を確認する。
- 外部入力が実行、削除、認証付きの変更に届くときは[信頼境界](references/trust-boundaries.md)を追う。
- 公開 API や依存の更新は[利用側の互換性](references/compatibility-updates.md)を調べる。
- 指摘の反映を頼まれたら[修正の要否](references/review-findings.md)を実装に照らして判断する。

最後に差分と必須チェックの実行範囲を確認する。変更した動作、確認結果、
失敗や未実施の確認が判断に及ぼす影響を伝える。レビューのみなら指摘を返す。
このスキル自体の評価を依頼された場合は[回帰課題](references/regression-cases.md)を使う。

## Rust

実装・整理・レビュー・監査では `~/ghq/github.com/nwiizo/rust-harness/.agents/README.md`
（なければ同リポジトリ直下の `README.md`）から必要な項目を読む。参照できない場合も
対象プロジェクトの規約と必須チェック、および次の手順を守る。

- worktree を使う場合や使う見込みがある場合、元の checkout でも最初の Cargo の
  check・build・test より前に [kache を有効にする](references/rust-worktrees.md)。
- edition、MSRV、features、toolchain、CI を確認する。所有権、型、エラー、依存は
  [Rust の設計](references/rust-design.md)、該当する場合は [Rust 2024](references/rust-2024.md) を読む。
- 構造変更とレビュー・監査では[構造診断](references/rust-analysis.md)に従い、
  `similarity-rs` と `cargo-coupling` の両方を実行する。境界を変える前に該当箇所を読む。

## 継続モードと操作

Default mode: `full`

新しい会話では `NWIIZO_CODING_STYLE_DEFAULT_MODE` が `lite`、`full`、`ultra`、`off` の
いずれかなら優先する。無効ならその旨を伝え既定値を使う。以後は本人が明示的に変更するまで引き継ぐ。

| 入力 | 動作 |
|---|---|
| スキル名のみ | 現在のモードを表示する |
| lite | 実装し、役立つ場合だけ簡単な代案を添える |
| full | 既存の仕組みで要件を満たす最も単純な実装を選ぶ |
| ultra | 削除や標準機能への置き換えで要件を満たせるか先に調べる |
| off / stop / normal mode | 継続モードの適用を止める |
| default MODE | このファイルの既定値だけを更新し、現在のモードを保つ |
| review / audit / debt / gain / help | off でも[指定された操作](references/operations.md)を実行し、モードを保つ |
