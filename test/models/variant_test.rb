# frozen_string_literal: true

require 'test_helper'

module Tianguis
  class VariantTest < Minitest::Test
    def test_parse_raw_kg
      presentation = Tianguis::Variant.new('caja de 23 kg')
      assert_equal 23, presentation.quantity
      assert_equal :kg, presentation.unit
    end

    def test_parse_raw_pc
      presentation = Tianguis::Variant.new('caja de 23 piezas')
      assert_equal 23, presentation.quantity
      assert_equal :pc, presentation.unit
    end

    def test_parse_kg
      presentation = Tianguis::Variant.new('Kilogramo')
      assert_equal 1, presentation.quantity
      assert_equal :kg, presentation.unit
    end

    def test_parse_kg_humanized
      presentation = Tianguis::Variant.new('Por Kilogramo')
      assert_equal 1, presentation.quantity
      assert_equal :kg, presentation.unit
    end

    def test_parse_dozen
      presentation = Tianguis::Variant.new('Docena')
      assert_equal 12, presentation.quantity
      assert_equal :pc, presentation.unit
    end

    def test_parse_piece
      presentation = Tianguis::Variant.new('Pieza')
      assert_equal 1, presentation.quantity
      assert_equal :pc, presentation.unit
    end

    def test_parse_piece_humanized
      presentation = Tianguis::Variant.new('Por Pieza')
      assert_equal 1, presentation.quantity
      assert_equal :pc, presentation.unit
    end

    def test_parse_tonelada
      presentation = Tianguis::Variant.new('Tonelada')
      assert_equal 1000, presentation.quantity
      assert_equal :kg, presentation.unit
    end

    def test_parse_ciento
      presentation = Tianguis::Variant.new('Ciento')
      assert_equal 100, presentation.quantity
      assert_equal :pc, presentation.unit
    end

    def test_parse_unknown_defaults
      presentation = Tianguis::Variant.new('Bulto')
      assert_equal 1, presentation.quantity
      assert_equal :pc, presentation.unit
    end

    def test_name_strips_trailing_period
      presentation = Tianguis::Variant.new('Caja de 9 kg.')
      assert_equal 'Caja de 9 kg', presentation.name
    end

    def test_name_keeps_decimal_separator
      presentation = Tianguis::Variant.new('Caja 1.5 kg')
      assert_equal 'Caja 1.5 kg', presentation.name
    end
  end
end
