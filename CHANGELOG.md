# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.1] - 2026-12-02

### Changed

- Optimized the weekly price parser by resolving each date header once and
  reading row cells once instead of repeating XPath lookups.
- Added optional Faraday connection injection for batch scraping, with usage
  guidance for reusable instances and bounded concurrency.

## [0.2.0] - 2026-12-02

### Added

- `Tianguis::Error` is raised when SNIIM responds with a non-2xx status, so
  callers can tell a failed fetch apart from a period with no data.
- `FruitsWeeklySummary` exposes `year`, `month`, `week` and `market_id`
  readers.

### Changed

- **Breaking:** `FruitsWeeklySummary.new` and `Summary.build` now require
  `year:`, `month:` and `week:` arguments. The previous defaults silently
  requested October (`month: 10`) regardless of the current date.
- Price text is parsed with `BigDecimal`, so conversions to integer cents are
  exact.
- `Variant#name` strips only a trailing period, preserving decimal names such
  as `Caja 1.5 kg`.
- Rows whose date header cannot be parsed are skipped instead of emitting
  prices with `published_at: nil`.
- The weekly average price no longer claims `unit: :kg`, which was wrong for
  products sold by piece.
- `bigdecimal` is now a runtime dependency (it is a bundled gem on Ruby 4.0).
- Corrected the gemspec summary typo.

### Fixed

- Prices were converted through floating-point arithmetic, which misparsed
  about 7% of two-decimal values by one cent (for example `0.29` became 28
  cents).
- CI used the deprecated `actions/setup-ruby`, which ignored
  `bundler-cache`, so no job ever installed gems and the whole matrix failed
  with `Bundler::GemNotFound`.
