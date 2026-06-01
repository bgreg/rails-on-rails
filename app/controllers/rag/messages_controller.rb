module Rag
  class MessagesController < ApplicationController
    def create
      conversation = Rag::Conversation.find(params[:conversation_id])
      Rag::Chat::Responder.new(conversation: conversation).respond_to_question(params[:content].to_s)
      redirect_to conversation_path(conversation)
    end
  end
end
