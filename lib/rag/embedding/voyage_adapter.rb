require "faraday"

module Rag
  module Embedding
    class VoyageAdapter
      MODEL = "voyage-code-3"
      DIMENSIONS = 1024
      ENDPOINT = "https://api.voyageai.com/v1/embeddings".freeze

      def initialize(api_key: ENV["VOYAGE_API_KEY"])
        @api_key = api_key
      end

      def embed(texts, input_type: "document")
        response = connection.post(ENDPOINT) do |req|
          req.headers["Authorization"] = "Bearer #{@api_key}"
          req.headers["Content-Type"] = "application/json"
          req.body = JSON.dump(input: Array(texts), model: MODEL, input_type: "document")
        end
        unless response.success?
          raise Rag::Embedding::Error, "Voyage embedding failed: #{response.status}"
        end
        response.body.fetch("data").map { |d| d.fetch("embedding") }
      rescue Faraday::Error => e
        raise Rag::Embedding::Error, e.message
      end

      def model = MODEL
      def dimensions = DIMENSIONS
      def version = MODEL

      private

      def connection
        @connection ||= Faraday.new do |f|
          f.response :json
        end
      end
    end
  end
end
