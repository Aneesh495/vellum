# frozen_string_literal: true

require_relative "../test_helper"
require "vellum/algebra/prime_field"
require "vellum/algebra/interpolation"
require "vellum/algebra/evaluation_domain"

class TestBatchInterpolation < Minitest::Test
  class CountingField < Vellum::Algebra::PrimeField
    attr_accessor :inverse_calls

    def initialize
      super(97)
      @inverse_calls = 0
    end

    def generator
      element(5)
    end

    def inv(value)
      @inverse_calls += 1
      super
    end
  end

  def setup
    @field = CountingField.new
    @interpolation = Vellum::Algebra::Interpolation
  end

  # Independent integer arithmetic: literal basis products and Fermat reciprocal
  # over the small prime field, avoiding production interpolation/inverse calls.
  def basis(xs, x, i)
    return x == xs[i] ? 1 : 0 if xs.include?(x)

    numerator = 1
    denominator = 1
    xs.each_with_index do |sample, j|
      next if i == j

      numerator = numerator * (x - sample) % 97
      denominator = denominator * (xs[i] - sample) % 97
    end
    numerator * denominator.pow(95, 97) % 97
  end

  def test_barycentric_values_use_three_inversions_independent_of_sample_count
    [1, 2, 4, 8, 16].each do |n|
      xs = (1..n).to_a
      ys = xs.map { |x| (3*x*x + 7*x + 2) % 97 }
      [0, 1, n, 32, 95].uniq.each do |x|
        @field.inverse_calls = 0
        actual = @interpolation.barycentric_evaluate(xs.map { |v| @field.element(v) },
          ys.map { |v| @field.element(v) }, @field.element(x), @field)
        expected = xs.each_index.sum { |i| ys[i] * basis(xs, x, i) } % 97
        assert_equal expected, actual.to_i
        assert_equal(xs.include?(x) ? 0 : 3, @field.inverse_calls)
      end
    end
  end

  def test_domain_basis_batch_matches_literal_products_and_zero_work_at_domain_points
    [1, 2, 4, 8, 16, 32].each do |n|
      domain = Vellum::Algebra::EvaluationDomain.new(@field, n)
      xs = domain.elements.map(&:to_i)
      (0...97).each do |x|
        @field.inverse_calls = 0
        actual = domain.evaluate_all_lagrange_at_point(@field.element(x))
        assert_equal xs.each_index.map { |i| basis(xs, x, i) }, actual.map(&:to_i)
        assert_equal(xs.include?(x) ? 0 : 2, @field.inverse_calls)
      end
    end
  end

  def test_batch_inverse_empty_and_zero_contract
    assert_equal [], @interpolation.batch_inverse([], @field)
    assert_equal 0, @field.inverse_calls
    ary = [2, 5, 9, 17].map { |v| @field.element(v) }
    assert_equal [49, 39, 54, 40], @interpolation.batch_inverse(ary, @field).map(&:to_i)
    assert_equal 1, @field.inverse_calls
    assert_raises(ZeroDivisionError) { @interpolation.batch_inverse([@field.one, @field.zero], @field) }
  end
end
