# データ配置と契約（Data contract）

実装前の **置き場と責務** を固定し、パイプラインと Gem の境界を明確にする。

## ディレクトリ（予定）

| パス | フェーズ | 内容 |
|------|----------|------|
| `data/raw/` | Extract | スクレイプ直後の **生 JSON**。スキーマはソースサイトごとに異なってよい。加工しない。 |
| `data/materials.yml` | Transform 出力 | **正規化済みマスタ**。名寄せ ID・寸法・物理特性など、アプリが参照する真実。 |

## 原則

1. **raw は immutable 扱い** — 再収集で上書き・追記してよいが、LLM が「原文」を失わないよう、Transform は raw を入力として読むだけにする。
2. **アプリは YAML を直接読んでもよい** — Gem は利便性レイヤ。Data over Code のため、`materials.yml` の構造はドキュメント化し、他言語実装も可能にする。
3. **スキーマの詳細** — `materials.yml` のキー・型・必須項目は、初版パイプライン実装時にこのファイルへ追記する（単一の正本として保守する）。

## サンプル（プレースホルダ）

実データが入るまで、以下は **構造の例** であり確定ではない。

### `data/raw/`（サイト依存の例）

```json
{
  "source": "example_ec",
  "scraped_at": "2026-04-04T00:00:00Z",
  "title": "SPF 2×4 6ft",
  "price_yen": 500,
  "url": "https://example.com/items/123"
}
```

### `data/materials.yml`（正規化後のイメージ）

```yaml
# 例: 確定スキーマは実装時に定義
materials:
  - id: "2x4_spf_6f"
    display_name: "2x4 SPF 6ft"
    dimensions_mm: { l: 1828, w: 89, h: 38 }
    wood:
      youngs_modulus_gpa: null
      density_kg_m3: null
```

物理値が `null` の場合は、出典・信頼度・推論フラグをどう持つかは Transform 実装とあわせて本ドキュメントを更新する。
