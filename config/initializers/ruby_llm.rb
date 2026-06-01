RubyLLM.configure do |config|
  config.openai_api_key = ENV["OPENAI_API_KEY"]
  config.default_model = ENV.fetch("RAG_CHAT_MODEL", "gpt-4o")
  config.default_embedding_model = "text-embedding-3-small"
  config.request_timeout = 120
end
