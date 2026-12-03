# frozen_string_literal: true

module Tianguis
  class BaseService
    attr_reader :params

    BASE_URL = 'http://www.economia-sniim.gob.mx'

    def initialize(connection: nil, **args)
      @params = args.compact
      @conn = connection
    end

    def conn
      @conn ||= Faraday.new(
        url: BASE_URL,
        request: { timeout: 30, open_timeout: 10 }
      )
    end

    def request
      @request ||= conn.get(path, params)
    end

    def url
      BASE_URL + path
    end

    def body
      @body ||= begin
        assert_success!
        encode_body(request.body)
      end
    end

    def parser
      raise NotImplementedError, 'Parser has not been implemented'
    end

    def path
      raise NotImplementedError, 'Path has not been implemented'
    end

    private

    def assert_success!
      status = request.status.to_i
      return if status.between?(200, 299)

      raise Error, "SNIIM returned HTTP #{status} for #{url}"
    end

    def encode_body(response_body)
      return response_body unless response_body.respond_to?(:force_encoding)

      encoded = response_body.dup.force_encoding('UTF-8')
      encoded.valid_encoding? ? encoded : encoded.scrub
    end
  end
end
