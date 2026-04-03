# frozen_string_literal: true

require "faraday"
require "fileutils"
require "json"
require "time"

module Diys
  module Scraper
    # Shared HTTP for adapters. Each request is preceded by a fixed delay (site manners).
    class Base
      USER_AGENT = "DIYS-Data-Bot (+https://github.com/odyu/diys)".freeze

      class << self
        def connection
          @connection ||= Faraday.new do |f|
            f.options.timeout = 60
            f.options.open_timeout = 15
            f.headers["User-Agent"] = USER_AGENT
            f.headers["Accept"] = "text/html,application/xhtml+xml"
            f.headers["Accept-Language"] = "ja,en;q=0.9"
          end
        end

        # @param url [String] absolute URL
        # @return [String] response body
        def fetch(url)
          sleep(2)
          response = connection.get(url)
          raise "GET #{url} failed: HTTP #{response.status}" unless response.success?

          response.body
        end

        # Writes Extract output under data/raw/<source_key>/YYYYMMDD.json
        # @param source_key [String] e.g. "diy_lab"
        # @param items [Array<Hash>] list of dumb hashes (no normalization)
        # @param project_root [String] repository root
        # @return [String] path written
        def save_raw_json(source_key:, items:, project_root:)
          date = Time.now.strftime("%Y%m%d")
          dir = File.join(project_root, "data", "raw", source_key)
          FileUtils.mkdir_p(dir)
          path = File.join(dir, "#{date}.json")
          payload = {
            "scraped_at" => Time.now.utc.iso8601,
            "source_key" => source_key,
            "items" => items
          }
          File.write(path, JSON.pretty_generate(payload))
          path
        end
      end

      def fetch(url)
        self.class.fetch(url)
      end
    end
  end
end
