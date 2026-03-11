# Documentation Claude Commands

AI-powered documentation generation, analysis, and management for ChipOS.

## Commands

| Command         | Description                                              |
| --------------- | -------------------------------------------------------- |
| `/doc-analyze`  | Analyze codebase for documentation gaps                  |
| `/doc-generate` | Generate documentation using DocAgent multi-agent system |
| `/doc-convert`  | Convert between formats (Markdown, RST, HTML, PDF)       |
| `/doc-index`    | Index documentation to RAG knowledge base                |
| `/doc-search`   | Semantic search across project documentation             |

## Requirements

- ChipOS Free tier (included with all installations)
- Optional: ChipOS backend for RAG indexing and search

## Architecture

### DocAgent Multi-Agent System

The documentation commands use a 5-agent architecture:

```
┌─────────────────────────────────────────────────────────────┐
│                    Orchestrator Agent                        │
│         (Coordinates workflow, handles conflicts)            │
└─────────────────────┬───────────────────────────────────────┘
                      │
    ┌─────────────────┼─────────────────┐
    │                 │                 │
┌───▼───┐       ┌─────▼─────┐     ┌─────▼─────┐
│ Reader │       │ Searcher  │     │  Writer   │
│ Agent  │       │  Agent    │     │  Agent    │
└───┬───┘       └─────┬─────┘     └─────┬─────┘
    │                 │                 │
    └─────────────────┼─────────────────┘
                      │
              ┌───────▼───────┐
              │   Verifier    │
              │    Agent      │
              └───────────────┘
```

| Agent            | Role                                                  |
| ---------------- | ----------------------------------------------------- |
| **Reader**       | Parse codebase, extract docstrings, types, signatures |
| **Searcher**     | Query RAG for related docs, examples, patterns        |
| **Writer**       | Generate documentation drafts                         |
| **Verifier**     | Check accuracy, completeness, code-doc sync           |
| **Orchestrator** | Coordinate workflow, handle conflicts                 |

### Docling Integration

Documentation processing uses IBM's Docling library:

- **HybridChunker** for intelligent RAG chunking
- **PDF/DOCX parsing** for legacy document import
- **Format conversion** between Markdown, RST, HTML

## Quick Start

```bash
# Analyze documentation coverage
/doc-analyze Check documentation coverage for src/

# Generate documentation
/doc-generate Write docstrings for the utils module

# Index to knowledge base
/doc-index Index all markdown files in docs/

# Search documentation
/doc-search How do I configure the database connection?

# Convert formats
/doc-convert Convert README.rst to Markdown
```

## Supported Formats

| Format                  | Read | Write | Index |
| ----------------------- | ---- | ----- | ----- |
| Markdown (.md)          | ✅   | ✅    | ✅    |
| reStructuredText (.rst) | ✅   | ✅    | ✅    |
| HTML (.html)            | ✅   | ✅    | ✅    |
| PDF (.pdf)              | ✅   | ❌    | ✅    |
| DOCX (.docx)            | ✅   | ❌    | ✅    |
| Jupyter (.ipynb)        | ✅   | ❌    | ✅    |

## RAG Integration

Documentation indexed with `/doc-index` is searchable via:

1. **`/doc-search`** command
2. **ChipOS MCP** tool: `mcp__chipos__rag_search_knowledge_base`
3. **RAG API** at `api.futureatoms.com/api/rag/search`

## License

Free tier - included with all ChipOS installations.
