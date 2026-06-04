require "mcp"
require_relative "rails_boot"
require_relative "search_service"
require_relative "formatter"
require_relative "tools/search_rails_knowledge"
require_relative "tools/list_corpus_versions"

module RagMcp
  SERVER_NAME = "rails-rag"
  SERVER_VERSION = "0.1.0"

  def self.build_server
    MCP::Server.new(
      name: SERVER_NAME,
      version: SERVER_VERSION,
      tools: [ Tools::SearchRailsKnowledge, Tools::ListCorpusVersions ],
      instructions:
        "Search a provenance-tracked corpus of Rails source and guides plus the Ruby language and its " \
        "standard library. Call search_rails_knowledge to ground any claim about Ruby or Rails internals, " \
        "APIs, or behavior in exact source lines before answering; call list_corpus_versions to see " \
        "available ecosystems and versions."
    )
  end
end
