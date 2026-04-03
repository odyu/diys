# DIYS (Do It Yourself Standard) 🪵

**「DIYに、計算可能な標準（Standard）を。」**

日本の DIY 向けに、店舗・EC ごとにバラバラな資材表現を整理し、CAD・シミュレーションでそのまま使える **オープンなマスタデータ** を目指すプロジェクトです。

## ドキュメント

| 読み物 | 内容 |
|--------|------|
| [docs/INDEX.md](docs/INDEX.md) | **目次（ここから入る）** |
| [AGENTS.md](AGENTS.md) | AI / 自動エージェント向けの短いリポジトリガイド |

## 現状

- **Phase 1 / 2:** `rake pipeline:extract`（既定 Adapter: `diy_lab`）と `rake pipeline:transform`（要 `GEMINI_API_KEY` または `GOOGLE_API_KEY`）で、生 JSON → `data/materials/*.yml` まで実行可能。
- **Phase 3:** `Diys::Material` などの読み取り API は未実装（YAML はリポジトリ上のファイルとして利用）。

## ライセンス

MIT（`diys.gemspec` およびリポジトリ直下の `LICENSE` を参照）。
