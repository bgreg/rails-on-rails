module Rag
  module Config
    def self.ollama_base
      ENV.fetch("RAG_OLLAMA_BASE", "http://localhost:11434")
    end

    def self.code_embed_model
      ENV.fetch("RAG_CODE_EMBED_MODEL", "mxbai-embed-large")
    end

    def self.code_embed_dims
      Integer(ENV.fetch("RAG_CODE_EMBED_DIMS", "1024"))
    end

    def self.text_embed_model
      ENV.fetch("RAG_TEXT_EMBED_MODEL", "nomic-embed-text")
    end

    def self.text_embed_dims
      Integer(ENV.fetch("RAG_TEXT_EMBED_DIMS", "768"))
    end

    def self.chat_model
      ENV.fetch("RAG_CHAT_MODEL", "qwen2.5-coder:32b")
    end
  end
end
