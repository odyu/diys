# AGENTS.md — AI / エージェント向けリポジトリガイド

このファイルは、コードエディタや自動エージェントが **最初に読む** ことを想定した要約です。詳細は `docs/INDEX.md` から辿ってください。

## プロジェクト概要（1行）

**DIYS（Do It Yourself Standard）** — DIY資材のオープンマスタデータ基盤（YAML中心・OSS）。現状は木材から開始。

## リポジトリマップ（現状）

| パス | 役割 |
|------|------|
| `docs/` | 思想・目的・アーキテクチャ・データ契約（人間・AI共通の正本） |
| `data/raw/<source_key>/` | Phase 1: スクレイプ生データ（加工なし JSON、日付ファイル） |
| `data/materials/` | Phase 2 出力: カテゴリ別 YAML（例: `panel.yml`） |
| `lib/diys/` | Gem: `Diys::Scraper`（`ADAPTERS` に登録されたサイト用。現状は `diy_lab` のみ）、`Diys::Pipeline::LlmTransformer` |
| `Rakefile` | `pipeline:extract` / `pipeline:transform` / `pipeline:run_all` |

Phase 3 の `Diys::Material`（PORO・遅延ロード）は **未実装**。

## 3フェーズ（責務の分離）

1. **Extract** — Nokogiri 等で収集 → `data/raw/*.json`（生のまま）
2. **Transform** — LLM（現行: Gemini）で名寄せ・寸法など → `data/materials/<category>.yml`
3. **Provide** — （予定）Rails/AR 非依存の `Diys::Material.all` / `find(id)` 等

## 設計原則（要約）

- **ELT**: スクレイパーと LLM の責務を分離し、壊れにくく再実行可能にする
- **Data over Code**: 真実は YAML（他言語からも直接利用可能）
- **軽量 Gem**: PORO + 遅延ロードでメモリ・起動コストを抑える

## ドキュメントの読み方

1. `docs/INDEX.md` — 目次と推奨読順
2. 変更・追記するときは **該当トピックの1ファイル** に集約し、`INDEX.md` のリンクだけ更新する

## GitHub

- **正のリモート:** `https://github.com/odyu/diys.git`（ユーザー `odyu`）
- **`gh` で副作用ある操作をするとき:** アクティブが `odyu` でなければ `gh auth switch -u odyu` → 作業 → 元のアクティブユーザーへ `gh auth switch` で戻す。詳細は `.cursor/rules/github-gh-odyu.mdc`。

## 言語・スタイル

- プロジェクト説明・思想系ドキュメントの主言語: **日本語**
- コード識別子・将来の API 名: 英語（正規化 YAML のキー方針は `docs/data-contract.md`）
