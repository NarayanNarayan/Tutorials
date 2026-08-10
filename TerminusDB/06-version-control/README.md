# 06 — Version control

This is what makes TerminusDB unusual. The database has commits, branches, diffs,
merges and time travel — not as an audit-log feature bolted on the side, but as the
storage model itself. Every write is already a commit; you are using it whether you
know it or not.

If you have used git, the vocabulary transfers. The semantics differ in one important
place — see [§6 on merging](#6-merging-with-apply), which is where people get bitten.

---

## Contents

1. [Commits](#1-commits)
2. [Reading the log](#2-reading-the-log)
3. [Document history](#3-document-history)
4. [Time travel](#4-time-travel)
5. [Branching](#5-branching)
6. [Merging with `apply`](#6-merging-with-apply)
7. [Diff and patch](#7-diff-and-patch)
8. [Reset](#8-reset)
9. [Squash](#9-squash)
10. [Rebase](#10-rebase)
11. [Traps](#11-traps)

---

## 1. Commits

Every write creates one. `author` and `message` are parameters on every write:

```bash
curl -s -u admin:root -X POST \
  "http://localhost:6363/api/document/admin/example?author=alice&message=add%20a%20film" \
  -H 'Content-Type: application/json' -d '[{"@type":"Country","name":"France"}]'
```

The commit id comes back in a header:

```
Terminusdb-Data-Version: branch:8q9p3vel7gxm6dva86frddfoopt1e64
```

A commit is atomic across **both graphs** — change a class and a document in one
request and they land together, or not at all. Schema history and data history are the
same history.

## 2. Reading the log

```bash
../00-setup/tdb.sh log admin/example
```

```
8q9p3vel7gxm6dva86frddfoopt1e64
--------------------------------
Date: 2026-08-10T15:00:13+00:00
Author: gqltest
Message: cleanup

7tyy49pp03go8yt674h1f8ww9j8n89t
--------------------------------
Date: 2026-08-10T15:00:03+00:00
Author: gqltest
Message: add country via graphql
```

Useful flags:

```bash
../00-setup/tdb.sh log admin/example --json          # machine-readable
../00-setup/tdb.sh log admin/example --count 5       # last five
../00-setup/tdb.sh log admin/example --start 10      # skip ten
../00-setup/tdb.sh log admin/example --verbose       # extra commit metadata
```

The commit history is itself a queryable graph at `admin/example/local/_commits`, so
you can run WOQL over your own history — "which commits touched this class", "who
writes most often".

## 3. Document history

Per-document, rather than per-database:

```bash
../00-setup/tdb.sh history admin/example --id 'Film/The%20Tide+2021'
```

```
o9cjs8nwzv6h7zyecf5bvyoyjpnbcze
--------------------------------
Date: 2026-08-10T14:29:47+00:00
Author: tutorial
Message: load data
```

```bash
# just when it was created / last touched
../00-setup/tdb.sh history admin/example --id 'Film/The%20Tide+2021' --created
../00-setup/tdb.sh history admin/example --id 'Film/The%20Tide+2021' --updated
```

On databases that predate this feature, run `enrich-history` once to backfill the
change-tracking metadata.

> **Passing ids on the command line.** A `Lexical` key joins fields with `+` and
> URI-escapes them, so the id of *The Tide* is literally the string
> `Film/The%20Tide+2021`. Pass that string as-is to the CLI and to
> `curl -G --data-urlencode`; both handle the encoding for you. If you build the query
> string by hand you must **double-encode** — `%2520` for the `%20`, `%2B` for the `+` —
> because otherwise the server decodes `%20` to a space and `+` to a space, and looks
> for a document that does not exist. This is the single most common "document not
> found" on a document that plainly exists.

## 4. Time travel

There is no time-travel API, because there does not need to be one. Swap the branch for
a commit in the [resource path](../01-fundamentals/#3-resource-paths) and every read
endpoint reads the past:

```bash
# now
curl -s -u admin:root "http://localhost:6363/api/document/admin/example?type=Film&as_list=true"

# as of one commit
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/example/local/commit/o9cjs8nwzv6h7zyecf5bvyoyjpnbcze?type=Film&as_list=true"
```

The same works for GraphQL and WOQL:

```
POST /api/graphql/admin/example/local/commit/<id>
POST /api/woql/admin/example/local/commit/<id>
```

Commit paths are **read-only**. To change history-as-of-then, branch from it.

## 5. Branching

```bash
../00-setup/tdb.sh branch create admin/example/local/branch/dev \
  --origin admin/example/local/branch/main
```
```
admin/example/local/branch/dev branch created
```

```bash
../00-setup/tdb.sh db list admin/example --branches
```
```
TerminusDB
│
└── admin/example
    ├── dev
    └── main
```

Branching copies nothing — it writes a pointer, so it is instant regardless of database
size. Branch from a **commit** to resurrect an old state as a working branch:

```bash
../00-setup/tdb.sh branch create admin/example/local/branch/rescue \
  --origin admin/example/local/commit/o9cjs8nwzv6h7zyecf5bvyoyjpnbcze
```

Then address the branch anywhere a path is taken:

```bash
curl -s -u admin:root -X POST \
  "http://localhost:6363/api/document/admin/example/local/branch/dev?author=dev&message=work" \
  -H 'Content-Type: application/json' \
  -d '[{"@type":"Film","title":"Dev Cut","year":2025,"genre":"drama","chapters":["One"],"seatGrid":[[1]]}]'
```

```bash
../00-setup/tdb.sh branch delete admin/example/local/branch/dev
```

Branches are cheap and are the right tool for a risky migration, a bulk import you want
to inspect before publishing, or a per-environment view of the same data.

## 6. Merging with `apply`

**Read this section carefully — `apply` is not `git merge`.**

`apply` takes the difference between two commits and replays it onto your branch. It is
a *patch*, not a three-way merge. The difference matters as soon as both branches have
moved.

### The trap

Suppose `dev` branched from `main`, then each branch gained a film:

```
            ┌── dev  (+ Dev Cut)
main ───────┤
            └── main (+ Main Cut)
```

The intuitive command is wrong:

```bash
../00-setup/tdb.sh diff admin/example --before-commit main --after-commit dev
```
```json
[{"@op":"Delete","@delete":{"@id":"Film/Main%20Cut+2025", …}},
 {"@op":"Insert","@insert":{"@id":"Film/Dev%20Cut+2025", …}}]
```

That diff says *"to turn main into dev, delete Main Cut and insert Dev Cut"* — which is
true, and which is not what you wanted. Applying it does exactly that, and **Main Cut is
gone**:

```bash
../00-setup/tdb.sh apply admin/example --before-commit main --after-commit dev \
  -a merger -m 'merge dev'
# Successfully applied
# → main now has Dev Cut, and has LOST Main Cut
```

### The fix: diff from the common ancestor

Use the commit `dev` forked from as the *before*:

```bash
../00-setup/tdb.sh diff admin/example \
  --before-commit 8q9p3vel7gxm6dva86frddfoopt1e64 \
  --after-commit dev
```
```json
[{"@op":"Insert","@insert":{"@id":"Film/Dev%20Cut+2025", …}}]
```

Only the insert. Applying *that* keeps both:

```bash
../00-setup/tdb.sh apply admin/example \
  --before-commit 8q9p3vel7gxm6dva86frddfoopt1e64 \
  --after-commit dev -a merger -m 'merge dev'
```
```
Successfully applied
→ main has BOTH Main Cut and Dev Cut
```

Find the fork point in `tdb.sh log` for the branch — it is the newest commit the two
share.

`apply` options worth knowing:

| Flag | Effect |
|---|---|
| `--before-commit` / `--after-commit` | The two ends of the diff. |
| `--match-final-state` (default `true`) | Allow a conflicting patch if the end state matches anyway. |
| `--keep` | Skeleton of fields to preserve as context. |
| `--type` | Commit style; currently only `squash`. |

## 7. Diff and patch

`diff` works on three levels.

**Two commits or branches:**

```bash
../00-setup/tdb.sh diff admin/example --before-commit main --after-commit dev
```

**One document across commits:**

```bash
../00-setup/tdb.sh diff admin/example \
  --before-commit main --after-commit dev --docid 'Film/The%20Tide+2021'
```

**Two JSON documents, no database involved** — a pure function, handy for testing:

```bash
../00-setup/tdb.sh diff \
  --before '{"a":1,"b":2}' --after '{"a":1,"b":3}'
```

Patches are JSON with `@op` of `Insert`, `Delete` or `SwapValue`:

```json
[{"@op":"Insert","@insert":{"@id":"Film/Dev%20Cut+2025","@type":"Film", …}}]
```

Paging for large diffs: `--start` and `--count`.

The HTTP equivalents are `/api/diff` and `/api/apply`, which take `before_commit`,
`after_commit`, `commit_info`, `match_final_state` and `keep` in a JSON body.

## 8. Reset

Move a branch pointer to any commit:

```bash
../00-setup/tdb.sh reset admin/example/local/branch/main \
  admin/example/local/commit/o9cjs8nwzv6h7zyecf5bvyoyjpnbcze
```

This is `git reset --hard`: the branch now points at that commit and the newer commits
are no longer on the branch. They are **not deleted** — the layers survive, so if you
kept the commit id you can reset forward again. Get it from `log --json` before you
reset, or from a `Terminusdb-Data-Version` header you saved.

This is the standard "undo a bad import" move: reset to the commit before it.

## 9. Squash

Collapse a branch's history into a single commit:

```bash
../00-setup/tdb.sh squash admin/example/local/branch/dev -a me -m 'squashed dev'
```
```
Squashed: 'admin/example/local/commit/ec3elnmnxew5riuuheq3ggu6rtg3oy7'
       to 'admin/example/local/commit/ihvjrge0na0iqfkfcvveitckzg46yw2'
```

Squash prints the new commit; it does **not** move the branch for you. Follow it with a
`reset` to that commit to actually adopt the squashed history.

Use it after a noisy import that produced hundreds of commits. It reduces layer depth,
which improves read performance — related to [`optimize`](../12-performance/), though
that operates at the storage level rather than the history level.

## 10. Rebase

Replay one branch's commits onto another:

```bash
../00-setup/tdb.sh rebase admin/example/local/branch/main \
  admin/example/local/branch/dev --author me
```

The first path is the branch being changed, the second supplies the commits. Unlike
`apply`, this preserves individual commits rather than collapsing them into a patch.
Conflicts are reported rather than silently resolved.

## 11. Traps

| Trap | What happens |
|---|---|
| `apply` with `--before-commit main` | Deletes anything on `main` that is missing from the other branch. Diff from the **common ancestor**. |
| Hand-built id in a URL | `%20` and `+` decode to spaces. Double-encode, or use `--data-urlencode`. |
| Expecting `squash` to move the branch | It only creates the commit. `reset` to it afterwards. |
| Writing to a commit path | Read-only. Branch from it first. |
| Assuming `reset` destroys data | Layers survive. Keep the commit id and you can go back. |
| Forgetting `--author`/`--message` | A history of "cli: document insert" tells you nothing later. |
| Thousands of tiny commits | Layer depth slows reads. Batch writes; `squash` and `optimize` after. |

---

## A worked workflow

Import risky data without endangering `main`:

```bash
# 1. isolate
../00-setup/tdb.sh branch create admin/example/local/branch/import --origin admin/example/local/branch/main

# 2. note the fork point — you will need it to merge
../00-setup/tdb.sh log admin/example/local/branch/import --json --count 1

# 3. load
curl -s -u admin:root -X POST \
  "http://localhost:6363/api/document/admin/example/local/branch/import?author=import&message=vendor%20feed" \
  -H 'Content-Type: application/json' --data-binary @vendor.json

# 4. inspect
curl -s -u admin:root -X POST http://localhost:6363/api/graphql/admin/example/local/branch/import \
  -H 'Content-Type: application/json' -d '{"query":"query { _count(Film: {}) }"}'

# 5. merge, diffing from the fork point
../00-setup/tdb.sh apply admin/example \
  --before-commit <fork-point> --after-commit import -a me -m 'merge vendor feed'

# 6. tidy up
../00-setup/tdb.sh branch delete admin/example/local/branch/import
../00-setup/tdb.sh optimize admin/example
```

## Exercises

1. Add a film, note the commit, delete it, then prove it is still readable.
2. Branch, change a film's budget on the branch, and diff just that document.
3. Undo your last three commits on `main` — then undo the undo.
4. Why can two branches with the same `Lexical`-keyed document merge cleanly, while two
   `Random`-keyed documents produce duplicates?

<details>
<summary>Answers</summary>

1. Save the `Terminusdb-Data-Version` header from the insert, delete the document, then
   read it from `admin/example/local/commit/<that id>`.
2. `diff admin/example --before-commit main --after-commit <branch> --docid 'Film/…'`.
3. `reset` to the commit three back (from `log --json`), then `reset` forward to the
   commit id you noted first. Nothing was destroyed.
4. A `Lexical` id is derived from content, so both branches produce the *same* id and
   the patches converge on one document. `Random` ids differ per branch, so each side
   inserts a distinct document and you get two.

</details>

**Next:** [07 — Collaboration](../07-collaboration/)
