# frozen_string_literal: true

require_relative "lib/diys/version"

Gem::Specification.new do |spec|
  spec.name = "diys"
  spec.version = Diys::VERSION
  spec.summary = "DIY wood materials master — ELT pipeline and normalized YAML"
  spec.description = "Extract raw product text from DIY e-commerce sites, transform with LLM into category-split YAML."
  spec.authors = ["ODYU"]
  spec.license = "MIT"
  spec.homepage = "https://github.com/odyu/diys"

  spec.files = Dir["lib/**/*", "README.md", "AGENTS.md", "LICENSE", "Rakefile", "diys.gemspec"]
  spec.require_paths = ["lib"]

  spec.add_dependency "faraday", ">= 2.0"
  spec.add_dependency "nokogiri", ">= 1.15"

  spec.add_development_dependency "dotenv", ">= 3.0"
  spec.add_development_dependency "rake", ">= 13.0"
end
