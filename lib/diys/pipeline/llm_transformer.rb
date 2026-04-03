# frozen_string_literal: true

require "faraday"
require "fileutils"
require "json"
require "pathname"
require "yaml"

module Diys
  module Pipeline
    # Reads the newest raw JSON under data/raw/** and produces category-split YAML via Google Gemini.
    class LlmTransformer
      GEMINI_BASE_URL = "https://generativelanguage.googleapis.com"

      SYSTEM_PROMPT = <<~PROMPT.freeze
        You are a DIY lumber domain expert. Normalize raw e-commerce rows into a structured materials list.

        ## Mapping rules (apply when matching product text)
        1. Use material code `spf` when the title or context matches ANY of: ホワイトウッド, SPF, 2x4, ツーバイ (including variants like 2×4, ツーバイフォー).
        2. Use material code `structural_softwood` when the title or context matches ANY of: 針葉樹合板, 杉合板, ひのき合板, ラーチ合板.

        ## ID rule
        Build `id` as: `{category}_{material}_{thickness}x{width}x{length}` using ONLY numeric mm values for thickness, width, length (no units in the id). Example: `dimension_lumber_spf_38x89x1828`.

        ## Deduplication (名寄せ)
        Multiple raw rows that describe the same physical item MUST share one record: the same `id`, with each distinct source row appended to `raw_products` (array of objects copying source, raw_title, raw_price, url from input).

        ## Categories
        Use snake_case English: e.g. `dimension_lumber` for dimensional lumber, `panel` for plywood/panels, `other` only when nothing else fits.

        ## Output
        Return a single JSON object (no markdown) with key `materials` (array). Each element MUST include:
        - `id` (string)
        - `category` (string)
        - `material` (string)
        - `thickness_mm`, `width_mm`, `length_mm` (numbers; estimate conservatively from text if needed, integers preferred)
        - `raw_products` (array of objects with string keys: source, raw_title, raw_price, url)

        Optional: `display_name` (string, Japanese ok).

        If a row is unusable, omit it. Do not invent URLs.
      PROMPT

      class << self
        # @param project_root [String]
        # @param raw_path [String, nil] explicit file path or nil for newest under data/raw
        # @return [Hash] summary { "wrote" => [paths], "raw" => path }
        def run!(project_root:, raw_path: nil)
          root = Pathname.new(project_root)
          path = raw_path ? Pathname.new(raw_path) : newest_raw_json(root)
          raise "No raw JSON found under #{root.join('data', 'raw')}" unless path&.file?

          payload = JSON.parse(File.read(path))
          items = payload["items"] || payload[:items]
          raise "Raw JSON missing `items` array" unless items.is_a?(Array)

          body = call_gemini(items)

          materials = normalize_materials(body["materials"] || body[:materials])
          wrote = write_category_yamls(root, materials)

          { "wrote" => wrote, "raw" => path.to_s }
        end

        def newest_raw_json(root)
          glob = root.join("data", "raw", "**", "*.json")
          Pathname.glob(glob.to_s).select(&:file?).max_by { |p| p.mtime }
        end

        private

        def fetch_api_key
          ENV["GEMINI_API_KEY"] || ENV["GOOGLE_API_KEY"] ||
            raise("Set GEMINI_API_KEY or GOOGLE_API_KEY (e.g. in .env)")
        end

        def gemini_model_id
          ENV.fetch("GEMINI_MODEL", "gemini-flash-latest")
        end

        def call_gemini(items)
          user_payload = JSON.generate("items" => stringify_keys_deep(items))
          url = "#{GEMINI_BASE_URL}/v1beta/models/#{gemini_model_id}:generateContent"
          req_body = {
            systemInstruction: {
              parts: [{ text: SYSTEM_PROMPT }]
            },
            contents: [
              {
                role: "user",
                parts: [{ text: user_payload }]
              }
            ],
            generationConfig: {
              temperature: 0.2,
              responseMimeType: "application/json"
            }
          }

          response = Faraday.post(url) do |req|
            req.headers["Content-Type"] = "application/json"
            req.headers["X-goog-api-key"] = fetch_api_key
            req.body = JSON.generate(req_body)
          end

          raise "Gemini HTTP #{response.status}: #{response.body}" unless response.success?

          parsed = JSON.parse(response.body)
          text = extract_text_from_gemini_response(parsed)
          raise "Gemini returned empty content: #{parsed.inspect}" if text.nil? || text.strip.empty?

          JSON.parse(strip_json_fence(text))
        end

        def extract_text_from_gemini_response(parsed)
          parts = parsed.dig("candidates", 0, "content", "parts")
          return nil unless parts.is_a?(Array)

          parts.filter_map { |p| p["text"] if p.is_a?(Hash) }.join
        end

        def strip_json_fence(text)
          t = text.strip
          t = t.delete_prefix("```json").delete_prefix("```")
          t = t.delete_suffix("```")
          t.strip
        end

        def stringify_keys_deep(obj)
          case obj
          when Hash
            obj.each_with_object({}) { |(k, v), h| h[k.to_s] = stringify_keys_deep(v) }
          when Array
            obj.map { |v| stringify_keys_deep(v) }
          else
            obj
          end
        end

        def normalize_materials(list)
          return [] unless list.is_a?(Array)

          list.map { |m| stringify_keys_deep(m) }
        end

        def write_category_yamls(root, materials)
          out_dir = root.join("data", "materials")
          FileUtils.mkdir_p(out_dir)

          grouped = Hash.new { |h, k| h[k] = [] }
          materials.each do |m|
            cat = (m["category"] || "other").to_s
            grouped[cat] << m
          end

          grouped.flat_map do |category, rows|
            path = out_dir.join("#{category}.yml")
            merged = merge_into_file(path, rows)
            File.write(path, yaml_dump(merged))
            path.to_s
          end
        end

        def merge_into_file(path, incoming)
          existing = load_materials_file(path)
          index = {}
          existing.each { |m| index[m["id"]] = m if m["id"] }

          incoming.each do |m|
            id = m["id"]
            next if id.nil? || id.to_s.empty?

            if index[id]
              index[id]["raw_products"] = merge_raw_products(index[id]["raw_products"], m["raw_products"])
            else
              index[id] = m
            end
          end

          { "materials" => index.values.sort_by { |m| m["id"].to_s } }
        end

        def load_materials_file(path)
          return [] unless path.file?

          data = YAML.safe_load(File.read(path), aliases: true)
          list = data.is_a?(Hash) ? (data["materials"] || []) : []
          list.map { |m| stringify_keys_deep(m) }
        end

        def merge_raw_products(a, b)
          a = [] unless a.is_a?(Array)
          b = [] unless b.is_a?(Array)
          combined = (a + b).map { |p| stringify_keys_deep(p) }
          seen = {}
          combined.each do |p|
            key = p["url"].to_s
            key = p.object_id.to_s if key.empty?
            seen[key] = p
          end
          seen.values
        end

        def yaml_dump(obj)
          Psych.dump(obj, line_width: 120)
        end
      end
    end
  end
end
