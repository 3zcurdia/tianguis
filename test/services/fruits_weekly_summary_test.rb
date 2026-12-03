# frozen_string_literal: true

require 'test_helper'
require 'date'

module Tianguis
  class FruitsWeeklySummaryTest < Minitest::Test
    def service
      @service ||= FruitsWeeklySummary.new(year: 2019, month: 1, week: 1)
    end

    def test_parse_price_table_count
      VCR.use_cassette('fruits_weekly_summary_service') do
        assert_equal 71, service.price_table.count
      end
    end

    def test_parse_first_price_table_product
      VCR.use_cassette('fruits_weekly_summary_service') do
        product = service.price_table.first.product
        assert_equal 'Aguacate Hass', product[:name]
        assert_equal 'Michoacán', product[:state]
        assert_equal 1, product[:quality]
      end
    end

    def test_parse_last_price_table_product
      VCR.use_cassette('fruits_weekly_summary_service') do
        product = service.price_table.last.product
        assert_equal 'Chile Pasilla', product[:name]
        assert_equal 'Zacatecas', product[:state]
        assert_equal 1, product[:quality]
      end
    end

    def test_parse_first_price_table_prices
      VCR.use_cassette('fruits_weekly_summary_service') do
        prices = service.price_table.first.prices
        assert_equal([340_00, 320_00, 320_00, 320_00], prices.map { |x| x[:cost_cents] })
      end
    end

    def test_parse_first_price_table_prices_dates
      VCR.use_cassette('fruits_weekly_summary_service') do
        prices = service.price_table.first.prices
        assert_equal(Date.new(2018, 12, 31), prices.first[:published_at])
        assert_equal(Date.new(2019, 1, 4), prices.last[:published_at])
      end
    end

    def test_parse_last_price_table_prices
      VCR.use_cassette('fruits_weekly_summary_service') do
        prices = service.price_table.last.prices
        assert_equal([70_00, 70_00, 70_00, 70_00], prices.map { |x| x[:cost_cents] })
      end
    end

    def test_parse_last_price_table_prices_dates
      VCR.use_cassette('fruits_weekly_summary_service') do
        prices = service.price_table.last.prices
        assert_equal(Date.new(2018, 12, 31), prices.first[:published_at])
        assert_equal(Date.new(2019, 1, 4), prices.last[:published_at])
      end
    end

    def test_parse_products_count
      VCR.use_cassette('fruits_weekly_summary_service') do
        assert_equal 71, service.products.count
      end
    end

    def test_parse_first_price_table_avg_price
      VCR.use_cassette('fruits_weekly_summary_service') do
        avg_price = service.price_table.first.avg_price
        assert_equal 36_11, avg_price[:cost_cents]
        assert_equal 'MXN', avg_price[:currency]
      end
    end

    def test_requires_date_arguments
      assert_raises(ArgumentError) { FruitsWeeklySummary.new }
    end

    def test_accepts_injected_connection
      connection = Object.new
      summary = FruitsWeeklySummary.new(year: 2019, month: 1, week: 1, connection: connection)

      assert_same connection, summary.conn
      assert_equal({ Anio: 2019, Mes: 1, Semana: 1, DestinoId: 100 }, summary.params)
    end

    def test_exposes_query_attributes
      assert_equal 2019, service.year
      assert_equal 1, service.month
      assert_equal 1, service.week
      assert_equal 100, service.market_id
    end
  end
end
