module Rag
  module Config
    def self.ollama_base
      ENV.fetch("RAG_OLLAMA_BASE", "http://localhost:11434")
    end

    def self.code_embed_model
      ENV.fetch("RAG_CODE_EMBED_MODEL", "nomic-ai/nomic-embed-code")
    end

    def self.code_embed_dims
      Integer(ENV.fetch("RAG_CODE_EMBED_DIMS", "3584"))
    end

    def self.code_embed_base
      ENV.fetch("RAG_CODE_EMBED_BASE", "http://localhost:8081")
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
  end
end
