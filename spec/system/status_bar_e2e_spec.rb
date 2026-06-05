require "rails_helper"

# Real-browser check of the live status bar, which polls /status (real Rag::Health) on connect.
# Requires Postgres, Ollama (:11434), and the code sidecar (:8081) running.
RSpec.describe "Status bar end-to-end", type: :system do
  it "lights services up from the real /status health endpoint" do
    visit "/"
    expect(page).to have_css("footer.statusbar")

    using_wait_time(15) do
      expect(page).to have_css(".svc[data-key='postgres'].is-up")
      expect(page).to have_css(".svc[data-key='ollama'].is-up")
      expect(page).to have_css(".svc[data-key='sidecar'].is-up")
    end
  end
end
