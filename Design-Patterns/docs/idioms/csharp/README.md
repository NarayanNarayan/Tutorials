# C# Pattern Idioms

Language-specific patterns (no standalone C# language track — examples live here).

## Idioms

| Idiom | File | Description |
|-------|------|-------------|
| Async/Await TAP | `AsyncAwaitTap.cs` | Task-based asynchronous pattern |
| Records as DTOs | `RecordsAsDtos.cs` | Immutable data transfer with records |

## Run

```bash
cd ../../..   # Design-Patterns root
dotnet run --project DesignPatterns.csproj -p:PatternFile=docs/idioms/csharp/AsyncAwaitTap.cs
dotnet run --project DesignPatterns.csproj -p:PatternFile=docs/idioms/csharp/RecordsAsDtos.cs
```

## In the Wild

- **TAP**: `Task`, `async`/`await`, `ConfigureAwait`
- **Records**: C# 9+ `record` for value-based equality DTOs
- **Polly**: Resilience patterns alongside async
