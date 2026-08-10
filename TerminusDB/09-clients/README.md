# 09 — Clients

Official client libraries for JavaScript and Python. Both wrap the same HTTP API, so
nothing here is unavailable to `curl` — they exist for ergonomics: a WOQL builder,
connection handling, and typed responses.

Both were installed and run against the live 12.0.6 server for this section.

---

## Version reality check

| | Package | Latest | Status against server 12.0.6 |
|---|---|---|---|
| JavaScript | `@terminusdb/terminusdb-client` | **12.0.0** | Current. Matches the server. |
| Python | `terminusdb-client` | **10.2.6** | Two majors behind. Works for core operations — verified below. |

The Python client's newest release (10.2.6) declares `python_requires >=3.8,<3.12`, so on
Python 3.12 or later pip resolves back to **10.2.4**, which has no upper pin. That is
what gets installed on a modern Python, and what was tested here.

**It works.** Connecting, reading, WOQL, branches, insert and delete all behaved
correctly against 12.0.6. What you do not get is client-side support for anything added
after v10 — so for GraphQL, and for newer version-control ergonomics, call the HTTP API
directly. If you need a pinned, supported stack in Python, use 3.11.

---

## JavaScript

### Install

```bash
npm install @terminusdb/terminusdb-client
```

### Connect

```javascript
const TerminusClient = require("@terminusdb/terminusdb-client");
const { WOQL } = TerminusClient;

const client = new TerminusClient.WOQLClient("http://localhost:6363", {
  user: "admin",
  organization: "admin",
  key: "root",
});
client.db("example");
```

`client.db(name)` sets the working database; `client.checkout(branch)` switches branch.

### Server info

```javascript
const info = await client.info();
console.log(info["api:info"].terminusdb.version);   // 12.0.6
```

### Documents

```javascript
// read
const films = await client.getDocument({ type: "Film", as_list: true, unfold: false });
films.map((f) => f["@id"]);
// [ 'Film/Night%20Shift+2022', 'Film/Paper%20Moonlight+2018', … ]

const one = await client.getDocument({ id: "Country/Ireland" });

// write — arguments are POSITIONAL, not an options object
client.author("me");

await client.addDocument(
  [{ "@type": "Country", name: "France" }],
  {},           // query params, e.g. { graph_type: "schema" }
  "example",    // database id
  "add a country"
);

await client.updateDocument(
  [{ "@id": "Country/France", "@type": "Country", name: "France" }],
  {}, "example", "fix"
);

await client.deleteDocument({ id: "Country/France" }, "example", "remove");
```

> The write methods take positional arguments:
> `addDocument(json, params, dbId, message)`,
> `updateDocument(json, params, dbId, message, …, create)`,
> `deleteDocument(params, dbId, message)`. The commit author comes from
> `client.author("name")`, not from the call. Passing `{author, message}` where `dbId`
> belongs yields the confusing `Unknown database: admin/[object Object]`.

Every read parameter from [03-documents](../03-documents/) — `type`, `id`, `ids`,
`skip`, `count`, `unfold`, `as_list`, `graph_type` — is accepted here.

### WOQL

```javascript
const q = WOQL.and(
  WOQL.triple("v:F", "@schema:title", "v:Title"),
  WOQL.triple("v:F", "@schema:year", "v:Year")
);

const result = await client.query(q);
console.log(result["api:variable_names"]);   // [ 'F', 'Title', 'Year' ]
console.log(result.bindings[0]);
// { F: 'Film/The%20Tide+2021',
//   Title: { '@type': 'xsd:string', '@value': 'The Tide' },
//   Year:  { '@type': 'xsd:integer', '@value': 2021 } }
```

Variables are `v:Name`; predicates take the `@schema:` prefix. The builder has 110
methods — the full list and the traps (`order_by` direction, `distinct`) are in
[04-woql](../04-woql/).

### Branches

```javascript
const branches = await client.getBranches();
Object.keys(branches);                       // [ 'main' ]

await client.branch("dev");                  // create from current
client.checkout("dev");                      // switch
await client.rebase({ rebase_from: "admin/example/local/branch/main" });
client.checkout("main");
```

### Schema

```javascript
const schema = await client.getSchema();
await client.addDocument(
  [{ "@type": "Class", "@id": "Award",
     "@key": { "@type": "Lexical", "@fields": ["name"] }, name: "xsd:string" }],
  { graph_type: "schema", author: "me", message: "add Award" }
);
```

### GraphQL

The JS client has no GraphQL helper; use `fetch`:

