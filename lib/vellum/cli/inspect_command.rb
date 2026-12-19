# frozen_string_literal: true

require_relative "base"
require_relative "../tui/inspector"

module Vellum
  module CLI
    class InspectCommand < Base
      def execute
        if @args.empty?
          log_error("Usage: vellum inspect <circuit_file.rb>")
          return 1
        end

        circuit_path = @args.first
        log_info("Inspecting circuit: #{circuit_path}...")
        path = File.expand_path(circuit_path)
        unless File.file?(path)
          log_error("Circuit file not found: #{circuit_path}")
          return 1
        end

        begin
          circuit = load path
        rescue LoadError, SyntaxError => e
          log_error("Could not load circuit #{circuit_path}: #{e.message}")
          return 1
        end

        if circuit.is_a?(DSL::CompiledCircuit)
          TUI::Inspector.inspect_circuit(circuit.r1cs)
        else
          log_info("Circuit loaded.")
        end
        0
      end
    end
  end
end
