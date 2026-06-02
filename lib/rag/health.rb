require "net/http"

module Rag
  module Health
    SERVICES = [
      { key: "postgres", label: "Postgres" },
      { key: "ollama", label: "Ollama" },
      { key: "sidecar", label: "Code sidecar" }
    ].freeze

    def self.checks
      {
        "postgres" => postgres_up?,
        "ollama" => http_up?("#{Rag::Config.ollama_base}/api/version"),
        "sidecar" => http_up?("#{Rag::Config.code_embed_base}/api/tags")
      }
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
  end
end
