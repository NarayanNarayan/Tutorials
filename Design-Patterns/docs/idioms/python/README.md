# Python Pattern Idioms

Language-specific patterns that complement the cross-language GoF catalog.

## Idioms

| Idiom | File | Description |
|-------|------|-------------|
| Context Managers | `ContextManagers.py` | RAII-style resource cleanup with `with` |
| Descriptors | `Descriptors.py` | Managed attribute access via `__get__` / `__set__` |

## Run

```bash
python3 ContextManagers.py
python3 Descriptors.py
```

## Relation to GoF

- **Context Managers** — implements Scope Guard / RAII without GoF class hierarchy
- **Descriptors** — used by `@property`, ORMs, and validation frameworks

## In the Wild

- **`contextlib`**: `@contextmanager` decorator for generator-based contexts
- **Django ORM**: Descriptors on model fields
- **`open()`**: Built-in context manager for files
