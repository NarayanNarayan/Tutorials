# 08 — CLI reference

Complete reference for the TerminusDB 12.0.6 command line, taken from the binary's own
`--help` output rather than from documentation.

The CLI can do everything the HTTP API can, plus a few things it cannot — `store init`,
`serve`, `bundle`, `concat`.

---

## Running it

The binary is at `/app/terminusdb/terminusdb` inside the container and is **not on
`$PATH`**. Use the wrapper from [00-setup](../00-setup/):

```bash
../00-setup/tdb.sh <command>          # bash
.\..\00-setup\tdb.ps1 <command>       # PowerShell
```

or the full path:

```bash
docker exec -i terminusdb-tutorial /app/terminusdb/terminusdb <command>
```

General shape:

```
terminusdb [command] [subcommand] [positional args] [flags]
```

Flags accept both `--snake_case` and `--kebab-case`. Most have a single-letter short
form. Every command takes `--help` / `-h` and `--impersonate <user>`.

## Command index

```
apply      branch    bundle    capability  clone    concat   db      diff
doc        fetch     help      history     list     log      migration
optimize   organization        pull        push     query    rebase  remote
reset      role      rollup    serve       squash   store    test    triples
unbundle   user      enrich-history
```

## Resource paths

Most commands take a `DB_SPEC`:

| Form | Meaning |
|---|---|
| `admin/example` | `main` branch of `example` in org `admin` |
| `admin/example/local/branch/dev` | a specific branch |
| `admin/example/local/commit/<id>` | a specific commit, read-only |
| `admin/example/local/branch/main/instance` | just the data graph |
| `admin/example/local/branch/main/schema` | just the schema graph |
| `admin/example/_meta` | database metadata |
| `admin/example/local/_commits` | the commit graph |
| `_system` | the server's own database |

---

## Databases

### `db create DATABASE_SPEC`

```bash
../00-setup/tdb.sh db create admin/example --label 'Film Example' --comment 'Tutorial'
```

| Flag | Default | Purpose |
|---|---|---|
| `-o, --organization` | `admin` | Owning organization. |
| `-l, --label` | — | Human-readable name. |
| `-c, --comment` | — | Description. |
| `-p, --public` | `false` | Publicly readable. |
| `-k, --schema` | `true` | Create with a schema. `false` for schemaless. |
| `-d, --data_prefix` | `terminusdb:///data/` | URI prefix for instance data. |
| `-s, --schema_prefix` | `terminusdb:///schema#` | URI prefix for schema. |
| `-x, --prefixes` | `{}` | Extra prefixes, as JSON. |

### `db list [DB_SPEC …]`

```bash
../00-setup/tdb.sh db list
../00-setup/tdb.sh db list admin/example --branches
```
```
TerminusDB
│
└── admin/example
    └── main
```

`-b, --branches` · `-v, --verbose` · `-j, --json`

### `db update DATABASE_SPEC`

Change `--label`, `--comment`, `--public`, `--schema`, `--prefixes` on an existing
database.

### `db delete DATABASE_SPEC`

Permanent. There is no confirmation prompt.

---

## Documents

### `doc get DATABASE_SPEC`

```bash
../00-setup/tdb.sh doc get admin/example --type Film --as-list
../00-setup/tdb.sh doc get admin/example --id 'Film/The%20Tide+2021'
```

| Flag | Default | Purpose |
|---|---|---|
| `-g, --graph_type` | `instance` | `instance` or `schema`. |
| `-i, --id` | — | One document. |
| `--ids` | — | List of ids. |
| `-t, --type` | — | Filter by class. |
| `-s, --skip` | `0` | Offset. |
| `-c, --count` | unlimited | How many. |
| `-l, --as_list` | `false` | JSON array instead of JSON lines. |
| `-u, --unfold` | `true` | Expand subdocuments. |
| `-m, --minimized` | `true` | Strip whitespace. |
| `-z, --compress_ids` | `true` | Abbreviate ids with prefixes. |
| `-q, --query` | — | Filter-by-example template. |

### `doc insert DATABASE_SPEC`

```bash
../00-setup/tdb.sh doc insert admin/example --data '{"@type":"Country","name":"France"}'
cat data.json | ../00-setup/tdb.sh doc insert admin/example --message 'bulk load'
```

