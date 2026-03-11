# /doc-index - Index Documentation to RAG Knowledge Base

Index project documentation into ChipOS RAG knowledge base for semantic search.

## Indexing Workflow

```
┌─────────────┐     ┌─────────────────┐     ┌─────────────────┐
│   Source    │────▶│  HybridChunker  │────▶│   Embeddings    │
│   Docs      │     │  (Docling)      │     │   (text-3)      │
└─────────────┘     └─────────────────┘     └─────────────────┘
                            │                       │
                            ▼                       ▼
                    ┌─────────────────┐     ┌─────────────────┐
                    │  Chunk with     │     │  Vector Store   │
                    │  Metadata       │     │  (pgvector)     │
                    └─────────────────┘     └─────────────────┘
```

## Chunking Strategy

### HybridChunker (Recommended)

Two-pass chunking for optimal RAG retrieval:

```python
from docling_core.transforms.chunker import HybridChunker

chunker = HybridChunker(
    tokenizer=tokenizer,      # Token-aware boundaries
    max_tokens=1024,          # Chunk size limit
    merge_peers=True,         # Merge small adjacent sections
    include_metadata=True     # Preserve section headers
)
```

**Benefits:**

- Respects document structure (headings, sections)
- Token-aware splitting (no mid-sentence cuts)
- Preserves context with overlapping chunks
- Includes metadata for filtering

### Chunk Metadata

Each chunk includes:

```json
{
  "content": "The function accepts...",
  "metadata": {
    "source_file": "docs/api/users.md",
    "section_path": ["API Reference", "Users", "create_user"],
    "heading_level": 3,
    "chunk_index": 5,
    "total_chunks": 12,
    "file_type": "markdown",
    "language": "en"
  }
}
```

## Supported Document Types

| Type       | Extension | Chunking Strategy       |
| ---------- | --------- | ----------------------- |
| Markdown   | .md       | Heading-based splitting |
| RST        | .rst      | Directive-aware parsing |
| Python     | .py       | Docstring extraction    |
| TypeScript | .ts       | JSDoc extraction        |
| PDF        | .pdf      | Docling visual parsing  |
| HTML       | .html     | DOM-based extraction    |
| Jupyter    | .ipynb    | Cell-based splitting    |

## Usage Examples

### Index Project Documentation

```
/doc-index Index all documentation in docs/ directory
```

### Index with Tags

```
/doc-index Index API docs with tags: api, reference, v2
```

### Index Single File

```
/doc-index Add README.md to knowledge base
```

### Index Code Documentation

```
/doc-index Extract and index all docstrings from src/
```

## Indexing Options

### Include/Exclude Patterns

```yaml
include:
  - "docs/**/*.md"
  - "README.md"
  - "CHANGELOG.md"
exclude:
  - "docs/drafts/**"
  - "node_modules/**"
```

### Metadata Configuration

```yaml
metadata:
  project: "myproject"
  version: "1.0.0"
  tags: ["api", "reference"]
  content_type: "documentation"
```

## RAG Integration

### Query Indexed Docs

After indexing, use `/doc-search` or the ChipOS MCP tool:

```python
mcp__chipos__rag_search_knowledge_base(
    query="How do I authenticate API requests?",
    tags=["api", "authentication"],
    match_count=5
)
```

### Source ID Format

```
file_{filename}_{hash}
```

Example: `file_api-reference_md_abc123`

## Index Management

### Check Index Status

```
/doc-index Show indexing status for this project
```

### Update Index

```
/doc-index Re-index changed files since last indexing
```

### Remove from Index

```
/doc-index Remove docs/deprecated/ from knowledge base
```

## Best Practices

1. **Index before searching** - Run `/doc-index` after adding new docs
2. **Use tags** - Add consistent tags for better filtering
3. **Update regularly** - Re-index after documentation changes
4. **Chunk size** - Keep chunks 512-1024 tokens for best retrieval

## ChipOS App Pack

- **Tier:** Free
- **App ID:** documentation
- **Extension:** chipos-documentation
- **RAG Endpoint:** `mcp.futureatoms.com/mcp`
