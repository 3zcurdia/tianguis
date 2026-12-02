# AGENTS.md

## Project
- Ruby gem (`tianguis`) that scrapes Mexico SNIIM market data (`http://www.economia-sniim.gob.mx/`).
- Entry point: `lib/tianguis.rb`; version in `lib/tianguis/version.rb`.
- Runtime deps: `faraday`, `nokogiri`. Tests: Minitest + VCR (`:faraday` hook).

## Commands
- Setup: `bin/setup` (runs `bundle install`).
- All tests: `bundle exec rake` or `bundle exec rake test`.
- Single test file: `bundle exec rake test TEST=test/services/fruits_weekly_summary_test.rb` or `ruby -Itest test/services/fruits_weekly_summary_test.rb`.
- Single test name: `bundle exec rake test TEST=test/services/fruits_weekly_summary_test.rb TESTOPTS="--name=/test_parse_price_table_count/"`.
- Console: `bin/console` (loads gem via Bundler, starts Pry with AwesomePrint).
- Install gem locally: `bundle exec rake install`. Release: bump `lib/tianguis/version.rb`, then `bundle exec rake release`.

## Architecture
- `lib/tianguis/services/`: fetch remote HTML. `BaseService` builds Faraday requests against `BASE_URL`; subclasses define `path`, `params` in `initialize`, and expose a `parser`.
- `lib/tianguis/parsers/`: parse HTML with Nokogiri. `Base` wraps HTML; `ResultTable` handles `#tblResultados`; concrete parsers (e.g. `FruitsWeekly`) extract domain data.
- `lib/tianguis/models/`: plain Ruby value objects (`Product`, `Variant`) with `to_h`/normalization logic.
- `lib/tianguis/services.rb`, `parsers.rb`, `models.rb` are explicit require barrels; add new classes there when extending.

## Conventions & Gotchas
- Files are `# frozen_string_literal: true`.
- CI (`.github/workflows/ruby.yml`) runs on push/PR: Ruby 3.3, 3.4 and 4.0, `bundle install`, `bundle exec rake`. Keep default rake task passing.
- RuboCop config exists (`.rubocop.yml`, target 3.3, 120 line length) but no RuboCop rake task; run manually if needed. `.reek.yml` is an auto-generated todo baseline, not a strict style gate.
- Tests use VCR cassettes in `test/fixtures/vcr_cassettes/`; service/network tests should wrap HTTP-dependent calls in `VCR.use_cassette(...)`. SimpleCov starts in `test/test_helper.rb`.
- Gem packaging is git-based (`git ls-files` in gemspec); new files must be tracked to be included in the gem.
- Price values are represented as integer cents (`cost_cents`, MXN) in parsed output.