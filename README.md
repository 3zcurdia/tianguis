# Tianguis

Fetch data from National Market Information System of Mexico (SNIIM - Sistema Nacional de Información de Mercados)
http://www.economia-sniim.gob.mx/

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'tianguis'
```

And then execute:

    $ bundle

Or install it yourself as:

    $ gem install tianguis

## Usage

### Fruits and vegetables scraper

Set up the scraper (`year`, `month` and `week` are required; `market_id` defaults to `100`):

```ruby
scraper = Tianguis::FruitsWeeklySummary.new(year: 2020, month: 1, week: 1)
```

Load products:

```ruby
scraper.products # => array of product hashes
```

Load the weekly price table:

```ruby
scraper.price_table
# => array of Tianguis::Parser::FruitsWeekly::TableRow
#    row.product   # => product hash
#    row.prices    # => [{ published_at: Date, cost_cents: Integer, currency: 'MXN' }, ...]
#    row.avg_price # => { cost_cents: Integer, currency: 'MXN' }
```

All prices are integer cents in MXN.

### Market list

```ruby
Tianguis::Market.all
# => [{ id: 10, state: 'Aguascalientes', name: 'Centro Comercial Agropecuario de Aguascalientes' }, ...]
```

### Weekly summary facade

```ruby
summary = Tianguis::Summary.build(year: 2019, month: 1, week: 1)
summary.price_table
summary.products
```

### Batch scraping

Service instances already memoize their request and parsed result. Reuse an instance when you need both `price_table` and `products`, and reuse a `Market` instance when calling `list` repeatedly.

For bulk jobs, inject the same Faraday connection into multiple services when your adapter supports pooling or persistent connections:

```ruby
connection = Faraday.new(
  url: Tianguis::BaseService::BASE_URL,
  request: { timeout: 30, open_timeout: 10 }
)

summary = Tianguis::FruitsWeeklySummary.new(
  year: 2019, month: 1, week: 1, connection: connection
)
market = Tianguis::Market.new(connection: connection)
```

Use one service instance per worker and keep concurrency bounded and conservative—start with two to four workers and rate-limit requests to SNIIM.

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake test` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and tags, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/3zcurdia/tianguis. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [Contributor Covenant](http://contributor-covenant.org) code of conduct.

## Code of Conduct

Everyone interacting in the Tianguis project’s codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/3zcurdia/tianguis/blob/master/CODE_OF_CONDUCT.md).
