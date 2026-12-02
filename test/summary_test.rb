# frozen_string_literal: true

require 'test_helper'

module Tianguis
  class SummaryTest < Minitest::Test
    def test_build
      VCR.use_cassette('fruits_weekly_summary_service') do
        summary = Summary.build(year: 2019, month: 1, week: 1)
        assert_equal 71, summary.price_table.count
      end
    end
  end
end
