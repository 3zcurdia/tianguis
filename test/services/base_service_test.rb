# frozen_string_literal: true

require 'test_helper'

module Tianguis
  class BaseServiceTest < Minitest::Test
    class DummyService < BaseService
      def path
        '/dummy'
      end
    end

    def test_initialize_compacts_nil_params
      service = DummyService.new(foo: 1, bar: nil)
      assert_equal({ foo: 1 }, service.params)
    end

    def test_parser_not_implemented
      service = DummyService.new
      assert_raises(NotImplementedError) { service.parser }
    end

    def test_url
      service = DummyService.new
      assert_equal 'http://www.economia-sniim.gob.mx/dummy', service.url
    end
  end
end
