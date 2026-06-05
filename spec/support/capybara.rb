require "capybara/rspec"
require "selenium-webdriver"

# Real-browser system tests. Headless Chrome by default; set HEADED=1 to watch the run.
Capybara.register_driver :rag_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument("--headless=new") unless ENV["HEADED"]
  options.add_argument("--window-size=1400,1600")
  options.add_argument("--no-sandbox")
  options.add_argument("--disable-dev-shm-usage")
  options.add_argument("--disable-gpu")
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

# Local end-to-end runs hit real Ollama generation (~15-30s), so allow generous waits.
Capybara.default_max_wait_time = 10
Capybara.server = :puma, { Silent: true }

RSpec.configure do |config|
  config.before(:each, type: :system) { driven_by :rag_chrome }
end
