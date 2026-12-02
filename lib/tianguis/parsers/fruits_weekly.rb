# frozen_string_literal: true

module Tianguis
  module Parser
    class FruitsWeekly < ResultTable
      TableRow = Struct.new(:product, :prices, :avg_price)
      PRICE_COLUMNS = (5..9)
      AVERAGE_COLUMN = 10

      def initialize(html:, year:, month:, week:)
        super(html: html)
        @year = year
        @month = month
        @week = week
      end

      def price_table
        category = nil
        product = nil
        @price_table ||= table.each_with_object([]) do |row, rows|
          if row.css('.encabTIP2').any?
            category = row.text.strip.downcase
            next
          end

          product = if row.xpath('td[1]').text.strip == '-'
                      add_variant(row, product)
                    else
                      create_product(row, category)
                    end
          next unless product

          rows << TableRow.new(product.to_h, create_prices(row), avg_price(row))
        end
      end

      def products
        @products ||= price_table.map(&:product)
      end

      private

      attr_reader :year, :month, :week

      def create_product(row, kind)
        Product.new do |product|
          product.category = :agricultural
          product.kind = kind
          product.name = row.xpath('td[1]').text.strip
          product.quality = row.xpath('td[2]').text
          product.variant = row.xpath('td[3]').text
          product.state = row.xpath('td[4]').text.strip
        end
      end

      def add_variant(row, product)
        product.variant = row.xpath('td[3]').text
        product.state = row.xpath('td[4]').text.strip
        product
      end

      def create_prices(item)
        PRICE_COLUMNS.map do |day|
          price = parse_cents(item.xpath("td[#{day}]").text)
          next if price.zero?

          published_at = date(day)
          next unless published_at

          {
            published_at: published_at,
            cost_cents: price,
            currency: 'MXN'
          }
        end.compact
      end

      def avg_price(item)
        {
          cost_cents: parse_cents(item.xpath("td[#{AVERAGE_COLUMN}]").text),
          currency: 'MXN'
        }
      end

      def date(day)
        header = table_header(day)
        return unless header

        day_value, month_value = header.split('/')
        month_number = months[month_value.to_s.downcase.to_sym]
        return unless month_number

        Date.new(current_year(month_number), month_number, day_value.to_i)
      end

      def current_year(current_month)
        if current_month == 12 && month == 1
          year - 1
        elsif current_month == 1 && month == 12
          year + 1
        else
          year
        end
      end

      def months
        @months ||= {
          ene: 1,
          feb: 2,
          mar: 3,
          abr: 4,
          may: 5,
          jun: 6,
          jul: 7,
          ago: 8,
          sep: 9,
          oct: 10,
          nov: 11,
          dic: 12
        }.freeze
      end
    end
  end
end
