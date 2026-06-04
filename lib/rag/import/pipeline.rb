require "digest"

module Rag
  module Import
    class Pipeline
      def initialize(source, code_provider: nil)
        @source = source
        @code_provider = code_provider
      end

      def import!
        run = Rag::ImportRun.create!(status: "running", stats: empty_stats)
        db_source = upsert_source
        run.update!(source: db_source)

        @source.ingestion_groups.each { |group| import_group(group, db_source, run) }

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
        Rag::Source.find_or_initialize_by(source_type: @source.source_type, ref: @source.ref).tap do |s|
          s.locator = @source.locator
          s.library_version = @source.library_version
          s.ecosystem = @source.ecosystem
          s.content_hash = @source.content_hash
          s.imported_at = Time.current
          s.save!
        end
      end

      def import_group(group, db_source, run)
        chunker = chunker_for(group[:doc_type], group[:files])
        import_files(group[:files], db_source, run, group[:doc_type]) do |document, body|
          chunker.call(document, body).map { |data| create_chunk(db_source, document, data).id }
        end
      end

      def chunker_for(doc_type, files)
        case doc_type
        when "ruby_source"
          ->(_doc, body) { Rag::Import::RubyParser.new(body).chunks.map { |c| code_data(c) } }
        when "c_source"
          index = build_c_index(files)
          ->(doc, body) { Rag::Import::CParser.new(body, file: doc.path, index: index).chunks.map { |c| code_data(c) } }
        else
          ->(doc, body) { guide_sections(doc, body) }
        end
      end

      def build_c_index(files)
        index = Rag::Import::CIndex.new
        files.each do |abs|
          index.scan(read_file(abs))
        rescue StandardError => e
          Rails.logger.warn("Rag::Import CIndex skipped #{abs}: #{e.class} #{e.message}")
        end
        index
      end

      def guide_sections(document, body)
        name = File.basename(document.path, ".*")
        Rag::Import::GuideParser.new(body, guide_name: name).sections.map do |s|
          { content_type: "text", chunk_kind: "guide_section", body: s[:body], heading_path: s[:heading_path] }
        end
      end

      def code_data(chunk)
        chunk.merge(content_type: "code", annotation: Rag::Import::Annotator.call(chunk))
      end

      def import_files(files, db_source, run, doc_type)
        files.each do |abs|
          rel = @source.relative_path(abs)
          begin
            body = read_file(abs)
            if unchanged?(db_source, rel, body)
              run.stats["documents_skipped"] += 1
              run.save!
              next
            end
            document = upsert_document(db_source, rel, doc_type)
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

      def create_chunk(db_source, document, data)
        db_source.chunks.create!(
          document: document,
          content_type: data[:content_type],
          chunk_kind: data[:chunk_kind],
          body: data[:body],
          start_line: data[:start_line],
          end_line: data[:end_line],
          heading_path: data[:heading_path],
          symbol_metadata: data[:symbol_metadata] || {},
          annotation: data[:annotation],
          prose_annotation: data[:prose_annotation],
          prose_source: data[:prose_source],
          library_version: @source.library_version_for(document.path),
          ecosystem: @source.ecosystem
        )
      end

      def enqueue_batches(chunk_ids)
        chunk_ids.each_slice(Rag::Config.embed_batch_size) do |batch|
          Rag::EmbedChunkJob.perform_later(batch, code_provider: @code_provider)
        end
      end

      def upsert_document(db_source, path, doc_type)
        db_source.documents.find_or_initialize_by(path: path).tap do |d|
          d.doc_type = doc_type
          d.content_hash = nil
          d.save!
        end
      end

      def unchanged?(db_source, path, body)
        existing = db_source.documents.find_by(path: path)
        return false unless existing&.content_hash

        existing.content_hash == Digest::SHA256.hexdigest(body)
      end

      def read_file(abs)
        File.read(abs, encoding: "utf-8", invalid: :replace, undef: :replace)
      end
    end
  end
end
