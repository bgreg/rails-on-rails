RubyLLM.configure do |config|
  config.ollama_api_base = "#{ENV.fetch("RAG_OLLAMA_BASE", "http://localhost:11434")}/v1"
  config.request_timeout = 300
end
