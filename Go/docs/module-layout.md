# Module Layout

## Packages

- One package per directory
- Package name matches directory (usually)
- Exported identifiers start with uppercase letter

## go.mod

Defines the module path and dependencies:

```
module tutorials/go

go 1.22
```

## Directory Conventions

```
project/
├── cmd/
│   └── myapp/
│       └── main.go      # application entry points
├── internal/
│   └── auth/            # packages not importable outside module
├── pkg/
│   └── api/             # public library packages (optional convention)
└── go.mod
```

## internal/

Packages under `internal/` can only be imported by code inside the parent tree. The compiler enforces this.

## Workspaces (go.work)

For monorepos with multiple modules:

```bash
go work init ./module-a ./module-b
```

## Versioning

Follow semantic import versioning: `/v2` suffix in module path for major version 2+.

See [09-packages-modules](../09-packages-modules/) for examples.
