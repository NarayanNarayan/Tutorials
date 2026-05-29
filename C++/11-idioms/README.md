# C++ Pattern Idioms

C++-specific patterns and idioms beyond the cross-language catalog.

## Idioms in This Section

| Idiom | File | Description |
|-------|------|-------------|
| PIMPL | `PIMPL.cpp` | Pointer to implementation — hide details |

## Related Idioms Elsewhere

| Idiom | Location |
|-------|----------|
| RAII | [`../03-memory/RAII.cpp`](../03-memory/RAII.cpp) |
| CRTP | [`../09-advanced/CRTP.cpp`](../09-advanced/CRTP.cpp) |

## Run

```bash
g++ -std=c++17 -o pimpl PIMPL.cpp && ./pimpl
```

Cross-language GoF: [Design-Patterns/](../../Design-Patterns/)

## In the Wild

- **PIMPL**: Qt private headers, ABI-stable libraries
- **RAII**: Smart pointers, lock guards, file handles
- **CRTP**: `std::enable_shared_from_this`, static polymorphism
