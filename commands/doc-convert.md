# /doc-convert - Documentation Format Conversion

Convert documentation between formats using IBM Docling's document processing.

## Supported Conversions

| From     | To       | Use Case               |
| -------- | -------- | ---------------------- |
| Markdown | RST      | Sphinx documentation   |
| Markdown | HTML     | Static site generation |
| RST      | Markdown | GitHub/GitLab READMEs  |
| PDF      | Markdown | Import legacy docs     |
| DOCX     | Markdown | Import Word documents  |
| HTML     | Markdown | Web content extraction |
| Jupyter  | Markdown | Notebook documentation |

## Conversion Workflow

```
┌──────────────────┐     ┌──────────────────┐     ┌──────────────────┐
│   Source Doc     │────▶│  Docling Parser  │────▶│  Target Format   │
│  (PDF/MD/RST)    │     │  (Document Model)│     │  (MD/RST/HTML)   │
└──────────────────┘     └──────────────────┘     └──────────────────┘
```

### Docling Processing Steps

1. **Parse Source** - Extract document structure
2. **Build Model** - Create intermediate representation
3. **Transform** - Apply format-specific rules
4. **Render** - Output in target format

## Format-Specific Features

### Markdown to RST

````markdown
# My Title

Some **bold** and _italic_ text.

## Section

- Item 1
- Item 2

```python
print("hello")
```
````

↓ Converts to ↓

```rst
My Title
========

Some **bold** and *italic* text.

Section
-------

* Item 1
* Item 2

.. code-block:: python

   print("hello")
```

### PDF to Markdown

```
/doc-convert Convert docs/legacy-spec.pdf to Markdown
```

Uses Docling's advanced PDF parser:

- Table extraction with structure preservation
- Image extraction with captions
- Header hierarchy detection
- Code block recognition

### DOCX to Markdown

```
/doc-convert Convert design-doc.docx to Markdown for GitHub
```

Preserves:

- Headings and styles
- Tables
- Images (extracted to assets/)
- Lists and formatting

## Batch Conversion

### Convert Directory

```
/doc-convert Convert all RST files in docs/ to Markdown
```

### Convert with Options

```
/doc-convert Convert README.md to RST with Sphinx cross-references
```

## Output Options

### Preserve Structure

```yaml
output:
  preserve_structure: true # Keep same directory layout
  create_assets_dir: true # Extract images to assets/
  generate_index: true # Create index.md/index.rst
```

### Link Handling

```yaml
links:
  convert_internal: true # Update internal links to new format
  preserve_external: true # Keep external links unchanged
  add_ref_labels: true # Add RST reference labels
```

## Usage Examples

### Single File Conversion

```
/doc-convert Convert API.rst to Markdown
```

### PDF Import

```
/doc-convert Import this PDF specification as Markdown documentation
```

### Documentation Site Migration

```
/doc-convert Migrate Sphinx RST docs to MkDocs Markdown format
```

### Jupyter to Docs

```
/doc-convert Convert notebooks/ to documentation with code and outputs
```

## Integration Notes

- Use `/doc-index` after conversion to add to RAG knowledge base
- Use `/doc-analyze` before conversion to identify broken links
- Converted files preserve git history when replacing in-place

## ChipOS App Pack

- **Tier:** Free
- **App ID:** documentation
- **Extension:** chipos-documentation
