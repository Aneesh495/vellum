# frozen_string_literal: true

require_relative "../test_helper"
require "open3"
require "rbconfig"
require "tmpdir"

# compile and inspect printed a LoadError backtrace when the circuit file
# was missing, and a SyntaxError backtrace when the file could not be parsed.
class TestCircuitFileErrors < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def run_vellum(*args)
    Open3.capture3(RbConfig.ruby, "-Ilib", "bin/vellum", *args, chdir: ROOT)
  end

  def test_compile_missing_circuit_reports_one_error
    _stdout, stderr, status = run_vellum("compile", "/tmp/vellum-missing-circuit.rb")
    refute status.success?
    refute_includes stderr, "LoadError"
    refute_match(/:\d+:in /, stderr)
    assert_includes stderr, "Circuit file not found: /tmp/vellum-missing-circuit.rb"
  end

  def test_inspect_missing_circuit_reports_one_error
    _stdout, stderr, status = run_vellum("inspect", "/tmp/vellum-missing-circuit.rb")
    refute status.success?
    refute_includes stderr, "LoadError"
    refute_match(/:\d+:in /, stderr)
    assert_includes stderr, "Circuit file not found: /tmp/vellum-missing-circuit.rb"
  end

  def test_compile_syntax_error_has_no_backtrace
    Dir.mktmpdir do |dir|
      path = File.join(dir, "broken.rb")
      File.write(path, "def broken(\n")
      _stdout, stderr, status = run_vellum("compile", path)
      refute status.success?
      refute_match(/from .*compile_command\.rb/, stderr)
      assert_includes stderr, "Could not load circuit"
      assert_includes stderr, "syntax error"
    end
  end

  def test_compile_example_still_succeeds
    stdout, stderr, status = run_vellum("compile", "examples/01_simple_arithmetic.rb")
    assert status.success?, stderr
    assert_includes stdout, "Circuit compiled successfully."
  end
end
