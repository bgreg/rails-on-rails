namespace :rag do
  namespace :import do
    desc "Import one Rails version (source + guides) by tag, e.g. rag:import:rails[v7.1.5]"
    task :rails, [ :tag ] => :environment do |_t, args|
      github = Rag::Import::GithubSource.new(args.fetch(:tag))
      run = Rag::Import::Pipeline.new(github).import!
      puts "Import #{run.status}: #{run.stats.to_json}"
    end

    desc "Import all six major Rails versions"
    task all: :environment do
      %w[v6.0.6.1 v6.1.7.10 v7.0.8.7 v7.1.5 v7.2.2 v8.0.2].each do |tag|
        puts "Importing #{tag}..."
        Rake::Task["rag:import:rails"].reenable
        Rake::Task["rag:import:rails"].invoke(tag)
      end
    end
  end

  desc "Re-embed chunks whose vector is missing or was produced by a model other than the current config"
  task reindex: :environment do
    enqueued = 0
    Rag::Chunk.includes(:code_embedding, :doc_embedding).find_each do |chunk|
      if chunk.content_type == "code"
        embedding = chunk.code_embedding
        wanted = Rag::Config.code_embed_model
      else
        embedding = chunk.doc_embedding
        wanted = Rag::Config.text_embed_model
      end

      next if embedding && embedding.embed_model == wanted

      Rag::EmbedChunkJob.perform_later(chunk.id)
      enqueued += 1
    end
    puts "Enqueued #{enqueued} chunks for (re)embedding."
  end

  desc "Ask a question against the RAG corpus (CLI smoke test): rag:ask['how does has_many work?']"
  task :ask, [ :question ] => :environment do |_t, args|
    question = args.fetch(:question)
    hits = Rag::Retrieval::Retriever.new.retrieve(Rag::Retrieval::Query.new(text: question))
    builder = Rag::Chat::PromptBuilder.new(question: question, hits: hits)
    chat = RubyLLM.chat(model: Rag::Config.chat_model)
    chat.with_instructions(builder.system_instructions)
    answer = chat.ask(builder.context_block)
    puts answer.content
    puts "\nSources:"
    hits.each { |h| puts "  - #{h.chunk.citation}" }
  end
end
