module Rag
  class ConversationsController < ApplicationController
    def new
      @conversation = Rag::Conversation.new
    end

    def create
      @conversation = Rag::Conversation.create!(title: params.dig(:conversation, :title))
      question = params.dig(:conversation, :message).to_s
      Rag::Chat::Responder.new(conversation: @conversation).respond_to_question(question) if question.present?
      redirect_to conversation_path(@conversation)
    end

    def show
      @conversation = Rag::Conversation.find(params[:id])
    end
  end
end
