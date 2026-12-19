# frozen_string_literal: true

require_relative "base"
require_relative "../tui/circuit_visualizer"

module Vellum
  module CLI
    class CompileCommand < Base
      def execute
        if @args.empty?
          log_error("Usage: vellum compile <circuit_file.rb> [--dot output.dot]")
          return 1
        end

        circuit_path = @args.first
        dot_path = nil

        OptionParser.new do |opts|
          opts.on("--dot PATH", "Output Graphviz DOT topology") { |v| dot_path = v }
        end.parse!(@args[1..])

        if dot_path
          log_error("DOT export is not implemented; omit --dot to compile without a graph.")
          return 1
        end

        log_info("Compiling circuit: #{circuit_path}...")
        path = File.expand_path(circuit_path)
        unless File.file?(path)
          log_error("Circuit file not found: #{circuit_path}")
          return 1
        end

        begin
          load path
        rescue LoadError, SyntaxError => e
          log_error("Could not load circuit #{circuit_path}: #{e.message}")
          return 1
        end

        log_success("Circuit compiled successfully.")
        0
      end
    end
  end
end
