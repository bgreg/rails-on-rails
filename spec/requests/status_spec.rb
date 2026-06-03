require "rails_helper"

RSpec.describe "Status", type: :request do
  it "returns services, disk, and corpus as JSON" do
    allow(Rag::Health).to receive(:http_up?).and_return(true)

    get status_path

    expect(response.media_type).to eq("application/json")
    body = JSON.parse(response.body)
    expect(body["services"].keys).to contain_exactly("postgres", "ollama", "sidecar")
    expect(body["services"]["postgres"]).to include("up" => true)
    expect(body["services"]["postgres"]).to have_key("ms")
    expect(body).to have_key("disk")
    expect(body["corpus"]).to have_key("chunks")
  end

  it "reports a service as down when its check fails" do
    allow(Rag::Health).to receive(:http_up?).and_return(false)

    get status_path
    body = JSON.parse(response.body)

    expect(body["services"]["ollama"]["up"]).to be(false)
    expect(body["services"]["sidecar"]["up"]).to be(false)
  end
end
