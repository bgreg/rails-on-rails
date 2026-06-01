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

  desc "Re-embed chunks missing an embedding (embedding_model is null)"
  task reindex: :environment do
    Rag::Chunk.where(embedding_model: nil).find_each { |c| Rag::EmbedChunkJob.perform_later(c.id) }
    puts "Enqueued re-embedding for chunks missing embeddings."
  end

  desc "Ask a question against the RAG corpus (CLI smoke test): rag:ask['how does has_many work?']"
  task :ask, [ :question ] => :environment do |_t, args|
    question = args.fetch(:question)
    hits = Rag::Retrieval::Retriever.new.retrieve(Rag::Retrieval::Query.new(text: question))
    builder = Rag::Chat::PromptBuilder.new(question: question, hits: hits)
    chat = RubyLLM.chat
    chat.with_instructions(builder.system_instructions)
    answer = chat.ask(builder.context_block)
    puts answer.content
    puts "\nSources:"
    hits.each { |h| puts "  - #{h.chunk.citation}" }
  end
end
