# 07 — Collaboration

Version control within one server is [section 06](../06-version-control/). This section
is version control **between** servers: clone, push, pull, fetch, remotes, and offline
transfer with bundles.

The model is git's. A database has a `local` repository and any number of named remotes;
`origin` is the conventional first one.

Every command below was run against a live 12.0.6 server, cloning and pushing between
two databases on the same instance — which is also the easiest way to try this
yourself.

---

## Contents

1. [Clone](#1-clone)
2. [Remotes](#2-remotes)
3. [Push](#3-push)
4. [Fetch and pull](#4-fetch-and-pull)
5. [Bundle and unbundle](#5-bundle-and-unbundle)
6. [Concat](#6-concat)
7. [Collaboration patterns](#7-collaboration-patterns)
8. [Traps](#8-traps)

---

## 1. Clone

```bash
../00-setup/tdb.sh clone "http://localhost:6363/admin/example" admin/cloned \
  --user admin --password root
```
```
Cloning the remote 'origin'
Database created: admin/cloned
```

You now have a full copy — data, schema and **entire history**:

```bash
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/cloned?type=Film&as_list=true&unfold=false"
```
→ the same 5 films.

The remote URL is `<server>/<organization>/<database>`. Options:

| Flag | Purpose |
|---|---|
| `--user` / `--password` | Basic auth on the remote. |
| `--token` | Machine access token instead. |
| `--organization` | Owner for the local copy. |
| `--label` / `--comment` | Metadata for the local copy. |
| `--remote` | Name for the remote (default `origin`). |
| `--public` | Make the local copy public. |

Cloning between two servers is identical — point at the other host.

## 2. Remotes

A clone gets `origin` automatically:

```bash
../00-setup/tdb.sh remote list admin/cloned
```
```
Remotes: ["origin"]
```

Manage them:

```bash
../00-setup/tdb.sh remote add     admin/example upstream http://other:6363/admin/example
../00-setup/tdb.sh remote get-url admin/cloned  origin
../00-setup/tdb.sh remote set-url admin/cloned  origin http://new-host:6363/admin/example
../00-setup/tdb.sh remote remove  admin/example upstream
```

Several remotes on one database is normal — an upstream you pull from and a fork you
push to.

## 3. Push

```bash
../00-setup/tdb.sh push admin/cloned --user admin --password root
```
```
Pushing to remote 'origin'
Remote updated (head is bdb022095d8fcd2eade9dfaa82a0fd2f45800121)
```

Whatever you committed locally is now on the remote.

| Flag | Purpose |
|---|---|
| `--branch` | Local branch to push (default `main`). |
| `--remote-branch` | Branch name on the remote, if different. |
| `--remote` | Which remote (default `origin`). |
| `--prefixes` | Also send the database's prefix map. |
| `--user` / `--password` / `--token` | Credentials. |

Pushing a non-fast-forward change is rejected — pull and reconcile first, as in git.

## 4. Fetch and pull

`fetch` retrieves remote commits without touching your branch:

```bash
../00-setup/tdb.sh fetch admin/cloned --user admin --password root
```
```
admin/cloned fetch: "00bc59ade7454815d8e4cbbb1ab7f2df816fc08a" with updated repository head = true
```

`pull` fetches *and* advances your branch:

```bash
../00-setup/tdb.sh pull admin/cloned --user admin --password root
```
```
Pulling from remote 'origin'
Remote up to date
Local branch updated (fast-forward)
```

When it cannot fast-forward, you get the divergence rather than an automatic merge.
Reconcile with [`apply` or `rebase`](../06-version-control/) — and remember `apply`
needs the **common ancestor** as its `--before-commit`.

Fetch first when you only want to *look* at what changed:

```bash
../00-setup/tdb.sh fetch admin/cloned --user admin --password root
../00-setup/tdb.sh diff admin/cloned --before-commit main --after-commit origin/main
```

## 5. Bundle and unbundle

For air-gapped transfer, backups, or shipping a dataset as a file. A bundle is the whole
database — history included — in one file.

```bash
docker exec terminusdb-tutorial \
  /app/terminusdb/terminusdb bundle admin/example -o /tmp/example.bundle
```
```
Writing to '/tmp/example.bundle'
Bundle successful
```
```
-rw-r--r-- 1 root root 31939 /tmp/example.bundle
```

Restore into a fresh database:

```bash
../00-setup/tdb.sh db create admin/restored
docker exec terminusdb-tutorial \
  /app/terminusdb/terminusdb unbundle admin/restored /tmp/example.bundle
```
```
Unbundling '/tmp/example.bundle'
Unbundle successful
```

→ all 5 films, and the commit log, present in `admin/restored`.

Write the bundle into the mounted `./data` folder to get it onto your host:

```bash
docker exec terminusdb-tutorial \
  /app/terminusdb/terminusdb bundle admin/example -o /data/example.bundle
ls 00-setup/data/example.bundle
```

Bundles beat volume tarballs for most purposes: they are per-database, portable across
versions, and preserve history. Use a volume snapshot only for whole-server disaster
recovery. See [13-import-export](../13-import-export/).

## 6. Concat

`concat` builds a commit from base layers supplied on stdin — a low-level tool for
assembling a database from parts, mostly used by tooling rather than by hand:

```bash
echo "<commit-spec-1> <commit-spec-2>" | \
  ../00-setup/tdb.sh concat admin/target --author me --message 'combine layers'
```

Add `--json` to get a machine-readable commit id back.

## 7. Collaboration patterns

**Central shared database.** Everyone clones one server, works on branches, pushes.
Closest to a normal database with better auditing. Enforce access with
[roles](../10-administration/).

**Fork and pull request.** Each person clones to their own server or organization, works
independently, and pushes to their own remote. Integration is a `fetch` plus an `apply`
from the common ancestor. Good when contributors are not mutually trusted.

**Publish and subscribe.** A curated database is the upstream; consumers clone and
`pull` for updates but never push. This is the "data product" pattern — versioned
reference data your consumers can pin to a commit.

**Offline exchange.** `bundle`, move the file, `unbundle`. History survives, so a
returning bundle can still be diffed against what you have.

## 8. Traps

| Trap | What happens |
|---|---|
| Credentials on every command | `push`/`pull`/`fetch`/`clone` each need `--user`/`--password` or `--token`. There is no stored credential helper. |
| Push rejected | Non-fast-forward. Pull and reconcile first. |
| `pull` merged nothing | It fast-forwards only. Divergence needs `apply`/`rebase`. |
| `apply` after a pull deletes data | Diff from the common ancestor, not from your branch head. See [06 §6](../06-version-control/#6-merging-with-apply). |
| Bundle written to `/tmp` and then "lost" | `/tmp` is inside the container. Write to `/data`, which is mounted. |
| Cloning does not copy users | Access control lives in `_system`, per server. Recreate roles on the target. |

---

## Try it end to end

```bash
# clone the tutorial database to a second local database
../00-setup/tdb.sh clone "http://localhost:6363/admin/example" admin/cloned \
  --user admin --password root

# change the clone
curl -s -u admin:root -X POST \
  "http://localhost:6363/api/document/admin/cloned?author=me&message=new%20film" \
  -H 'Content-Type: application/json' \
  -d '[{"@type":"Film","title":"Clone Story","year":2026,"genre":"drama","chapters":["One"],"seatGrid":[[1]]}]'

# push it back
../00-setup/tdb.sh push admin/cloned --user admin --password root

# it is now in admin/example
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/example?type=Film&as_list=true&unfold=false"

# tidy up
curl -s -u admin:root -X DELETE http://localhost:6363/api/db/admin/cloned
```

**Next:** [08 — CLI reference](../08-cli/)
