module RagMcp
  module Tools
    class ListRailsVersions < MCP::Tool
      tool_name "list_rails_versions"
      description "List the Rails versions present in the knowledge corpus and how many indexed chunks each has."
      input_schema(properties: {})

      def self.call(server_context: nil, **_)
        RagMcp.boot_rails!
        counts = Rag::Chunk.group(:rails_version).count
        lines = counts.sort.map { |version, count| "- Rails #{version}: #{count} chunks" }
        MCP::Tool::Response.new([ { type: "text", text: "Rails corpus versions:\n#{lines.join("\n")}" } ])
      rescue => e
        warn("[rag-mcp] #{e.class}: #{e.message}")
        MCP::Tool::Response.new([ { type: "text", text: "error listing versions: #{e.message}" } ], error: true)
      end
    end
  end
end
