require "rails_helper"

RSpec.describe Rag::Chat::Responder do
  let(:conversation) { create(:rag_conversation) }
  let(:chunk) { create(:rag_chunk, :code, body: "def has_many; end", start_line: 10, end_line: 12) }
  let(:retriever) { instance_double(Rag::Retrieval::Retriever) }
  let(:chat) { instance_double(RubyLLM::Chat) }

  before do
    allow(retriever).to receive(:retrieve).and_return([ Rag::Retrieval::Hit.new(chunk: chunk, score: 0.9) ])
    allow(RubyLLM).to receive(:chat).and_return(chat)
    allow(chat).to receive(:with_instructions).and_return(chat)
    allow(chat).to receive(:ask).and_return(double(content: "has_many is defined here."))
  end

  it "persists the user message, the assistant answer, and the citation" do
    responder = described_class.new(conversation: conversation, retriever: retriever)
    responder.respond_to_question("How is has_many defined?")

    expect(conversation.messages.where(role: "user").last.content).to eq("How is has_many defined?")
    answer = conversation.messages.where(role: "assistant").last
    expect(answer.content).to eq("has_many is defined here.")
    expect(answer.citations.first.chunk).to eq(chunk)
  end
end
