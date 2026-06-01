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

      def embed(texts)
        response = connection.post(ENDPOINT) do |req|
          req.headers["Authorization"] = "Bearer #{@api_key}"
          req.headers["Content-Type"] = "application/json"
          req.body = JSON.dump(input: Array(texts), model: MODEL, input_type: "document")
        end
        raise "Voyage embedding failed: #{response.status}" unless response.success?
        response.body.fetch("data").map { |d| d.fetch("embedding") }
      end

      def model = MODEL
      def dimensions = DIMENSIONS

      private

      def connection
        @connection ||= Faraday.new do |f|
          f.request :json
          f.response :json
        end
      end
    end
  end
end
