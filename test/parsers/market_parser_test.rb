# frozen_string_literal: true

require 'test_helper'

module Tianguis
  class MarketParserTest < Minitest::Test
    HTML = <<~HTML
      <select id="ddlDestinoInfEsp">
        <option value="0">Selecciona</option>
        <option value="10">Aguascalientes: Centro Comercial Agropecuario de Aguascalientes</option>
        <option value="11">Jalisco: Mercado de Abastos</option>
        <option value="12">Sin separador</option>
      </select>
    HTML

    def test_list_skips_placeholder_and_parses_rows
      list = Parser::Market.new(html: HTML).list
      assert_equal(
        [
          { id: 10, state: 'Aguascalientes', name: 'Centro Comercial Agropecuario de Aguascalientes' },
          { id: 11, state: 'Jalisco', name: 'Mercado de Abastos' },
          { id: 12, state: 'Sin separador', name: '' }
        ],
        list
      )
    end

    def test_empty_page_returns_empty_list
      assert_empty Parser::Market.new(html: '<html></html>').list
    end
  end
end
