require "digest"

module Rag
  module Import
    class Pipeline
      def initialize(github)
        @github = github
      end

      def import!
        run = Rag::ImportRun.create!(status: "running", stats: empty_stats)
        source = upsert_source
        run.update!(source: source)

        import_ruby_files(source, run)
        import_guides(source, run)

        run.update!(status: "completed")
        run
      rescue => e
        run&.update!(status: "failed", error: e.message)
        raise
      end

      private

      def empty_stats
        { "documents_seen" => 0, "documents_skipped" => 0, "chunks_created" => 0 }
      end

      def upsert_source
        Rag::Source.find_or_initialize_by(source_type: "github_repo", ref: @github.ref).tap do |s|
          s.locator = @github.locator
          s.rails_version = @github.rails_version
          s.content_hash = @github.content_hash
          s.imported_at = Time.current
          s.save!
        end
      end

      def import_ruby_files(source, run)
        @github.ruby_files.each do |abs|
          rel = @github.relative_path(abs)
          body = File.read(abs)
          next if skip_unchanged?(source, rel, body, run)

          document = upsert_document(source, rel, "ruby_source", body)
          document.chunks.delete_all
          parsed = Rag::Import::RubyParser.new(body).chunks
          parsed.each { |c| create_code_chunk(source, document, c) }
          bump(run, "chunks_created", parsed.size)
          bump(run, "documents_seen", 1)
        end
      end

      def import_guides(source, run)
        @github.guide_files.each do |abs|
          rel = @github.relative_path(abs)
          body = File.read(abs)
          next if skip_unchanged?(source, rel, body, run)

          document = upsert_document(source, rel, "markdown_guide", body)
          document.chunks.delete_all
          guide_name = File.basename(rel, ".md")
          sections = Rag::Import::GuideParser.new(body, guide_name: guide_name).sections
          sections.each { |s| create_text_chunk(source, document, s) }
          bump(run, "chunks_created", sections.size)
          bump(run, "documents_seen", 1)
        end
      end

      def create_code_chunk(source, document, data)
        chunk = source.chunks.create!(
          document: document, content_type: "code", chunk_kind: data[:chunk_kind],
          body: data[:body], start_line: data[:start_line], end_line: data[:end_line],
          symbol_metadata: data[:symbol_metadata] || {}, rails_version: source.rails_version
        )
        Rag::EmbedChunkJob.perform_later(chunk.id)
      end

      def create_text_chunk(source, document, section)
        chunk = source.chunks.create!(
          document: document, content_type: "text", chunk_kind: "guide_section",
          body: section[:body], heading_path: section[:heading_path], rails_version: source.rails_version
        )
        Rag::EmbedChunkJob.perform_later(chunk.id)
      end

      def upsert_document(source, path, doc_type, body)
        source.documents.find_or_initialize_by(path: path).tap do |d|
          d.doc_type = doc_type
          d.content_hash = Digest::SHA256.hexdigest(body)
          d.save!
        end
      end

      def skip_unchanged?(source, path, body, run)
        existing = source.documents.find_by(path: path)
        return false unless existing
        return false unless existing.content_hash == Digest::SHA256.hexdigest(body)

        bump(run, "documents_skipped", 1)
        true
      end

      def bump(run, key, by)
        run.stats[key] = run.stats.fetch(key, 0) + by
        run.save!
      end
    end
  end
end
