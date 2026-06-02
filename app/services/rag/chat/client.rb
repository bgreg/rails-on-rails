module Rag
  module Chat
    module Client
      def self.build
        RubyLLM.chat(model: Rag::Config.chat_model, provider: :ollama, assume_model_exists: true)
      end
    end
  end
end
