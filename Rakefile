# frozen_string_literal: true

require "dotenv/load"
require_relative "lib/diys"

namespace :pipeline do
  desc "Extract raw JSON using an adapter (default: diy_lab). Limit via DIYS_EXTRACT_LIMIT (default 8)."
  task :extract, [:adapter] do |_t, args|
    adapter = (args.adapter || ENV.fetch("DIYS_ADAPTER", "diy_lab")).to_s
    klass = Diys::Scraper::ADAPTERS[adapter]
    raise "Unknown adapter: #{adapter} (known: #{Diys::Scraper::ADAPTERS.keys.join(', ')})" unless klass

    limit = ENV["DIYS_EXTRACT_LIMIT"]&.to_i
    limit = 8 if limit.nil? || limit <= 0

    root = File.expand_path(__dir__)
    items = klass.scrape_list(limit: limit)
    path = Diys::Scraper::Base.save_raw_json(source_key: adapter, items: items, project_root: root)
    puts "Wrote #{items.size} rows -> #{path}"
  end

  desc "Transform newest raw JSON under data/raw into category YAML under data/materials (merge by id). Needs GEMINI_API_KEY or GOOGLE_API_KEY."
  task :transform do
    root = File.expand_path(__dir__)
    summary = Diys::Pipeline::LlmTransformer.run!(project_root: root)
    puts "Raw: #{summary['raw']}"
    puts "Wrote:"
    summary["wrote"].each { |p| puts "  #{p}" }
  end

  desc "Run extract then transform. Usage: rake pipeline:run_all[diy_lab]"
  task :run_all, [:adapter] do |_t, args|
    Rake::Task["pipeline:extract"].tap(&:reenable).invoke(args.adapter)
    Rake::Task["pipeline:transform"].tap(&:reenable).invoke
  end
end
