require "digest"

module Rag
  module Import
    class Pipeline
      def initialize(github, code_provider: nil)
        @github = github
        @code_provider = code_provider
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
        { "documents_seen" => 0, "documents_skipped" => 0, "documents_failed" => 0, "chunks_created" => 0 }
      end

      def upsert_source
        Rag::Source.find_or_initialize_by(source_type: "github_repo", ref: @github.ref).tap do |s|
          s.locator = @github.locator
          s.library_version = @github.library_version
          s.ecosystem = @github.ecosystem
          s.content_hash = @github.content_hash
          s.imported_at = Time.current
          s.save!
        end
      end

      def import_ruby_files(source, run)
        import_files(@github.ruby_files, source, run, "ruby_source") do |document, body|
          Rag::Import::RubyParser.new(body).chunks.map { |c| create_code_chunk(source, document, c).id }
        end
      end

      def import_guides(source, run)
        import_files(@github.guide_files, source, run, "markdown_guide") do |document, body|
          guide_name = File.basename(document.path, ".md")
          Rag::Import::GuideParser.new(body, guide_name: guide_name).sections
            .map { |s| create_text_chunk(source, document, s).id }
        end
      end

      def import_files(files, source, run, doc_type)
        files.each do |abs|
          rel = @github.relative_path(abs)
          begin
            body = read_file(abs)
            if unchanged?(source, rel, body)
              run.stats["documents_skipped"] += 1
              run.save!
              next
            end
            document = upsert_document(source, rel, doc_type)
            document.chunks.delete_all
            ids = yield(document, body)
            enqueue_batches(ids)
            document.update!(content_hash: Digest::SHA256.hexdigest(body))
            run.stats["chunks_created"] += ids.size
            run.stats["documents_seen"] += 1
            run.save!
          rescue StandardError, NotImplementedError => e
            run.stats["documents_failed"] += 1
            run.save!
            Rails.logger.warn("Rag::Import skipped #{rel}: #{e.class} #{e.message}")
          end
        end
      end

      def create_code_chunk(source, document, data)
        source.chunks.create!(
          document: document, content_type: "code", chunk_kind: data[:chunk_kind],
          body: data[:body], start_line: data[:start_line], end_line: data[:end_line],
          symbol_metadata: data[:symbol_metadata] || {},
          library_version: source.library_version, ecosystem: source.ecosystem,
          annotation: Rag::Import::Annotator.call(data)
        )
      end

      def create_text_chunk(source, document, section)
        source.chunks.create!(
          document: document, content_type: "text", chunk_kind: "guide_section",
          body: section[:body], heading_path: section[:heading_path],
          library_version: source.library_version, ecosystem: source.ecosystem
        )
      end

      def enqueue_batches(chunk_ids)
        chunk_ids.each_slice(Rag::Config.embed_batch_size) do |batch|
          Rag::EmbedChunkJob.perform_later(batch, code_provider: @code_provider)
        end
      end

      def upsert_document(source, path, doc_type)
        source.documents.find_or_initialize_by(path: path).tap do |d|
          d.doc_type = doc_type
          d.content_hash = nil
          d.save!
        end
      end

      def unchanged?(source, path, body)
        existing = source.documents.find_by(path: path)
        return false unless existing&.content_hash

        existing.content_hash == Digest::SHA256.hexdigest(body)
      end

      def read_file(abs)
        File.read(abs, encoding: "utf-8", invalid: :replace, undef: :replace)
      end
    end
  end
end
