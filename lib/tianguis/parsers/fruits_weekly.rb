# frozen_string_literal: true

module Tianguis
  module Parser
    class FruitsWeekly < ResultTable
      TableRow = Struct.new(:product, :prices, :avg_price)
      PRICE_COLUMNS = (5..9)
      AVERAGE_COLUMN = 10
      MONTHS = {
        ene: 1, feb: 2, mar: 3, abr: 4, may: 5, jun: 6,
        jul: 7, ago: 8, sep: 9, oct: 10, nov: 11, dic: 12
      }.freeze

      def initialize(html:, year:, month:, week:)
        super(html: html)
        @year = year
        @month = month
        @week = week
      end

      def price_table
        category = nil
        product = nil
        @price_table ||= table.filter_map do |row|
          new_category = category_for(row)
          if new_category
            category = new_category
            next
          end

          cells = row.xpath('td')
          product = product_from_row(cells, product, category)
          next unless product

          TableRow.new(product.to_h, create_prices(cells), avg_price(cells))
        end
      end

      def products
        @products ||= price_table.map(&:product)
      end

      private

      attr_reader :year, :month, :week

      def category_for(row)
        return unless row.css('.encabTIP2').any?

        row.text.strip.downcase
      end

      def product_from_row(cells, product, category)
        if cells.first&.text.to_s.strip == '-'
          add_variant(cells, product)
        else
          create_product(cells, category)
        end
      end

      def create_product(cells, kind)
        Product.new do |product|
          product.category = :agricultural
          product.kind = kind
          product.name = cell_text(cells, 1).strip
          product.quality = cell_text(cells, 2)
          product.variant = cell_text(cells, 3)
          product.state = cell_text(cells, 4).strip
        end
      end

      def add_variant(cells, product)
        product.variant = cell_text(cells, 3)
        product.state = cell_text(cells, 4).strip
        product
      end

      def create_prices(cells)
        PRICE_COLUMNS.filter_map do |day|
          price = parse_cents(cell_text(cells, day))
          next if price.zero?

          published_at = date(day)
          next unless published_at

          {
            published_at: published_at,
            cost_cents: price,
            currency: 'MXN'
          }
        end
      end

      def avg_price(cells)
        {
          cost_cents: parse_cents(cell_text(cells, AVERAGE_COLUMN)),
          currency: 'MXN'
        }
      end

      def cell_text(cells, column)
        cells[column - 1]&.text.to_s
      end

      def date(day)
        @dates ||= PRICE_COLUMNS.to_h { |column| [column, build_date(column)] }
        @dates.fetch(day, nil)
      end

      def build_date(day)
        header = table_header(day)
        return unless header

        day_value, month_value = header.split('/')
        month_number = MONTHS[month_value.to_s.downcase.to_sym]
        return unless month_number

        Date.new(current_year(month_number), month_number, day_value.to_i)
      end

      def current_year(current_month)
        return year - 1 if current_month == 12 && month == 1
        return year + 1 if current_month == 1 && month == 12

        year
      end
    end
  end
end
