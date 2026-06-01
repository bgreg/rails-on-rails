# Rails on Rails

![Two Ruby on Rails train characters relaxing by a fireplace](docs/fireside.png)

A Rails 8 application that serves source-cited chatbot answers about Rails, grounded in a
Postgres + pgvector RAG (retrieval-augmented generation) corpus built from the Rails source and
guides. Every answer can trace back to an exact source of truth: a GitHub repo at a specific tag and
line range, or a Rails Guide section at a specific version.

## What it does

- **Imports** the last five major Rails lines (source + guides) from GitHub, chunked AST-aware for code
  (one chunk per method and per class/module body, via `prism`) and section-aware for guides.
- **Embeds** with two models behind one routing interface: `voyage-code-3` (1024-dim) for code and
  OpenAI `text-embedding-3-small` (1536-dim) for prose, each in its own pgvector table.
- **Retrieves** with hybrid search: pgvector nearest-neighbor plus a `tsvector` keyword match, fused
  with Reciprocal Rank Fusion.
- **Answers** through a Hotwire chat surface that renders the provenance of every cited chunk.

## Stack

Ruby 3.4, Rails 8, Postgres + pgvector (`neighbor`), `ruby_llm`, `prism`, `commonmarker`,
`solid_queue`. Tests: RSpec + FactoryBot + Shoulda.

## Setup

```bash
# Postgres 17 with the pgvector extension must be running
bundle install
bin/rails db:create db:migrate
bundle exec rspec        # 49 examples, 0 failures
```

## Importing the corpus

Set the embedding API keys (the GitHub tarball download of the public rails/rails repo needs no token):

```bash
export OPENAI_API_KEY=sk-...     # text/guide embeddings
export VOYAGE_API_KEY=pa-...     # code embeddings (first 200M tokens/month are free)
```

Then run the importer and the background worker:

```bash
bin/jobs                                  # process embedding jobs
bin/rails "rag:import:rails[v7.1.5]"      # import one version (smoke test)
bin/rails rag:import:all                  # import all six major versions
bin/rails "rag:ask[How does has_many :through resolve the join model?]"
```

Start the app with `bin/rails server` and ask questions at `/conversations/new`.

## Rake tasks

| Task | Purpose |
| --- | --- |
| `rag:import:rails[tag]` | Import one Rails version (source + guides) by tag |
| `rag:import:all` | Import all six major Rails versions |
| `rag:reindex` | Re-embed chunks that are missing an embedding |
| `rag:ask[question]` | One-shot retrieval + answer, printed with sources |

## Status

This is the foundation: data model, embedder, importer, retriever, and chat surface, fully spec-tested.
Planned follow-ons include AST-level annotations, opinionated style analysis, and private-codebase
import.
