# Rails RAG MCP server

Exposes the knowledge corpus (provenance-tracked Rails source + guides, plus the Ruby language and its
standard library) to Claude Code as MCP tools, so Claude can ground answers about Ruby and Rails in
exact source lines instead of memory.

## Tools

- `search_rails_knowledge(query, library_version?, ecosystem?, content_type?, limit?)` — hybrid vector +
  keyword retrieval. Returns ranked snippets, each cited as `repo@tag file:line-range` (code) or
  `doc section` (prose). `library_version` is a three-place version (e.g. `8.0.2`); `ecosystem` ∈
  `gems|ruby-lang`; `content_type` ∈ `code|text`.
- `list_corpus_versions()` — ecosystems and versions in the corpus and their chunk counts.

## Runtime dependencies

A search embeds the query, so these must be running when a tool is called:

- Postgres with the `railsonrails_development` corpus.
- Code-embedding sidecar on `:8081` (`bash sidecar/run.sh`).
- Ollama on `:11434` (serves `bge-m3` for guide-text query embedding).

If a service is down, the tool returns a clear, actionable error rather than failing the session.

## Register with Claude Code

User scope (available in every project):

```bash
claude mcp add --scope user rails-rag -- /absolute/path/to/mcp/run.sh
```

Project scope (only when working in this repo, committed to `.mcp.json`):

```bash
claude mcp add --scope project rails-rag -- ./mcp/run.sh
```

Remove: `claude mcp remove rails-rag -s user`. Check status: `claude mcp get rails-rag`. New tools
appear in the next Claude Code session (or after `/mcp` reconnect).

## Design notes

- **stdio transport.** Claude Code launches `mcp/run.sh`, which `cd`s into the app (so rbenv picks the
  pinned Ruby and Bundler finds the Gemfile) and runs `mcp/server.rb`.
- **Lazy Rails boot.** The server answers the MCP handshake immediately; the Rails environment loads on
  the first tool call (kept off `tools/list`/`initialize` to stay under Claude Code's startup timeout).
  Boot output is redirected to stderr so it never corrupts the stdout JSON-RPC stream.
- **Lives outside `lib/`.** All MCP code is in this directory rather than `lib/rag/` so it is not
  Zeitwerk-managed (lazy boot would otherwise conflict with autoloading), and so it can be extracted
  into a distributable plugin later.
