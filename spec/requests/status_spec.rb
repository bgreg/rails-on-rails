require "rails_helper"

RSpec.describe "Status", type: :request do
  it "returns the health of each dependency as JSON" do
    allow(Rag::Health).to receive(:http_up?).and_return(true)

    get status_path

    expect(response.media_type).to eq("application/json")
    body = JSON.parse(response.body)
    expect(body.keys).to contain_exactly("postgres", "ollama", "sidecar")
    expect(body["postgres"]).to be(true)
  end

  it "reports a service as down when its check fails" do
    allow(Rag::Health).to receive(:http_up?).and_return(false)

    get status_path
    body = JSON.parse(response.body)

    expect(body["ollama"]).to be(false)
    expect(body["sidecar"]).to be(false)
  end
end
