# frozen_string_literal: true

require 'test_helper'

module Tianguis
  class BaseServiceTest < Minitest::Test
    class DummyService < BaseService
      def path
        '/dummy'
      end
    end

    class StubResponse
      attr_reader :status, :body

      def initialize(status, body = nil)
        @status = status
        @body = body
      end
    end

    def test_initialize_compacts_nil_params
      service = DummyService.new(foo: 1, bar: nil)
      assert_equal({ foo: 1 }, service.params)
    end

    def test_uses_injected_connection_without_adding_it_to_params
      connection = Object.new
      service = DummyService.new(foo: 1, connection: connection)
      other_service = DummyService.new(connection: connection)

      assert_same connection, service.conn
      assert_same service.conn, other_service.conn
      assert_equal({ foo: 1 }, service.params)
    end

    def test_parser_not_implemented
      service = DummyService.new
      assert_raises(NotImplementedError) { service.parser }
    end

    def test_path_not_implemented
      assert_raises(NotImplementedError) { BaseService.new.path }
    end

    def test_url
      service = DummyService.new
      assert_equal 'http://www.economia-sniim.gob.mx/dummy', service.url
    end

    def test_body_raises_on_error_status
      service = DummyService.new
      service.stub(:request, StubResponse.new(500, '<html>error</html>')) do
        error = assert_raises(Tianguis::Error) { service.body }
        assert_match(/HTTP 500/, error.message)
        assert_match(%r{/dummy}, error.message)
      end
    end

    def test_body_returns_body_on_success
      service = DummyService.new
      service.stub(:request, StubResponse.new(200, 'ok')) do
        assert_equal 'ok', service.body
      end
    end

    def test_encode_body_passes_through_non_string_bodies
      service = DummyService.new
      assert_equal 42, service.send(:encode_body, 42)
    end
  end
end
