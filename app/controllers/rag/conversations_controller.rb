module Rag
  class ConversationsController < ApplicationController
    def new
      @conversation = Rag::Conversation.new
    end

    def create
      @conversation = Rag::Conversation.new(title: params.dig(:conversation, :title))
      if @conversation.save
        question = params.dig(:conversation, :message).to_s
        Rag::Chat::Responder.new(conversation: @conversation).respond_to_question(question) if question.present?
        redirect_to conversation_path(@conversation)
      else
        render :new, status: :unprocessable_entity
      end
    end

    def show
      @conversation = Rag::Conversation.includes(messages: { citations: :chunk }).find(params[:id])
    end
  end
end
