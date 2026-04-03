# ドキュメント索引（DIYS）

エージェント・開発者ともに、**このファイルを入口**にしてください。各ドキュメントは1トピック1ファイルです。

## 推奨読順

1. [philosophy.md](philosophy.md) — 思想
2. [purpose-and-goals.md](purpose-and-goals.md) — 目的・目標
3. [architecture.md](architecture.md) — アーキテクチャと3フェーズのワークフロー
4. [scraping-policy.md](scraping-policy.md) — Adapter 追加時のスクレイピング必須ポリシー（PR ゲート）
5. [data-contract.md](data-contract.md) — データ配置と（予定の）スキーマ方針

## ファイル一覧

| ファイル | 一言 |
|----------|------|
| [philosophy.md](philosophy.md) | なぜ DIYS が必要か（アマチュア向けの「秩序ある規格」） |
| [purpose-and-goals.md](purpose-and-goals.md) | 誰のため・何を達成するか（ELT、YAML中心、軽量 Gem） |
| [architecture.md](architecture.md) | Extract / Transform / Provide の責務と入出力 |
| [scraping-policy.md](scraping-policy.md) | 新規 Adapter 時のクローリング・抽出・利用規約の必須遵守事項 |
| [data-contract.md](data-contract.md) | `data/raw/` と `data/materials/*.yml` の置き場と約束事 |

## メンテナンスルール

- 長文は分割ファイルへ。横断的な変更は `INDEX.md` のリンクと要約を更新する。
- 実装とドキュメントがずれたら、**ドキュメントを正**として直すか、実装側を合わせる（どちらかを明示してコミットする）。
