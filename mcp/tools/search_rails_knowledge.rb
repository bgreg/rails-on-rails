module RagMcp
  module Tools
    class SearchRailsKnowledge < MCP::Tool
      tool_name "search_rails_knowledge"
      description(
        "Search a provenance-tracked corpus of Rails source and guides plus the Ruby language and its " \
        "standard library, using hybrid vector + keyword retrieval. Returns ranked snippets, each with " \
        "exact provenance: repo@tag file:line-range for code, or doc section for prose. Use this to ground " \
        "answers about Ruby or Rails internals, APIs, and behavior in real source instead of memory."
      )
      input_schema(
        properties: {
          query: { type: "string", description: "Natural-language or keyword query about Ruby or Rails." },
          library_version: {
            type: "string",
            description: "Optional: restrict to a single library version (three-place, e.g. 8.0.2). " \
                         "Call list_corpus_versions to see available versions."
          },
          ecosystem: {
            type: "string", enum: %w[gems ruby-lang],
            description: "Optional: 'gems' for RubyGems libraries (Rails), 'ruby-lang' for the Ruby language."
          },
          content_type: {
            type: "string", enum: %w[code text],
            description: "Optional: 'code' for source, 'text' for guides. Default searches both."
          },
          limit: { type: "integer", description: "Maximum number of results (1-20, default 8)." }
        },
        required: %w[query]
      )

      def self.call(query:, library_version: nil, ecosystem: nil, content_type: nil, limit: nil, server_context: nil, **_)
        RagMcp.boot_rails!
        result = RagMcp::SearchService.new.call(
          query: query, library_version: library_version, ecosystem: ecosystem, content_type: content_type,
          limit: limit || RagMcp::SearchService::DEFAULT_LIMIT
        )
        MCP::Tool::Response.new([ { type: "text", text: RagMcp::Formatter.render(query, result) } ])
      rescue Rag::Embedding::Error => e
        MCP::Tool::Response.new(
          [ { type: "text", text:
            "Retrieval failed: an embedding service is unreachable (#{e.message}). Ensure the code " \
            "sidecar (port 8081, start with `bash sidecar/run.sh`) and Ollama (port 11434) are running." } ],
          error: true
        )
      rescue => e
        warn("[rag-mcp] #{e.class}: #{e.message}\n#{Array(e.backtrace).first(5).join("\n")}")
        MCP::Tool::Response.new([ { type: "text", text: "rag search error: #{e.class}: #{e.message}" } ], error: true)
      end
    end
  end
end
