require "rails_helper"

RSpec.describe "E2E smoke", type: :system do
  it "renders the ask page in a real headless Chrome" do
    visit "/"
    expect(page).to have_css("section.ask")
    expect(page).to have_button("Ask")
  end
end
