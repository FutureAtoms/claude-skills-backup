# /doc-search - Semantic Documentation Search

Search indexed documentation using ChipOS RAG knowledge base with semantic understanding.

## Search Architecture

```
┌──────────────────┐     ┌──────────────────┐     ┌──────────────────┐
│   User Query     │────▶│  Query Routing   │────▶│  Unified Search  │
│                  │     │  (Intent-based)  │     │  (RAG + Vector)  │
└──────────────────┘     └──────────────────┘     └──────────────────┘
                                                          │
                         ┌────────────────────────────────┼────────────────────────────────┐
                         │                                │                                │
                 ┌───────▼───────┐              ┌─────────▼─────────┐           ┌─────────▼─────────┐
                 │   Crawled     │              │   Code Examples   │           │   File Uploads    │
                 │   Pages       │              │                   │           │   (Docling)       │
                 └───────────────┘              └───────────────────┘           └───────────────────┘
                                                          │
                                                  ┌───────▼───────┐
                                                  │   Reranking   │
                                                  │   (Cross-enc) │
                                                  └───────────────┘
```

## Search Capabilities

### Semantic Search

Natural language queries that understand meaning:

```
/doc-search How do I handle authentication errors?
```

### Filtered Search

Narrow results by metadata:

```
/doc-search Find API examples for user creation with tag:api
```

### Source-Specific Search

Search within specific documentation:

```
/doc-search Search React patterns in frontend docs source:docs/frontend
```

## Query Types

| Query Type      | Example                         | Routing             |
| --------------- | ------------------------------- | ------------------- |
| Conceptual      | "What is dependency injection?" | Summaries + docs    |
| How-to          | "How do I configure logging?"   | Guides + examples   |
| Reference       | "List all HTTP status codes"    | API reference       |
| Troubleshooting | "Fix connection timeout error"  | Debug docs + issues |

## Search Filters

### By Tags

```
/doc-search authentication tag:security tag:api
```

### By Source

```
/doc-search database connection source:docs/backend
```

### By Content Type

```
/doc-search React component type:code
/doc-search Installation guide type:documentation
```

### By Date

```
/doc-search API changes since:2024-01-01
```

## Output Format

### Standard Results

```markdown
## Search Results for: "authentication flow"

### 1. OAuth 2.0 Authentication Guide (0.89 similarity)

**Source:** docs/auth/oauth.md | **Section:** Authentication Flow

> The OAuth 2.0 flow begins with redirecting the user to the
> authorization endpoint. Upon successful authentication, the
> server returns an authorization code...

### 2. JWT Token Validation (0.82 similarity)

**Source:** src/auth/jwt.py | **Section:** validate_token()

> def validate_token(token: str) -> dict:
> """Validate JWT token and return decoded payload."""
> ...

### 3. Session Management (0.76 similarity)

**Source:** docs/auth/sessions.md | **Section:** Session Lifecycle

> Sessions are created after successful authentication and
> stored in Redis with a configurable TTL...
```

### JSON Output

```json
{
  "query": "authentication flow",
  "results": [
    {
      "title": "OAuth 2.0 Authentication Guide",
      "source": "docs/auth/oauth.md",
      "section": "Authentication Flow",
      "similarity": 0.89,
      "content": "The OAuth 2.0 flow begins...",
      "metadata": {
        "tags": ["auth", "oauth", "security"],
        "last_updated": "2024-01-15"
      }
    }
  ],
  "total_results": 15,
  "search_time_ms": 124
}
```

## Advanced Search

### Boolean Operators

```
/doc-search authentication AND oauth NOT deprecated
```

### Phrase Search

```
/doc-search "connection pool" configuration
```

### Wildcard Search

```
/doc-search config* setting*
```

## Usage Examples

### Find API Documentation

```
/doc-search How do I create a new user via the API?
```

### Search Code Examples

```
/doc-search Show me examples of error handling in Python
```

### Find Configuration Options

```
/doc-search What environment variables are available?
```

### Search Across Projects

```
/doc-search Database migration patterns project:backend
```

## Integration with Other Commands

1. **Index first:** Use `/doc-index` to add docs to knowledge base
2. **Search:** Use `/doc-search` to find relevant information
3. **Generate:** Use `/doc-generate` to create missing documentation
4. **Analyze:** Use `/doc-analyze` to find gaps in coverage

## MCP Tool Usage

Direct RAG query via ChipOS MCP:

```python
mcp__chipos__rag_search_knowledge_base(
    query="authentication flow",
    tags=["auth"],
    match_count=10,
    similarity_threshold=0.5
)
```

## ChipOS App Pack

- **Tier:** Free
- **App ID:** documentation
- **Extension:** chipos-documentation
- **RAG Endpoint:** `mcp.futureatoms.com/mcp`
