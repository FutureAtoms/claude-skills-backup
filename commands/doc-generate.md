# /doc-generate - AI Documentation Generator

Generate documentation using the DocAgent multi-agent system with RAG context.

## DocAgent Architecture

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

## Generation Workflow

1. **Reader Agent** parses code:
   - Extract function signature, parameters, return type
   - Identify dependencies and imports
   - Find related code (callers, callees)

2. **Searcher Agent** finds context:
   - Query RAG knowledge base for similar patterns
   - Find existing documentation for related functions
   - Look up API conventions and style guides

3. **Writer Agent** generates documentation:
   - Create docstring following detected style (Google, NumPy, Sphinx)
   - Write usage examples based on test cases
   - Generate parameter descriptions from types

4. **Verifier Agent** validates:
   - Check docstring matches actual signature
   - Verify examples are syntactically correct
   - Ensure consistency with project style

## Docstring Styles

### Google Style (Python)

```python
def calculate_total(items: list[Item], discount: float = 0.0) -> Decimal:
    """Calculate the total price for a list of items.

    Args:
        items: List of Item objects to sum.
        discount: Optional discount percentage (0.0 to 1.0).

    Returns:
        The total price as a Decimal after applying discount.

    Raises:
        ValueError: If discount is not between 0.0 and 1.0.

    Example:
        >>> items = [Item(price=10.00), Item(price=20.00)]
        >>> calculate_total(items, discount=0.1)
        Decimal('27.00')
    """
```

### JSDoc Style (TypeScript/JavaScript)

```typescript
/**
 * Calculate the total price for a list of items.
 *
 * @param items - Array of Item objects to sum
 * @param discount - Optional discount percentage (0.0 to 1.0)
 * @returns The total price after applying discount
 * @throws {RangeError} If discount is not between 0.0 and 1.0
 *
 * @example
 * const items = [{ price: 10 }, { price: 20 }];
 * const total = calculateTotal(items, 0.1);
 * console.log(total); // 27
 */
```

### NumPy Style (Scientific Python)

```python
def fit_model(X, y, learning_rate=0.01, epochs=100):
    """
    Fit a machine learning model to the training data.

    Parameters
    ----------
    X : array-like of shape (n_samples, n_features)
        Training input samples.
    y : array-like of shape (n_samples,)
        Target values.
    learning_rate : float, default=0.01
        Learning rate for gradient descent.
    epochs : int, default=100
        Number of training iterations.

    Returns
    -------
    model : FittedModel
        The trained model object.

    See Also
    --------
    predict : Make predictions using a fitted model.
    evaluate : Evaluate model performance.

    Examples
    --------
    >>> X = [[1, 2], [3, 4], [5, 6]]
    >>> y = [0, 1, 0]
    >>> model = fit_model(X, y, learning_rate=0.1)
    """
```

## Usage Examples

### Generate for Single Function

```
/doc-generate Write docstring for the authenticate_user function in src/auth.py
```

### Generate for Module

```
/doc-generate Generate documentation for all public functions in src/api/users.py
```

### Generate README

```
/doc-generate Create a README.md for this project with installation and usage sections
```

### Generate API Reference

```
/doc-generate Create API reference documentation for the src/api/ module
```

## Output Formats

- **Inline docstrings** - Inserted directly into source files
- **Markdown files** - README.md, API.md, CONTRIBUTING.md
- **Sphinx/MkDocs** - RST or Markdown for documentation sites
- **OpenAPI/Swagger** - For REST API documentation

## ChipOS App Pack

- **Tier:** Free
- **App ID:** documentation
- **Extension:** chipos-documentation
