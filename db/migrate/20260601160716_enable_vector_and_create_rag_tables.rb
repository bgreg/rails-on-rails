class EnableVectorAndCreateRagTables < ActiveRecord::Migration[8.0]
  def change
    enable_extension "vector"

    create_table :rag_sources do |t|
      t.string :source_type, null: false
      t.string :locator, null: false
      t.string :ref
      t.string :rails_version
      t.string :content_hash
      t.string :title
      t.string :author
      t.string :license
      t.jsonb :metadata, null: false, default: {}
      t.datetime :imported_at
      t.timestamps
    end

    create_table :rag_documents do |t|
      t.references :source, null: false, foreign_key: { to_table: :rag_sources }
      t.string :path, null: false
      t.string :doc_type, null: false
      t.string :content_hash
      t.jsonb :metadata, null: false, default: {}
      t.timestamps
    end

    create_table :rag_chunks do |t|
      t.references :document, null: false, foreign_key: { to_table: :rag_documents }
      t.references :source, null: false, foreign_key: { to_table: :rag_sources }
      t.string :content_type, null: false
      t.string :chunk_kind, null: false
      t.text :body, null: false
      t.integer :start_line
      t.integer :end_line
      t.string :heading_path
      t.jsonb :symbol_metadata, null: false, default: {}
      t.text :annotation
      t.string :rails_version
      t.integer :token_count
      t.virtual :tsv, type: :tsvector, as: "to_tsvector('english', body)", stored: true
      t.timestamps
    end
    add_index :rag_chunks, :tsv, using: :gin

    create_table :rag_code_embeddings do |t|
      t.references :chunk, null: false, foreign_key: { to_table: :rag_chunks }
      t.column :embedding, "halfvec(#{Rag::Config::CODE_PROVIDER_DIMS.fetch('nomic')})", null: false
      t.string :embed_model, null: false
      t.string :embed_model_version, null: false
      t.integer :embed_dims, null: false
      t.timestamps
    end
    add_index :rag_code_embeddings, [ :chunk_id, :embed_model, :embed_model_version ],
              unique: true, name: "idx_code_embeddings_variant"
    add_index :rag_code_embeddings, :embedding, using: :hnsw, opclass: :halfvec_cosine_ops

    create_table :rag_voyage_code_embeddings do |t|
      t.references :chunk, null: false, foreign_key: { to_table: :rag_chunks }
      t.column :embedding, "halfvec(#{Rag::Config::CODE_PROVIDER_DIMS.fetch('voyage')})", null: false
      t.string :embed_model, null: false
      t.string :embed_model_version, null: false
      t.integer :embed_dims, null: false
      t.timestamps
    end
    add_index :rag_voyage_code_embeddings, [ :chunk_id, :embed_model, :embed_model_version ],
              unique: true, name: "idx_voyage_code_embeddings_variant"
    add_index :rag_voyage_code_embeddings, :embedding, using: :hnsw, opclass: :halfvec_cosine_ops

    create_table :rag_doc_embeddings do |t|
      t.references :chunk, null: false, foreign_key: { to_table: :rag_chunks }
      t.column :embedding, "halfvec(#{Rag::Config.text_embed_dims})", null: false
      t.string :embed_model, null: false
      t.string :embed_model_version, null: false
      t.integer :embed_dims, null: false
      t.timestamps
    end
    add_index :rag_doc_embeddings, [ :chunk_id, :embed_model, :embed_model_version ],
              unique: true, name: "idx_doc_embeddings_variant"
    add_index :rag_doc_embeddings, :embedding, using: :hnsw, opclass: :halfvec_cosine_ops

    create_table :rag_conversations do |t|
      t.string :title
      t.timestamps
    end

    create_table :rag_messages do |t|
      t.references :conversation, null: false, foreign_key: { to_table: :rag_conversations }
      t.string :role, null: false
      t.text :content, null: false, default: ""
      t.timestamps
    end

    create_table :rag_message_citations do |t|
      t.references :message, null: false, foreign_key: { to_table: :rag_messages }
      t.references :chunk, null: false, foreign_key: { to_table: :rag_chunks }
      t.float :score
      t.timestamps
    end

    create_table :rag_import_runs do |t|
      t.references :source, foreign_key: { to_table: :rag_sources }
      t.string :status, null: false, default: "pending"
      t.jsonb :stats, null: false, default: {}
      t.text :error
      t.timestamps
    end
  end
end
