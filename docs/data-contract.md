# データ配置と契約（Data contract）

**置き場と責務** を固定し、パイプラインと Gem の境界を明確にする。

## ディレクトリ（現状）

| パス | フェーズ | 内容 |
|------|----------|------|
| `data/raw/<source_key>/` | Extract | スクレイプ直後の **生 JSON**（1 日 1 ファイル `YYYYMMDD.json`）。スキーマはソースサイトごとに異なってよい。加工しない。 |
| `data/materials/` | Transform 出力 | **正規化済みマスタ**をカテゴリ別 YAML（`<category>.yml`）に分割。同一 `id` はファイル内でマージされ、`raw_products` に出典行が蓄積される。 |

## 原則

1. **raw は immutable 扱い** — 再収集で上書き・追記してよいが、LLM が「原文」を失わないよう、Transform は raw を入力として読むだけにする。
2. **アプリは YAML を直接読んでもよい** — Gem は利便性レイヤ。Data over Code のため、`data/materials/*.yml` の構造はこのファイルで保守し、他言語実装も可能にする。
3. **スキーマの詳細** — 現行 Transformer が出力するキー（例: `id`, `category`, `material`, `thickness_mm`, `width_mm`, `length_mm`, `display_name`, `raw_products`）を正とし、物理特性フィールドを足す場合は Transform とあわせてここを更新する。

## Gem に同梱されるファイル

`diys.gemspec` の `spec.files` は現状 **`lib/**` とメタファイル** が中心で、**`data/` はパッケージに含めない**構成である。リポジトリ上の `data/` はパイプライン成果物用。アプリがマスタを Gem 経由で読む場合は、別途データを同梱する方針へ gemspec を変えるか、アプリ側で YAML を配置する。

## サンプル

### `data/raw/<source_key>/20260404.json`（Extract の形）

```json
{
  "scraped_at": "2026-04-04T00:00:00Z",
  "source_key": "diy_lab",
  "items": [
    {
      "source": "diy_lab",
      "raw_title": "18×1200×600",
      "raw_price": "7,172 円",
      "url": "https://diy-lab.jp/goods/detail/1576/"
    }
  ]
}
```

### `data/materials/panel.yml`（Transform 出力の一例）

```yaml
---
materials:
  - id: panel_wood_18x600x1200
    category: panel
    material: wood
    thickness_mm: 18
    width_mm: 600
    length_mm: 1200
    display_name: 木製パネル 18×1200×600
    raw_products:
      - source: diy_lab
        raw_title: "18×1200×600"
        raw_price: "7,172 円"
        url: "https://diy-lab.jp/goods/detail/1576/"
```

ヤング率・密度などの物理値を YAML に載せる場合は、Transform のプロンプト・検証と同時に本ドキュメントのサンプルと必須キーを更新する。
