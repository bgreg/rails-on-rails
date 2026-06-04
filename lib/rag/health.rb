require "net/http"
require "shellwords"

module Rag
  module Health
    SERVICES = [
      { key: "postgres", label: "Postgres" },
      { key: "ollama", label: "Ollama" },
      { key: "sidecar", label: "Code sidecar" }
    ].freeze

    DISK_WARN_GB = 15
    DISK_CRIT_GB = 5

    def self.snapshot
      {
        services: {
          "postgres" => timed("PostgreSQL + pgvector") { postgres_up? },
          "ollama" => timed("#{Rag::Config.text_embed_model} · #{Rag::Config.chat_model}") do
            http_up?("#{Rag::Config.ollama_base}/api/version")
          end,
          "sidecar" => timed(Rag::Config.code_embed_model) do
            http_up?("#{Rag::Config.code_embed_base}/api/tags")
          end
        },
        disk: disk,
        corpus: corpus
      }
    end

    def self.timed(model)
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      up = yield
      ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1000).round
      { up: up, ms: ms, model: model }
    end

    def self.postgres_up?
      ActiveRecord::Base.connection.select_value("SELECT 1") == 1
    rescue StandardError
      false
    end

    def self.http_up?(url)
      uri = URI(url)
      Net::HTTP.start(uri.host, uri.port, open_timeout: 1.5, read_timeout: 1.5) do |http|
        http.get(uri.request_uri).is_a?(Net::HTTPSuccess)
      end
    rescue StandardError
      false
    end

    def self.disk
      row = `df -Pk #{Rails.root.to_s.shellescape} 2>/dev/null`.lines.last.to_s.split
      free_gb = (row[3].to_i / 1024.0 / 1024.0).round
      level = if free_gb < DISK_CRIT_GB then "crit"
      elsif free_gb < DISK_WARN_GB then "warn"
      else "ok"
      end
      { free_gb: free_gb, level: level }
    rescue StandardError
      { free_gb: nil, level: "unknown" }
    end

    def self.corpus
      { chunks: Rag::Chunk.count, versions: Rag::Chunk.distinct.pluck(:library_version).compact.sort }
    rescue StandardError
      { chunks: 0, versions: [] }
    end
  end
end
