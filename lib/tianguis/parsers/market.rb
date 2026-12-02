# frozen_string_literal: true

module Tianguis
  module Parser
    class Market < Base
      def table
        page.css('#ddlDestinoInfEsp option').tap(&:shift)
      end

      def list
        table.map do |row|
          state, name = row.text.split(': ', 2)
          {
            id: row.attributes['value']&.value&.to_i,
            state: state.to_s.strip,
            name: name.to_s.strip
          }
        end
      end
    end
  end
end
