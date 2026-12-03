# frozen_string_literal: true

module Tianguis
  class FruitsWeeklySummary < BaseService
    attr_reader :year, :month, :week, :market_id

    def initialize(year:, month:, week:, market_id: 100, connection: nil)
      @year = year
      @month = month
      @week = week
      @market_id = market_id
      super(Anio: year, Mes: month, Semana: week, DestinoId: market_id, connection: connection)
    end

    def path
      '/nuevo/Consultas/MercadosNacionales/PreciosDeMercado/Agricolas/ResultadoConsultaSemanalFrutasYHortalizas.aspx'
    end

    def parser
      @parser ||= Parser::FruitsWeekly.new(html: body, year: year, month: month, week: week)
    end

    def price_table
      parser.price_table
    end

    def products
      parser.products
    end
  end
end
