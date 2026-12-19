# frozen_string_literal: true

require_relative "../test_helper"
require "open3"
require "rbconfig"

# `vellum bench` exited 1 with "uninitialized constant
# Vellum::CLI::BenchCommand::Curves" before printing any benchmark.
class TestBenchCommand < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_bench_runs_every_benchmark
    stdout, stderr, status = Open3.capture3(
      RbConfig.ruby, "-Ilib", "bin/vellum", "bench", chdir: ROOT
    )
    assert status.success?, "vellum bench failed: #{stderr}"
    assert_includes stdout, "BN254 G1 Scalar Mul:"
    assert_includes stdout, "All benchmarks completed successfully."
  end
end
