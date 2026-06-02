class AddProseAnnotationToRagChunks < ActiveRecord::Migration[8.0]
  def change
    add_column :rag_chunks, :prose_annotation, :text
    add_column :rag_chunks, :prose_source, :string
  end
end
