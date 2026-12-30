# frozen_string_literal: true
require "json"
require "fileutils"
require_relative "../lib/vellum"
require_relative "../lib/vellum/algebra/prime_field"
require_relative "../lib/vellum/algebra/polynomial"
include Vellum::Algebra

examples = [
  ["quadratic-linear", [1, 2, 1], [2, 1]],
  ["cubic-square", [3, 0, 0, 1], [0, 0, 3]],
  ["constant-zero", [3], [0]],
  ["linear-pair", [4, 1], [2, 3]]
]
entries = [5, 7, 11].flat_map do |prime|
  field = PrimeField.new(prime)
  examples.map do |id, ac, bc|
    a = Polynomial.new(field, ac)
    b = Polynomial.new(field, bc)
    product = a * b
    rows = (0...prime).map do |x|
      va = a.evaluate(x).to_i
      vb = b.evaluate(x).to_i
      vp = product.evaluate(x).to_i
      raise "native multiplication identity mismatch" unless vp == (va * vb) % prime
      [x, va, vb, vp]
    end
    { id: id, prime: prime, a: a.coeffs.map(&:to_i), b: b.coeffs.map(&:to_i),
      product: product.coeffs.map(&:to_i), rows: rows }
  end
end
FileUtils.mkdir_p("build-polynomial")
File.write("build-polynomial/cases.json", JSON.pretty_generate(entries) + "\n")
puts "Verified #{entries.sum { |entry| entry[:rows].length }} native Ruby polynomial evaluation/multiplication rows."
