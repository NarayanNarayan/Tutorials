# 00 — Setup

Get Joern running in Docker and run your first query against the sample code.

---

## 1. Start the container

```bash
cd 00-setup
docker compose up -d
docker compose ps
```

```
NAME             STATUS
joern-tutorial   Up 5 seconds
```

The image is **5.79 GB** — the first pull takes a while. Joern bundles a JVM and a
frontend for every supported language, which is where the size goes.

Joern is not a server. The container runs `sleep infinity` so you can exec into it;
nothing listens on a port unless you start [server mode](../15-server/).

### Pinning

Joern publishes **no version-tagged images**. The registry holds exactly two tags:

```
master   nightly
```

There is no `latest`, so `docker pull ghcr.io/joernio/joern` fails with
`not found`. The compose file uses `nightly`.

That makes the image a moving target. If you need reproducibility, pin the digest:

```bash
docker inspect ghcr.io/joernio/joern:nightly --format '{{index .RepoDigests 0}}'
```

and put that in `.env` as `JOERN_IMAGE=ghcr.io/joernio/joern@sha256:…`.

## 2. Open the shell

```bash
./joern.sh
```

```
     ██╗ ██████╗ ███████╗██████╗ ███╗   ██╗
     ██║██╔═══██╗██╔════╝██╔══██╗████╗  ██║
     ██║██║   ██║█████╗  ██████╔╝██╔██╗ ██║
joern>
```

## 3. Import the sample and query it

```scala
importCode.c("/sample/c")
```

```
Code successfully imported. You can now query it using `cpg`.
Adding default overlays to base CPG
```

Then:

```scala
cpg.method.name.l
```
```
List(greet, <global>, ping_host, read_entry, read_entry_checked, greet_safe,
     sanitize, ping_host_safe, main, <global>, MAX_NAME, <operator>.assignment,
     <operator>.alloc, strcpy, printf, sprintf, system, ...)
```

Note that operators (`<operator>.assignment`) and external functions (`strcpy`,
`printf`) appear alongside your own functions. That is the CPG being honest about
what it knows.

```scala
cpg.call.name("strcpy").method.name.l
```
```
List(greet)
```

One call to `strcpy`, in `greet`. You have just done static analysis.

## 4. Running scripts instead

Interactive is good for exploration; scripts are good for anything you want to repeat.

```bash
./joern.sh --script /scripts/probe1.sc
```

Put `.sc` files in `00-setup/scripts/`, which is mounted at `/scripts`.

You can also pipe:

```bash
echo 'cpg.method.name.l' | ./joern.sh
```

## 5. What is mounted where

| Host | Container | Purpose |
|---|---|---|
| `00-setup/sample/` | `/sample` (read-only) | The code under analysis |
| `00-setup/workspace/` | `/workspace` | Joern's parsed CPGs, persisted |
| `00-setup/scripts/` | `/scripts` | Your `.sc` scripts |
| `00-setup/out/` | `/out` | Exported graphs and reports |

Because `/workspace` is a volume, a CPG you import survives a container restart — you
can `open("c")` next time instead of re-parsing. See [02-importing](../02-importing/).

## 6. The CLI tools

The shell is one of several binaries in `/opt/joern/joern-cli/`:

| Tool | Purpose |
|---|---|
| `joern` | The interactive shell |
| `joern-parse` | Parse code to a CPG file, no shell |
| `joern-export` | Export a CPG to DOT / GraphML / Neo4j |
| `joern-scan` | Run the bundled query database |
| `joern-slice` | Extract a subgraph |
| `joern-flow` | Data-flow queries from the command line |
| `joern-vectors` | Feature vectors for ML |
| `c2cpg.sh`, `javasrc2cpg`, `pysrc2cpg`, … | Language frontends |

Run them through the container:

```bash
docker compose exec joern joern-parse /sample/c --output /out/c.cpg.bin
```

## 7. Memory

Joern is memory-hungry on real codebases. The compose file sets `-Xmx4g`; override it:

```bash
JOERN_JAVA_OPTS=-Xmx12g docker compose up -d
```

And make sure Docker Desktop itself is allowed more than its 2 GB default, or the JVM
will be killed partway through parsing.

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `ghcr.io/joernio/joern:latest: not found` | There is no `latest`. Use `nightly` or `master`. |
| Killed while importing | JVM heap or Docker memory. Raise both. |
| `stat C:/Program Files/Git/...` | Git Bash path mangling. `joern.sh` sets `MSYS_NO_PATHCONV=1`; otherwise use `//sample`. |
| Import is slow | Normal on first run; the CPG is cached in `/workspace`. |
| Queries return nothing | Usually a consumed traversal — see [05](../05-traversals/#the-single-use-trap). |
| Data-flow queries return nothing | The dataflow overlay may not be applied. See [08](../08-data-flow/). |

## Files here

| File | Purpose |
|---|---|
| `docker-compose.yml` | The container, commented. |
| `joern.sh` | Open the shell, or run a script. |
| `sample/` | The code under analysis — C, Java, Python. |
| `scripts/` | Verified probe scripts used throughout the tutorial. |
| `workspace/`, `out/` | Generated; git-ignored. |

**Next:** [01 — Code Property Graphs](../01-cpg-concepts/)
