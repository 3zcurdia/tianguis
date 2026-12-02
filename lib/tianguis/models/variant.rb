# frozen_string_literal: true

module Tianguis
  class Variant
    attr_reader :name, :quantity, :unit

    def initialize(name)
      @name = name.to_s.strip.sub(/\.$/, '')
      @quantity, @unit = parse(name)
    end

    def to_h
      { name: name, quantity: quantity, unit: unit }
    end

    private

    def parse(value)
      text = value.to_s.downcase
      case text
      when /.*\s+de\s+(\d+)\skg/ then [Regexp.last_match(1).to_i, :kg]
      when /.*\s+de\s+(\d+)\s.*/ then [Regexp.last_match(1).to_i, :pc]
      when /tonelada/ then [1000, :kg]
      when /kilogramo/ then [1, :kg]
      when /ciento/ then [100, :pc]
      when /docena/ then [12, :pc]
      else [1, :pc]
      end
    end
  end
end
