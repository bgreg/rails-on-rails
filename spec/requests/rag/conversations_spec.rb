require "rails_helper"

RSpec.describe "Conversations", type: :request do
  let(:chunk) { create(:rag_chunk, :code, body: "def has_many; end", start_line: 10, end_line: 12) }

  before do
    retriever = instance_double(Rag::Retrieval::Retriever)
    allow(Rag::Retrieval::Retriever).to receive(:new).and_return(retriever)
    allow(retriever).to receive(:retrieve).and_return([ Rag::Retrieval::Hit.new(chunk: chunk, score: 0.9) ])
    chat = instance_double(RubyLLM::Chat)
    allow(RubyLLM).to receive(:chat).and_return(chat)
    allow(chat).to receive(:with_instructions).and_return(chat)
    allow(chat).to receive(:ask).and_return(double(content: "has_many is defined here."))
  end

  it "creates a conversation and shows the answer with a citation" do
    post conversations_path, params: { conversation: { message: "How is has_many defined?" } }
    follow_redirect!
    expect(response.body).to include("has_many is defined here.")
    expect(response.body).to include("rails/rails@v7.1.5")
    expect(response.body).to include("active_record/base.rb:10-12")
  end
end
