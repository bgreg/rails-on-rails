class RenameRailsVersionAndAddEcosystem < ActiveRecord::Migration[8.0]
  def up
    rename_column :rag_sources, :rails_version, :library_version
    rename_column :rag_chunks, :rails_version, :library_version

    add_column :rag_sources, :ecosystem, :string
    add_column :rag_chunks, :ecosystem, :string

    add_index :rag_chunks, :ecosystem
    add_index :rag_chunks, [ :ecosystem, :library_version ]

    say_with_time "Backfilling ecosystem=gems and normalizing library_version" do
      execute("UPDATE rag_sources SET ecosystem = 'gems' WHERE ecosystem IS NULL")
      execute("UPDATE rag_chunks SET ecosystem = 'gems' WHERE ecosystem IS NULL")
      execute("UPDATE rag_sources SET library_version = library_version || '.0' WHERE library_version ~ '^[0-9]+\\.[0-9]+$'")
      execute("UPDATE rag_chunks SET library_version = library_version || '.0' WHERE library_version ~ '^[0-9]+\\.[0-9]+$'")
    end
  end

  def down
    remove_index :rag_chunks, [ :ecosystem, :library_version ]
    remove_index :rag_chunks, :ecosystem
    remove_column :rag_chunks, :ecosystem
    remove_column :rag_sources, :ecosystem
    rename_column :rag_chunks, :library_version, :rails_version
    rename_column :rag_sources, :library_version, :rails_version
  end
end
