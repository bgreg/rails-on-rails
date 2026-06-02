require "faraday"
require "net/http"

module Rag
  module Embedding
    class OllamaAdapter
      def initialize(model:, dimensions:, base: Rag::Config.ollama_base)
        @model = model
        @dimensions = dimensions
        @base = base
      end

      def embed(texts, input_type: "document")
        response = connection.post("/api/embed") do |req|
          req.body = { model: @model, input: Array(texts), input_type: input_type }
        end
        unless response.success?
          raise Rag::Embedding::Error, "Ollama embedding failed: #{response.status}"
        end
        response.body.fetch("embeddings")
      rescue Faraday::Error, Net::ReadTimeout, Net::OpenTimeout, Timeout::Error => e
        raise Rag::Embedding::Error, e.message
      end

      def model = @model
      def dimensions = @dimensions

      def version
        @version ||= fetch_version
      end

      private

      def fetch_version
        response = connection.get("/api/tags")
        return @model unless response.success?

        entry = response.body.fetch("models", []).find do |m|
          m["name"] == @model || m["name"] == "#{@model}:latest"
        end
        entry ? entry.fetch("digest").to_s[0, 19] : @model
      rescue Faraday::Error
        @model
      end

      def connection
        @connection ||= Faraday.new(url: @base, request: { open_timeout: 30, timeout: 600 }) do |f|
          f.request :json
          f.response :json
        end
      end
    end
  end
end