| Flag | Default | Purpose |
|---|---|---|
| `-d, --data` | stdin | The documents. |
| `-m, --message` | `cli: document insert` | Commit message. |
| `-a, --author` | `admin` | Commit author. |
| `-g, --graph_type` | `instance` | Insert schema instead. |
| `-j, --raw_json` | `false` | Unvalidated JSON documents. |
| `-f, --full_replace` | `false` | Delete existing content first. |
| `-s, --merge_repeats` | `false` | Merge repeated ids. |
| `-r, --require-migration` | `false` | Require an inferrable migration. |
| `-x, --allow-destructive-migration` | `false` | Permit a destructive one. |

### `doc replace DATABASE_SPEC`

Same flags, plus `-c, --create` to insert when the document is missing (upsert).
Replace is wholesale — omitted properties are removed.

### `doc delete DATABASE_SPEC`

```bash
../00-setup/tdb.sh doc delete admin/example --id 'Country/France'
../00-setup/tdb.sh doc delete admin/example --type Review
../00-setup/tdb.sh doc delete admin/example --nuke
```

`-i, --id` · `-t, --type` · `-d, --data` · `-n, --nuke` · `-a` · `-m` · `-g`

---

## Querying

### `query DB_SPEC QUERY`

Runs WOQL in the CLI dialect — **capitalised variables and fully-qualified IRIs**
(see [04-woql §1](../04-woql/#1-three-dialects)).

```bash
../00-setup/tdb.sh query admin/example "t(S, P, O)"
../00-setup/tdb.sh query admin/example "t(F, 'terminusdb:///schema#title', T)"
```

| Flag | Default | Purpose |
|---|---|---|
| `-j, --json` | `false` | JSON results. |
| `-o, --optimize` | `true` | Allow query reordering. |
| `-l, --library` | — | Load a WOQL library of defined predicates. |
| `-a`, `-m` | — | Author/message — writes commit. |

---

## History and version control

### `log DB_SPEC`

`-j, --json` · `-s, --start` · `-c, --count` · `-v, --verbose`

### `history DB_SPEC --id ID`

Per-document history. `-k, --created` · `-u, --updated` · `-s` · `-c` · `-j` · `-v`

### `diff [Path]`

```bash
# two commits or branches
../00-setup/tdb.sh diff admin/example --before-commit main --after-commit dev
# one document
../00-setup/tdb.sh diff admin/example -p main -s dev --docid 'Film/The%20Tide+2021'
# two JSON documents, no database
../00-setup/tdb.sh diff --before '{"a":1}' --after '{"a":2}'
```

| Flag | Purpose |
|---|---|
| `-b, --before` / `-a, --after` | Literal JSON documents. |
| `-p, --before_commit` / `-s, --after_commit` | Commits or branches. |
| `-d, --docid` | Restrict to one document. |
| `-k, --keep` | Fields to retain as context. Default `{"@id":true,"_id":true}`. |
| `-c, --copy_value` | Keep explicit copies of list diffs. |
| `-n, --start` / `-l, --count` | Page the results. |

### `apply [Path]`

Replays the difference between two commits onto a branch.

```bash
../00-setup/tdb.sh apply admin/example \
  --before-commit <common-ancestor> --after-commit dev -a me -m 'merge dev'
```

`-p, --before_commit` · `-s, --after_commit` · `-f, --match_final_state` (default
`true`) · `-k, --keep` · `-t, --type` (only `squash`) · `-a` · `-m`

> Not a three-way merge. Using your own branch head as `--before-commit` **deletes**
> anything it has that the other branch lacks. See
> [06 §6](../06-version-control/#6-merging-with-apply).

### `branch create BRANCH_SPEC` / `branch delete BRANCH_SPEC`

```bash
../00-setup/tdb.sh branch create admin/example/local/branch/dev \
  --origin admin/example/local/branch/main
```

`-o, --origin` — the branch or commit to fork from, or `false` for an empty branch.

### `reset BRANCH_SPEC COMMIT_OR_COMMIT_SPEC`

Point a branch at a commit. Nothing is deleted.

### `squash DATABASE_SPEC`

Collapse history into one commit. Prints the new commit; **does not move the branch** —
`reset` to it afterwards. `-a` · `-m` · `-j`

### `rebase TO_DATABASE_SPEC FROM_DATABASE_SPEC`

Replay commits from the second onto the first. `-a, --author`

### `migration BRANCH_SPEC`

Schema migrations — see [11-schema-migration](../11-schema-migration/).

`-o, --operations` (JSON) · `-t, --target` · `-d, --dry_run` · `-v` · `-a` · `-m`

### `enrich-history DB_SPEC`

Backfills change-tracking metadata on legacy commits, needed before `fast=true` on the
history endpoint. `-f, --force` · `-d, --diagnose`

---

## Remotes

```bash
../00-setup/tdb.sh clone URI DB_SPEC --user U --password P
../00-setup/tdb.sh push  DB_SPEC     --user U --password P
../00-setup/tdb.sh pull  BRANCH_SPEC --user U --password P
../00-setup/tdb.sh fetch DB_SPEC     --user U --password P
```

All four accept `--user`/`--password` or `--token`, plus `--remote` (default `origin`).
`push` also takes `--branch`, `--remote-branch` and `--prefixes`. `clone` takes
`--organization`, `--label`, `--comment`, `--public`.

```bash
../00-setup/tdb.sh remote add     DB_SPEC NAME URL
../00-setup/tdb.sh remote remove  DB_SPEC NAME
../00-setup/tdb.sh remote set-url DB_SPEC NAME URL
../00-setup/tdb.sh remote get-url DB_SPEC NAME
../00-setup/tdb.sh remote list    DB_SPEC
```

See [07-collaboration](../07-collaboration/).

---

## Import, export, transfer

### `triples dump GRAPH_SPEC` / `load` / `update`

```bash
../00-setup/tdb.sh triples dump admin/example/local/branch/main/schema
../00-setup/tdb.sh triples load admin/example/local/branch/main/instance /data/extra.ttl
```

`-f, --format turtle` is the only supported format. `load` appends; `update` replaces.

### `bundle DATABASE_SPEC` / `unbundle DATABASE_SPEC FILE`

```bash
../00-setup/tdb.sh bundle admin/example -o /data/example.bundle
../00-setup/tdb.sh unbundle admin/restored /data/example.bundle
```

### `concat DB_SPEC`

Builds a commit from base layers given on stdin. `-a` · `-m` · `-j`

---

## Administration

```bash
../00-setup/tdb.sh user create alice --password secret
../00-setup/tdb.sh user password alice --password new-secret
../00-setup/tdb.sh user get [USER_ID]
../00-setup/tdb.sh user delete alice

../00-setup/tdb.sh role create reader instance_read_access schema_read_access
../00-setup/tdb.sh role update ROLE_ID ACTIONS…
../00-setup/tdb.sh role get [ROLE_ID]
../00-setup/tdb.sh role delete ROLE_ID

../00-setup/tdb.sh capability grant  alice admin/example reader
../00-setup/tdb.sh capability revoke alice admin/example reader

../00-setup/tdb.sh organization create acme
../00-setup/tdb.sh organization get [NAME]
../00-setup/tdb.sh organization delete acme
```

Valid role actions:

```
create_database   delete_database   class_frame     clone
fetch             push              branch          rebase
instance_read_access   instance_write_access
schema_read_access     schema_write_access
meta_read_access       meta_write_access
commit_read_access     commit_write_access
manage_capabilities
```

`capability grant/revoke` take `-s, --scope_type` = `database` (default),
`organization`, or `ids`. Full detail in [10-administration](../10-administration/).

---

## Server and storage

| Command | Purpose |
|---|---|
| `serve` | Run the server. The container's entrypoint. |
| `store init --key PASSWORD` | Initialise storage. Run once, by the entrypoint. |
| `optimize DB_SPEC` | Compact layers. Works on `_system` and `_meta` too. |
| `rollup DATABASE_SPEC` | Build an optimisation layer for the current commit. |
| `test` | Run the server's internal test suite. |
| `list` | Alias of `db list`. |
| `help` | Same as `--help`. |

See [12-performance](../12-performance/) for `optimize` and `rollup`.

---

## Global flags

| Flag | Effect |
|---|---|
| `-h, --help` | Help for that command or subcommand. |
| `--impersonate USER` | Run as another user. Requires admin. |
| `-a, --author` | Commit author, on writing commands. |
| `-m, --message` | Commit message, on writing commands. |
| `-j, --json` | Machine-readable output, where supported. |

## Traps

| Trap | Fix |
|---|---|
| `executable file not found in $PATH` | Use `/app/terminusdb/terminusdb`, or `tdb.sh`. |
| `stat C:/Program Files/Git/app/...` | Git Bash path mangling — use `tdb.sh` or `//app/...`. |
| `v:X` in `query` | CLI WOQL uses capitalised bare variables. |
| `"@schema:title"` in `query` | Returns nothing silently. Use the full IRI. |
| `[INFO] auto-optimize plugin loaded` in output | Startup noise on stderr. Harmless; redirect with `2>/dev/null`. |
| `db delete` asked nothing | It never does. |

**Next:** [09 — Clients](../09-clients/)
