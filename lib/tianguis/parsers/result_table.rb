# frozen_string_literal: true

module Tianguis
  module Parser
    class ResultTable < Base
      def table_header(col)
        page.xpath("//*[@id='tblResultados']/tr[1]/td[#{col}]").children.first&.text
      end

      def table
        page.css('#tblResultados tr').tap(&:shift)
      end
    end
  end
end
