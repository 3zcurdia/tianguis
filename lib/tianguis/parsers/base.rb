# frozen_string_literal: true

module Tianguis
  module Parser
    class Base
      attr_reader :html

      def initialize(html:)
        @html = html
      end

      def page
        @page ||= Nokogiri::HTML(html.to_s)
      end

      def parse_cents(text)
        value = text.to_s.strip
        return 0 unless value.match?(/\A-?\d+(?:\.\d+)?\z/)

        (BigDecimal(value) * 100).to_i
      end
    end
  end
end
