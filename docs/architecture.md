# アーキテクチャとワークフロー（Architecture & Workflow）

DIYS は、大きく分けて **3 つのフェーズ（機能）** を実行・提供します。

---

## Phase 1: Extract（生データの収集）

- DIY 特化型の専門 EC サイト等から、商品のタイトル、価格、URL などのテキストを **Nokogiri** 等でスクレイピングする。
- 取得したデータは **加工せず**、そのままの形で `data/raw/` ディレクトリに **JSON** として保存する。

**出力先:** `data/raw/`（生 JSON）

---

## Phase 2: Transform（AI による名寄せと規格化）

- `data/raw/` の JSON を読み込み、LLM（OpenAI 等）の API へ渡す。
- LLM は自然言語処理を用いてデータを解釈し、次を行う:
  - **同一規格の名寄せ**
  - **実寸法の抽出**
  - **物理パラメータ**（ヤング率・密度など）の推論
- クリーンアップされた最終データを **`data/materials.yml`** に出力する。

**入力:** `data/raw/*.json`  
**出力:** `data/materials.yml`

---

## Phase 3: Provide（アプリケーションへの提供）

- 整理された `materials.yml` を読み込む **Ruby インターフェース** を提供する。
- 外部アプリ（DANDORI 等）から、直感的に引き出せる API を目指す:
  - `Diys::Material.all`
  - `Diys::Material.find("2x4_spf_6f")`（例）

**入力:** `data/materials.yml`  
**提供形態:** （予定）Ruby Gem（PORO・遅延ロード）

---

## データの流れ（要約）

```text
[EC / Web] → Phase1 スクレイプ → data/raw/*.json
                                      ↓
                              Phase2 LLM 処理
                                      ↓
                              data/materials.yml
                                      ↓
                              Phase3 Diys::Material 等
```

詳細なファイル契約は [data-contract.md](data-contract.md) を参照してください。
