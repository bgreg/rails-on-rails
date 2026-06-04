module RagMcp
  module Tools
    class ListCorpusVersions < MCP::Tool
      tool_name "list_corpus_versions"
      description "List the ecosystems and versions present in the knowledge corpus and how many indexed chunks each has."
      input_schema(properties: {})

      def self.call(server_context: nil, **_)
        RagMcp.boot_rails!
        counts = Rag::Chunk.group(:ecosystem, :library_version).count
        lines = counts.sort_by { |(eco, ver), _| [ eco.to_s, ver.to_s ] }.map do |(eco, ver), count|
          "- #{eco} #{ver}: #{count} chunks"
        end
        MCP::Tool::Response.new([ { type: "text", text: "Corpus versions:\n#{lines.join("\n")}" } ])
      rescue => e
        warn("[rag-mcp] #{e.class}: #{e.message}")
        MCP::Tool::Response.new([ { type: "text", text: "error listing versions: #{e.message}" } ], error: true)
      end
    end
  end
end
