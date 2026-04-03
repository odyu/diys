# frozen_string_literal: true
#
# Scraping clearance — diy-lab.jp（運用メモ。法的助言ではない）
# [Adapter 方針: OK（2026-04-04 時点）]
# - robots.txt https://diy-lab.jp/robots.txt … HTTP 302 で本文なし（公開 Disallow ルールなし）。運用で再取得して変化があれば更新すること。
# - 利用規約 … 明示的なスクレイピング禁止条項なし（上記日付・メンテナ確認）。ToS 改定や取得範囲拡大のたびに再確認すること。
#
require "nokogiri"
require "uri"

module Diys
  module Scraper
    # Dumb extract for diy-lab.jp: visible link text and price only (no dimension parsing).
    class DiyLab < Base
      DEFAULT_LIST_URL = "https://diy-lab.jp/goods/category/?c=20"
      HOST = "https://diy-lab.jp"

      class << self
        # @param list_url [String]
        # @param limit [Integer, nil] max rows (nil = no limit)
        # @return [Array<Hash>]
        def scrape_list(list_url: DEFAULT_LIST_URL, limit: nil)
          html = fetch(list_url)
          doc = Nokogiri::HTML(html)
          rows = []

          doc.css('a[href*="/goods/detail/"]').each do |link|
            span = link.at_css("span")
            next if span.nil?

            price_text = span.text.strip
            next unless price_text.include?("円")
            next if price_text == "-" # table placeholder

            href = link["href"].to_s
            next if href.empty?

            raw_title = title_from_link(link)
            next if raw_title.empty?

            absolute = URI.join(HOST, href).to_s
            rows << {
              source: "diy_lab",
              raw_title: raw_title,
              raw_price: price_text,
              url: absolute
            }
            break if limit && rows.size >= limit
          end

          rows
        end

        private

        def title_from_link(link)
          dup = link.dup
          dup.css("span").remove
          dup.inner_html.split(%r{<br\s*/?>}i).first.to_s.gsub(/<[^>]+>/, "").strip
        end
      end
    end

    ADAPTERS = {
      "diy_lab" => DiyLab
    }.freeze
  end
end
