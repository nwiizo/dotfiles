---
name: home-finops-notes
description: AWS・Google Cloud の費用調査で認証、請求額、割引の解釈に迷ったとき、対応する FinOps スキルと併用するローカルの補助資料。
---

# 費用調査で迷った箇所だけを確認する

対象クラウドの調査手順に沿い、確認済みの認証と取得済みの証拠を再利用する。
調査は読み取り専用で行う。リソースの変更や割引の購入には対象を指定した許可が必要になる。

| 今回の問い | AWS | Google Cloud |
|---|---|---|
| どの権限でどこまで読めるか | [認証](references/aws/auth.md) | [認証](references/gcp/auth.md) |
| 明細と請求額がなぜ違うか | [請求の集計](references/aws/cost_analysis.md) | [請求の集計](references/gcp/cost_analysis.md) |
| どのリソースを詳しく見るか | [候補の探し方](references/aws/detection_patterns.md) | [候補の探し方](references/gcp/detection_patterns.md) |
| 既存の割引がどこまで効くか | [RI・SP](references/aws/ri_sp_gotchas.md) | [CUD・SUD](references/gcp/cud_sud_gotchas.md) |
| どの前提を報告に残すか | [報告](references/aws/reporting.md) | [報告](references/gcp/reporting.md) |

各資料と[クラウド共通の記録](references/best_practices_2026.md)は過去の調査メモ。
単価、対象サービス、制約は現在の公式資料と実際の契約・利用状況に照らす。

## 削減額に含める前に

対象、期間、通貨、費用の定義、割引の扱いをそろえる。停止中のリソースや推奨候補は
請求明細、利用実績、管理者の用途で裏付ける。同じ利用分に縮小と割引の提案が重なるなら、
縮小後に残る利用分で割引効果を計算する。重複を除けない額は合算しない。

確認した権限、集計の前提、取得できなかった範囲を示し、請求に現れた金額と削減の見込みを分ける。
