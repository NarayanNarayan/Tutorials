# Database

database/sql patterns: connections, queries, prepared statements, transactions.

## Files

- `DatabaseSQL.go` - In-memory demo using database/sql patterns

## Notes

For a real database, add a driver (e.g. `github.com/mattn/go-sqlite3`) to go.mod.
This tutorial uses an in-memory mock to avoid external dependencies.

## How to Run

```bash
go run DatabaseSQL.go
```
