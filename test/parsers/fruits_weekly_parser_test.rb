# frozen_string_literal: true

require 'test_helper'
require 'date'

module Tianguis
  module FruitsWeeklyParserFixtures
    HTML = <<~HTML
      <table id="tblResultados">
        <tr>
          <td></td><td></td><td></td><td></td>
          <td>31/dic</td><td>01/ene</td><td>02/ene</td><td>03/ene</td><td>04/ene</td><td>Promedio</td>
        </tr>
        <tr><td class="encabTIP2" colspan="10">Frutas</td></tr>
        <tr>
          <td>Aguacate Hass</td><td>Primera</td><td>Caja de 9 kg.</td><td>Michoacán</td>
          <td>34.00</td><td>32.00</td><td>0.00</td><td>32.00</td><td>32.00</td><td>36.11</td>
        </tr>
        <tr>
          <td>-</td><td></td><td>Caja 1.5 kg</td><td>Jalisco</td>
          <td>0.29</td><td>1.13</td><td>2.01</td><td>0.00</td><td>0.00</td><td>0.00</td>
        </tr>
      </table>
    HTML

    BAD_DATES_HTML = <<~HTML
      <table id="tblResultados">
        <tr>
          <td></td><td></td><td></td><td></td>
          <td></td><td>s/d</td><td>s/d</td><td>s/d</td><td>s/d</td><td>Promedio</td>
        </tr>
        <tr>
          <td>Producto</td><td>Primera</td><td>Caja</td><td>Estado</td>
          <td>10.00</td><td>5.00</td><td>0.00</td><td>0.00</td><td>0.00</td><td>10.00</td>
        </tr>
        <tr>
          <td>Producto 2</td><td>Primera</td><td>Caja</td><td>Estado</td>
          <td>10.00</td><td>10.00</td><td>10.00</td><td>10.00</td><td>10.00</td><td>10.00</td>
        </tr>
      </table>
    HTML
  end

  class FruitsWeeklyParserTest < Minitest::Test
    include FruitsWeeklyParserFixtures

    def parser(html: HTML, year: 2019, month: 1, week: 1)
      Parser::FruitsWeekly.new(html: html, year: year, month: month, week: week)
    end

    def test_price_table_structure
      table = parser.price_table
      assert_equal 2, table.count
      assert_instance_of Parser::FruitsWeekly::TableRow, table.first
    end

    def test_product_row
      product = parser.price_table.first.product
      assert_equal 'Aguacate Hass', product[:name]
      assert_equal 'Michoacán', product[:state]
      assert_equal 'frutas', product[:kind]
      assert_equal :agricultural, product[:category]
      assert_equal 1, product[:quality]
      assert_equal({ name: 'Caja de 9 kg', quantity: 9, unit: :kg }, product[:variant])
    end

    def test_variant_row_updates_last_product
      row = parser.price_table.last
      assert_equal 'Aguacate Hass', row.product[:name]
      assert_equal({ name: 'Caja 1.5 kg', quantity: 1, unit: :pc }, row.product[:variant])
      assert_equal 'Jalisco', row.product[:state]
    end

    def test_prices_skip_zero_and_parse_cents_exactly
      prices = parser.price_table.first.prices
      assert_equal([3400, 3200, 3200, 3200], prices.map { |price| price[:cost_cents] })
    end

    def test_prices_parse_fractional_cents_exactly
      # Regression: float math misparsed 0.29, 1.13 and 2.01 one cent low.
      prices = parser.price_table.last.prices
      assert_equal([29, 113, 201], prices.map { |price| price[:cost_cents] })
    end

    def test_price_dates_roll_back_to_previous_year_in_january
      dates = parser.price_table.first.prices.map { |price| price[:published_at] }
      assert_equal(
        [Date.new(2018, 12, 31), Date.new(2019, 1, 1), Date.new(2019, 1, 3), Date.new(2019, 1, 4)],
        dates
      )
    end

    def test_price_dates_roll_forward_to_next_year_in_december
      dates = parser(month: 12, year: 2019).price_table.first.prices.map { |price| price[:published_at] }
      assert_equal Date.new(2019, 12, 31), dates.first
      assert_equal Date.new(2020, 1, 1), dates[1]
    end

    def test_avg_price_has_no_unit
      avg_price = parser.price_table.first.avg_price
      assert_equal 3611, avg_price[:cost_cents]
      assert_equal 'MXN', avg_price[:currency]
      refute avg_price.key?(:unit), 'average price does not claim a unit'
    end

    def test_products
      products = parser.products
      assert_equal 2, products.count
      assert_equal(['Aguacate Hass', 'Aguacate Hass'], products.map { |product| product[:name] })
    end

    def test_resolves_each_price_header_once
      subject = parser
      header_queries = []
      subject.define_singleton_method(:table_header) do |column|
        header_queries << column
        super(column)
      end
      subject.price_table

      assert_equal [5, 6, 7, 8, 9], header_queries
    end

    def test_caches_invalid_price_headers_as_nil
      subject = parser(html: BAD_DATES_HTML)
      header_queries = []
      subject.define_singleton_method(:table_header) do |column|
        header_queries << column
        super(column)
      end
      price_table = subject.price_table

      assert_empty price_table.first.prices
      assert_empty price_table.last.prices
      assert_equal [5, 6, 7, 8, 9], header_queries
    end

    def test_skips_prices_when_date_headers_are_unparseable
      row = parser(html: BAD_DATES_HTML).price_table.first
      assert_empty row.prices
      assert_equal 1000, row.avg_price[:cost_cents]
    end

    def test_empty_table_returns_empty_price_table
      assert_empty parser(html: '<table id="tblResultados"></table>').price_table
    end
  end
end
