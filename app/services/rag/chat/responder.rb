module Rag
  module Chat
    class Responder
      def initialize(conversation:, retriever: Rag::Retrieval::Retriever.new)
        @conversation = conversation
        @retriever = retriever
      end

      def respond_to_question(question)
        ActiveRecord::Base.transaction do
          @conversation.messages.create!(role: "user", content: question)
          hits = @retriever.retrieve(Rag::Retrieval::Query.new(text: question))
          builder = PromptBuilder.new(question: question, hits: hits)

          chat = RubyLLM.chat(model: Rag::Config.chat_model)
          chat.with_instructions(builder.system_instructions)
          message = chat.ask(builder.context_block)

          assistant = @conversation.messages.create!(role: "assistant", content: message.content)
          hits.each { |hit| assistant.citations.create!(chunk: hit.chunk, score: hit.score) }
          assistant
        end
      end
    end
  end
end