```javascript
const res = await fetch("http://localhost:6363/api/graphql/admin/example", {
  method: "POST",
  headers: {
    "Content-Type": "application/json",
    Authorization: "Basic " + Buffer.from("admin:root").toString("base64"),
  },
  body: JSON.stringify({ query: "query { Film { title year } }" }),
});
console.log((await res.json()).data);
```

Runnable versions of all of the above: [`javascript/`](javascript/).

---

## Python

### Install

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install terminusdb-client
```

On Python 3.12+ this installs 10.2.4. It pulls a large dependency tree (Sphinx, black,
ruff and friends are declared as runtime dependencies), so prefer a virtual environment.

### Connect

```python
from terminusdb_client import Client, WOQLQuery

client = Client("http://localhost:6363")
client.connect(user="admin", password="root", team="admin", db="example")

info = client.info()
print(info["api:info"]["terminusdb"]["version"])    # 12.0.6
```

Note `team=` — the v10 client's name for what the server calls the organization.

### Documents

```python
films = list(client.get_documents_by_type("Film"))
print(sorted(f["title"] for f in films))
# ['Night Shift', 'Paper Moonlight', 'Salt Roads', 'Second Wave', 'The Tide']

ireland = client.get_document("Country/Ireland")
# {'@id': 'Country/Ireland', '@type': 'Country', 'name': 'Ireland'}

ids = client.insert_document(
    {"@type": "Country", "name": "Portugal"},
    commit_msg="python client insert",
)
# ['terminusdb:///data/Country/Portugal']

client.replace_document(
    {"@id": "Country/Portugal", "@type": "Country", "name": "Portugal"},
    commit_msg="fix",
)
client.delete_document("Country/Portugal", commit_msg="cleanup")
```

### WOQL

```python
q = WOQLQuery().triple("v:F", "@schema:title", "v:Title")
result = client.query(q)

for row in result["bindings"]:
    print(row["F"], row["Title"]["@value"])
# Film/Night%20Shift+2022 Night Shift
# Film/Paper%20Moonlight+2018 Paper Moonlight
# …
```

The Python builder chains rather than nesting:

```python
q = (WOQLQuery()
     .triple("v:F", "@schema:title", "v:Title")
     .triple("v:F", "@schema:year", "v:Year")
     .greater("v:Year", 2020))
```

### Branches

```python
client.get_all_branches()
# [{'@id': 'Branch/main', '@type': 'Branch', 'name': 'main',
#   'head': 'ValidCommit/9vgkero1wfde1hwmqleuiy2if0sgi28'}]

client.create_branch("dev")
client.checkout("dev")
```

`get_all_branches` returns full branch documents, not names — take `["name"]` from each.

### Schema and object mapping

v10 ships `WOQLSchema` with dataclass-style modelling:

```python
from terminusdb_client.woqlschema import WOQLSchema, DocumentTemplate

schema = WOQLSchema()

class Country(DocumentTemplate):
    _schema = schema
    name: str

schema.commit(client, commit_msg="add Country")
```

Convenient, but it is a v10 abstraction — it does not know about newer schema features
(`@oneOf`, `@unfoldable`, `Foreign`). For those, post schema documents directly, exactly
as [02-schema](../02-schema/) shows.

### GraphQL

No client support. Use `requests`:

```python
import requests

r = requests.post(
    "http://localhost:6363/api/graphql/admin/example",
    auth=("admin", "root"),
    json={"query": "query { Film { title year } }"},
)
print(r.json()["data"])
```

Runnable versions: [`python/`](python/).

---

## Which to use

| Task | Recommendation |
|---|---|
| Node/browser app | JS client. Current, complete. |
| Python data pipeline | Python client for CRUD and WOQL; `requests` for GraphQL. |
| GraphQL from anywhere | Any HTTP client. The endpoint is plain JSON-over-POST. |
| Bulk loading | The Document API directly, one big array. |
| Ops and scripting | The [CLI](../08-cli/). |
| A language with no client | The HTTP API. Everything is REST + JSON. |

There is no official Java, Go, Rust or C# client. The API is simple enough that this is
rarely a problem — see [15-reference](../15-reference/) for the endpoint list.

## Traps

| Trap | Fix |
|---|---|
| Python: `pip install terminusdb-client` gives 10.2.4 | Expected on 3.12+. 10.2.6 pins `<3.12`. |
| Python: heavy dependency tree | Use a virtual environment. |
| Python: `team=` vs organization | v10 calls it `team`; it is the organization. |
| No GraphQL in either client | Use `fetch` / `requests` against `/api/graphql/...`. |
| JS: `order_by("v:Y","desc",q)` | Direction must be a pair: `order_by(["v:Y","desc"], q)`. |
| Both: untyped literal comparisons | Wrap with `literal(value, "xsd:date")`. |

**Next:** [10 — Administration](../10-administration/)
