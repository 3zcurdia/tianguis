# frozen_string_literal: true

module Tianguis
  class BaseService
    attr_reader :params

    BASE_URL = 'http://www.economia-sniim.gob.mx'

    def initialize(**args)
      @params = args.compact
    end

    def conn
      @conn ||= Faraday.new(
        url: BASE_URL,
        request: { timeout: 30, open_timeout: 10 }
      )
    end

    def request
      conn.get(path, params)
    end

    def url
      BASE_URL + path
    end

    def body
      @body ||= begin
        response_body = request.body
        if response_body.respond_to?(:force_encoding)
          encoded = response_body.force_encoding('UTF-8')
          encoded.valid_encoding? ? encoded : encoded.scrub
        else
          response_body
        end
      end
    end

    def parser
      raise NotImplementedError, 'Parser has not been implemented'
    end

    def path
      raise NotImplementedError, 'Path has not been implemented'
    end
  end
end
