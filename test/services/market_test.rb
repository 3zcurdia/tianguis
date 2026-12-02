# frozen_string_literal: true

require 'test_helper'

module Tianguis
  class MarketTest < Minitest::Test
    def test_list_count
      VCR.use_cassette('market_service') do
        assert_equal 49, Market.all.count
      end
    end

    def test_list_first_market
      VCR.use_cassette('market_service') do
        market = Market.all.first
        assert_equal 10, market[:id]
        assert_equal 'Aguascalientes', market[:state]
        assert_equal 'Centro Comercial Agropecuario de Aguascalientes', market[:name]
      end
    end

    def test_service_instance_list
      VCR.use_cassette('market_service') do
        service = Market.new
        assert_equal 49, service.list.count
      end
    end
  end
end
