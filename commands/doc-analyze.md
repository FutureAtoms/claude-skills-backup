# /doc-analyze - Documentation Gap Analysis

Analyze codebase for documentation gaps using the DocAgent Reader and Verifier agents.

## Workflow

1. **Scan Codebase Structure**
   - Find all source files (Python, TypeScript, JavaScript, etc.)
   - Extract module/class/function definitions
   - Identify public APIs vs internal implementation

2. **Extract Existing Documentation**
   - Parse docstrings, JSDoc comments, type annotations
   - Find README files, API docs, tutorials
   - Detect inline comments and code annotations

3. **Identify Documentation Gaps**
   - Functions/classes missing docstrings
   - Public APIs without usage examples
   - Complex logic without explanatory comments
   - Outdated docs that don't match code

4. **Generate Gap Report**

## Analysis Categories

### Code Documentation Gaps

```markdown
## Missing Docstrings

| File                 | Function/Class        | Lines  | Priority |
| -------------------- | --------------------- | ------ | -------- |
| src/api/users.py     | create_user()         | 45-67  | HIGH     |
| src/utils/helpers.ts | formatDate            | 12-18  | MEDIUM   |
| src/models/order.py  | Order.calculate_total | 89-112 | HIGH     |

## Outdated Documentation

| File            | Issue               | Last Code Change | Last Doc Update |
| --------------- | ------------------- | ---------------- | --------------- |
| src/auth/jwt.py | Return type changed | 2024-01-15       | 2023-06-20      |
```

### Project Documentation Gaps

```markdown
## Missing Project Docs

- [ ] CONTRIBUTING.md - No contribution guide
- [ ] API.md - No API reference
- [ ] CHANGELOG.md - No version history
- [ ] Architecture diagram - Complex project structure undocumented
```

## Priority Scoring

| Priority     | Criteria                                        |
| ------------ | ----------------------------------------------- |
| **CRITICAL** | Public API without any documentation            |
| **HIGH**     | Exported functions missing docstrings           |
| **MEDIUM**   | Internal functions with complex logic           |
| **LOW**      | Simple utility functions, self-explanatory code |

## Output Format

```json
{
  "summary": {
    "total_functions": 156,
    "documented": 89,
    "missing_docs": 67,
    "outdated_docs": 12,
    "coverage_percent": 57
  },
  "gaps": [
    {
      "file": "src/api/users.py",
      "symbol": "create_user",
      "type": "function",
      "priority": "HIGH",
      "reason": "Public API, no docstring",
      "suggested_template": "..."
    }
  ],
  "recommendations": [
    "Add docstrings to 23 public API functions",
    "Update 12 outdated docstrings",
    "Create API.md for endpoint documentation"
  ]
}
```

## Usage Examples

### Analyze Current Directory

```
/doc-analyze Analyze documentation coverage for this project
```

### Analyze Specific Directory

```
/doc-analyze Analyze docs in src/api/ directory only
```

### Focus on Public APIs

```
/doc-analyze Find undocumented public APIs that need docs first
```

## Integration with RAG

After analysis, use `/doc-index` to index existing documentation into the ChipOS knowledge base for semantic search.

## ChipOS App Pack

- **Tier:** Free
- **App ID:** documentation
- **Extension:** chipos-documentation
