require "mcp"
require_relative "rails_boot"
require_relative "search_service"
require_relative "formatter"
require_relative "tools/search_rails_knowledge"
require_relative "tools/list_rails_versions"

module RagMcp
  SERVER_NAME = "rails-rag"
  SERVER_VERSION = "0.1.0"

  def self.build_server
    MCP::Server.new(
      name: SERVER_NAME,
      version: SERVER_VERSION,
      tools: [ Tools::SearchRailsKnowledge, Tools::ListRailsVersions ],
      instructions:
        "Search a provenance-tracked corpus of Rails source and official guides (Rails 6.1, 7.2, 8.1). " \
        "Call search_rails_knowledge to ground any claim about Rails internals, APIs, or behavior in " \
        "exact source lines before answering."
    )
  end
end
