def rag_guard_code_provider!(provider)
  unless Rag::Config::CODE_PROVIDER_DIMS.key?(provider)
    abort("Unknown code provider '#{provider}'. Valid: #{Rag::Config::CODE_PROVIDER_DIMS.keys.join(', ')}.")
  end
  return unless provider == "voyage" && ENV["VOYAGE_API_KEY"].to_s.strip.empty?

  abort("Provider 'voyage' needs VOYAGE_API_KEY to be set.")
end

namespace :rag do
  namespace :import do
    desc "Import one Rails version by tag and code provider, e.g. rag:import:rails[v7.1.5,voyage]"
    task :rails, [ :tag, :provider ] => :environment do |_t, args|
      provider = args[:provider] || Rag::Config.code_embed_provider
      rag_guard_code_provider!(provider)
      github = Rag::Import::GithubSource.new(args.fetch(:tag))
      run = Rag::Import::Pipeline.new(github, code_provider: provider).import!
      puts "Import #{run.status} (code provider: #{provider}): #{run.stats.to_json}"
    end

    desc "Import the latest stable Rails 6, 7, and 8, e.g. rag:import:all[voyage]"
    task :all, [ :provider ] => :environment do |_t, args|
      provider = args[:provider] || Rag::Config.code_embed_provider
      rag_guard_code_provider!(provider)
      tags = Rag::Import::RailsVersions.latest_stable
      puts "Latest stable tags: #{tags.join(', ')}"
      tags.each do |tag|
        puts "Importing #{tag} (code provider: #{provider})..."
        Rake::Task["rag:import:rails"].reenable
        Rake::Task["rag:import:rails"].invoke(tag, provider)
      end
    end

    desc "Import one Ruby version distribution, e.g. rag:import:ruby[3.3.11,voyage]"
    task :ruby, [ :version, :provider ] => :environment do |_t, args|
      provider = args[:provider] || Rag::Config.code_embed_provider
      rag_guard_code_provider!(provider)
      release = args[:version] ? Rag::Import::RubyVersions.find(args[:version]) : Rag::Import::RubyVersions.latest_stable
      puts "Resolved Ruby #{release.version}"
      run = Rag::Import::Pipeline.new(Rag::Import::RubyDistSource.new(release), code_provider: provider).import!
      puts "Ruby import #{run.status} (code provider: #{provider}): #{run.stats.to_json}"
    end

    desc "Import the latest stable Ruby in a major series, e.g. rag:import:ruby_series[3,voyage]"
    task :ruby_series, [ :major, :provider ] => :environment do |_t, args|
      provider = args[:provider] || Rag::Config.code_embed_provider
      rag_guard_code_provider!(provider)
      release = Rag::Import::RubyVersions.latest_in_major(args.fetch(:major))
      puts "Latest stable Ruby #{args.fetch(:major)}.x: #{release.version}"
      run = Rag::Import::Pipeline.new(Rag::Import::RubyDistSource.new(release), code_provider: provider).import!
      puts "Ruby import #{run.status} (code provider: #{provider}): #{run.stats.to_json}"
    end

    desc "Import the latest stable Ruby distribution, e.g. rag:import:ruby_latest[voyage]"
    task :ruby_latest, [ :provider ] => :environment do |_t, args|
      provider = args[:provider] || Rag::Config.code_embed_provider
      rag_guard_code_provider!(provider)
      release = Rag::Import::RubyVersions.latest_stable
      puts "Latest stable Ruby: #{release.version}"
      run = Rag::Import::Pipeline.new(Rag::Import::RubyDistSource.new(release), code_provider: provider).import!
      puts "Ruby import #{run.status} (code provider: #{provider}): #{run.stats.to_json}"
    end

    desc "Import the Ruby Reference (rubyref), one source per ruby<X.Y> branch"
    task :ruby_ref, [ :provider ] => :environment do |_t, args|
      provider = args[:provider] || Rag::Config.code_embed_provider
      rag_guard_code_provider!(provider)
      branches = Rag::Import::RubyRefBranches.versioned
      puts "rubyref versioned branches: #{branches.join(', ')}"
      branches.each do |branch|
        version = Rag::Import::Version.normalize(branch)
        source = Rag::Import::GithubDocsSource.new(
          repo: "rubyreferences/rubyref", ref: branch, source_type: "ruby_reference",
          locator: "https://rubyreferences.github.io/rubyref", doc_type: "ruby_reference",
          content_globs: [ "*.md", "*/*.md" ], version: version
        )
        run = Rag::Import::Pipeline.new(source, code_provider: provider).import!
        puts "  #{branch} (Ruby #{version}): #{run.status} #{run.stats.to_json}"
      end
    end

    desc "Import Ruby Changes (rubychanges), versioned per file"
    task :ruby_changes, [ :provider ] => :environment do |_t, args|
      provider = args[:provider] || Rag::Config.code_embed_provider
      rag_guard_code_provider!(provider)
      source = Rag::Import::GithubDocsSource.new(
        repo: "rubyreferences/rubychanges", ref: "master", source_type: "ruby_changes",
        locator: "https://rubyreferences.github.io/rubychanges", doc_type: "ruby_changes",
        content_globs: [ "*.md" ], version_by_filename: true
      )
      run = Rag::Import::Pipeline.new(source, code_provider: provider).import!
      puts "Ruby Changes import: #{run.status} #{run.stats.to_json}"
    end

    desc "Import latest stable Ruby + reference + changes, e.g. rag:import:ruby_all[voyage]"
    task :ruby_all, [ :provider ] => :environment do |_t, args|
      %w[ruby_latest ruby_ref ruby_changes].each do |name|
        Rake::Task["rag:import:#{name}"].invoke(args[:provider])
        Rake::Task["rag:import:#{name}"].reenable
      end
    end
  end

  namespace :grammars do
    desc "Fetch and compile the tree-sitter-c grammar into vendor/tree-sitter-parsers"
    task build: :environment do
      path = Rag::Import::CGrammar.build!
      puts "Built #{path}"
    end
  end

  desc "Re-embed chunks whose vector is missing or was produced by a model other than the current config"
  task reindex: :environment do
    code_store = Rag::Embedding::Stores.for(content_type: "code")
    wanted_code = if Rag::Config.code_embed_provider == "voyage"
      Rag::Embedding::VoyageAdapter::MODEL
    else
      Rag::Config.code_embed_model
    end
    ids = []
    Rag::Chunk.find_each do |chunk|
      present = if chunk.content_type == "code"
        code_store.exists?(chunk_id: chunk.id, embed_model: wanted_code)
      else
        Rag::DocEmbedding.exists?(chunk_id: chunk.id, embed_model: Rag::Config.text_embed_model)
      end
      ids << chunk.id unless present
    end
    ids.each_slice(Rag::Config.embed_batch_size) { |batch| Rag::EmbedChunkJob.perform_later(batch) }
    puts "Enqueued #{ids.size} chunks for (re)embedding."
  end

  desc "Ask a question against the RAG corpus (CLI smoke test): rag:ask['how does has_many work?']"
  task :ask, [ :question ] => :environment do |_t, args|
    question = args.fetch(:question)
    hits = Rag::Retrieval::Retriever.new.retrieve(Rag::Retrieval::Query.new(text: question))
    builder = Rag::Chat::PromptBuilder.new(question: question, hits: hits)
    chat = Rag::Chat::Client.build
    chat.with_instructions(builder.system_instructions)
    answer = chat.ask(builder.context_block)
    puts answer.content
    puts "\nSources:"
    hits.each { |h| puts "  - #{h.chunk.citation}" }
  end
end
