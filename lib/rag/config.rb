module Rag
  module Config
    CODE_PROVIDER_DIMS = { "nomic" => 3584, "voyage" => 1024 }.freeze

    def self.ollama_base
      ENV.fetch("RAG_OLLAMA_BASE", "http://localhost:11434")
    end

    def self.code_embed_provider
      ENV.fetch("RAG_CODE_EMBED_PROVIDER", "nomic")
    end

    def self.code_embed_model
      ENV.fetch("RAG_CODE_EMBED_MODEL", "nomic-ai/nomic-embed-code")
    end

    def self.code_embed_base
      ENV.fetch("RAG_CODE_EMBED_BASE", "http://localhost:8081")
    end

    def self.code_embed_dims
      Integer(ENV.fetch("RAG_CODE_EMBED_DIMS") { CODE_PROVIDER_DIMS.fetch(code_embed_provider) })
    end

    def self.text_embed_model
      ENV.fetch("RAG_TEXT_EMBED_MODEL", "bge-m3")
    end

    def self.text_embed_dims
      Integer(ENV.fetch("RAG_TEXT_EMBED_DIMS", "1024"))
    end

    def self.text_embed_base
      ENV.fetch("RAG_TEXT_EMBED_BASE", ollama_base)
    end

    def self.chat_model
      ENV.fetch("RAG_CHAT_MODEL", "qwen2.5-coder:32b")
    end

    def self.embed_batch_size
      Integer(ENV.fetch("RAG_EMBED_BATCH_SIZE", "32"))
    end
  end
end
