# 10 — Administration

Users, roles, capabilities and organizations. TerminusDB's access control is
**capability-based**: a user is granted a *role* over a *scope*, and a role is a set of
*actions*.

```
User  ──granted──>  Role (set of actions)  ──over──>  Scope (database or organization)
```

All of this lives in the server's own database, `_system`, which is an ordinary
TerminusDB database — so permissions are themselves versioned and queryable.

---

## Contents

1. [The default setup](#1-the-default-setup)
2. [Users](#2-users)
3. [Actions](#3-actions)
4. [Roles](#4-roles)
5. [Capabilities](#5-capabilities)
6. [Organizations](#6-organizations)
7. [Authentication options](#7-authentication-options)
8. [Hardening a deployment](#8-hardening-a-deployment)

---

## 1. The default setup

A fresh server has three users and two roles:

```bash
../00-setup/tdb.sh user get
```
```
'admin' has id: 'User/admin'
'anonymous' has id: 'User/anonymous'
```

```bash
../00-setup/tdb.sh role get
```
```
'Admin Role' has id: 'Role/admin'
  and actions: [branch,class_frame,clone,commit_read_access,commit_write_access,
                create_database,delete_database,fetch,instance_read_access,
                instance_write_access,manage_capabilities,meta_read_access,
                meta_write_access,push,rebase,schema_read_access,schema_write_access]

'Consumer Role' has id: 'Role/consumer'
  and actions: [class_frame,clone,commit_read_access,fetch,instance_read_access,
                meta_read_access,schema_read_access]
```

`admin` has everything. `consumer` is the ready-made read-only role — usually what you
want for reporting or an application that only reads.

`anonymous` is the identity used for unauthenticated requests; it starts with no
capabilities, which is why an unauthenticated call gets a 401.

## 2. Users

```bash
../00-setup/tdb.sh user create alice --password secret123
```
```
User 'alice' added with id terminusdb://system/data/User/alice
```

```bash
../00-setup/tdb.sh user get                      # all users
../00-setup/tdb.sh user get alice                # one
../00-setup/tdb.sh user password alice --password new-secret
../00-setup/tdb.sh user delete alice
```

Changing the admin password — remember `TERMINUSDB_ADMIN_PASS` only applies at store
initialisation, so this is the only way on a running server:

```bash
../00-setup/tdb.sh user password admin --password 'a-real-password'
```

A new user can authenticate but can do nothing until granted a capability:

```bash
curl -s -u alice:secret123 "http://localhost:6363/api/document/admin/example?type=Country"
# api:forbidden
```

## 3. Actions

The complete set. There are no others:

| Action | Grants |
|---|---|
| `create_database` | Create databases in the scope. |
| `delete_database` | Delete them. |
| `class_frame` | Read class frames (for form generation). |
| `clone` | Clone the database. |
| `fetch` | Fetch from it as a remote. |
| `push` | Push to it. |
| `branch` | Create and delete branches. |
| `rebase` | Rebase branches. |
| `instance_read_access` | Read data. |
| `instance_write_access` | Write data. |
| `schema_read_access` | Read the schema. |
| `schema_write_access` | Change the schema. |
| `meta_read_access` | Read database metadata. |
| `meta_write_access` | Change it. |
| `commit_read_access` | Read commit history. |
| `commit_write_access` | Write commit metadata. |
| `manage_capabilities` | Grant and revoke capabilities — i.e. admin. |

Note the separation of `instance_*` from `schema_*`: you can let a team write data while
forbidding schema changes, which is exactly the right default for application accounts.

## 4. Roles

A role is a named set of actions:

```bash
../00-setup/tdb.sh role create reader instance_read_access schema_read_access
```
```
Role added: terminusdb://system/data/Role/reader
```

```bash
../00-setup/tdb.sh role create writer \
  instance_read_access instance_write_access schema_read_access
```

```bash
../00-setup/tdb.sh role get                      # all
../00-setup/tdb.sh role get Role/reader          # one
../00-setup/tdb.sh role update Role/reader instance_read_access
../00-setup/tdb.sh role delete Role/reader
```

Useful roles in practice:

| Role | Actions | For |
|---|---|---|
| `reader` | `instance_read_access schema_read_access` | Dashboards, reporting. |
| `writer` | + `instance_write_access` | Application service accounts. |
| `modeller` | + `schema_write_access` | Developers changing the model. |
| `brancher` | + `branch rebase commit_read_access` | People running migrations. |

## 5. Capabilities

A capability binds user + role + scope:

```bash
../00-setup/tdb.sh capability grant alice admin/example reader
```
```
Granted [reader] to 'alice' over 'admin/example'
```

Now the read works and the write does not:

```bash
curl -s -u alice:secret123 \
  "http://localhost:6363/api/document/admin/example?type=Country&as_list=true"
```
```json
[{"@id":"Country/Ireland","@type":"Country","name":"Ireland"},
 {"@id":"Country/Spain","@type":"Country","name":"Spain"}]
```

```bash
curl -s -u alice:secret123 -X POST \
  "http://localhost:6363/api/document/admin/example?author=alice&message=nope" \
  -H 'Content-Type: application/json' -d '[{"@type":"Country","name":"Nope"}]'
```
```json
{"api:status":"api:forbidden",
 "action":"'@schema':'Action/instance_write_access'",
 "api:message":"Access to 'UserDatabase/…' is not authorised with action
                '@schema':'Action/instance_write_access' and auth
                'terminusdb://system/data/User/alice'"}
```

The error names the exact missing action, which makes debugging permissions pleasant.

Grant several roles at once, revoke the same way:

```bash
../00-setup/tdb.sh capability grant  alice admin/example reader writer
../00-setup/tdb.sh capability revoke alice admin/example writer
```

Scope an entire organization instead of one database:

```bash
../00-setup/tdb.sh capability grant alice admin reader --scope-type organization
```

`--scope-type` accepts `database` (default), `organization`, or `ids` when you are
passing raw ids rather than names.

## 6. Organizations

Organizations namespace databases and act as a capability scope:

```bash
../00-setup/tdb.sh organization create acme
```
```
Organization added: terminusdb://system/data/Organization/acme
```

```bash
../00-setup/tdb.sh organization get
```
```
'admin' has id: 'Organization/admin'
'acme' has id: 'Organization/acme'
```

```bash
../00-setup/tdb.sh db create acme/products --organization acme
../00-setup/tdb.sh organization delete acme
```

Granting a role over an organization covers every database in it, including ones created
later — the usual way to onboard a team.

## 7. Authentication options

**Basic auth** is the default and what this tutorial uses:

```bash
curl -u admin:root http://localhost:6363/api/info
```

**JWT** for integrating an existing identity provider:

| Variable | Purpose |
|---|---|
| `TERMINUSDB_JWT_ENABLED` | Turn it on. |
| `TERMINUSDB_SERVER_JWKS_ENDPOINT` | Where to fetch signing keys. |
| `TERMINUSDB_JWT_ISSUER` / `TERMINUSDB_JWT_AUDIENCE` | Claims to validate. |
| `TERMINUSDB_JWT_AGENT_NAME_PROPERTY` | Claim holding the username. |
| `TERMINUSDB_JWT_SCOPES_ENABLED` / `TERMINUSDB_JWT_SCOPES_CLAIM` | Map scopes to capabilities. |
| `TERMINUSDB_JWT_CLOCK_TOLERANCE` | Clock skew allowance. |
| `TERMINUSDB_OIDC_ISSUER_URL` | OIDC discovery. |

Then send `Authorization: Bearer <token>` instead of basic auth.

**Insecure user header** — `TERMINUSDB_INSECURE_USER_HEADER_ENABLED` lets a trusted proxy
assert the user via a header. It is exactly as dangerous as it sounds: only ever behind a
gateway that strips that header from client requests.

## 8. Hardening a deployment

The tutorial defaults are deliberately convenient and deliberately unsafe.

1. **Change the admin password.**
   ```bash
   ../00-setup/tdb.sh user password admin --password "$(openssl rand -base64 24)"
   ```
2. **Do not expose 6363 directly.** The compose file binds `127.0.0.1` on purpose.
   Terminate TLS at a reverse proxy — the server speaks plain HTTP.
3. **Give applications their own users**, with `instance_*` but not `schema_*`, and
   never `manage_capabilities`.
4. **Turn off stack traces:** `TERMINUSDB_EXPOSE_STACK_TRACES=false`.
5. **Use `_FILE` secrets** rather than inline environment variables:
   ```yaml
   environment:
     TERMINUSDB_ADMIN_PASS_FILE: /run/secrets/tdb_admin
   secrets:
     - tdb_admin
   ```
   Setting both `TERMINUSDB_ADMIN_PASS` and `TERMINUSDB_ADMIN_PASS_FILE` is an error.
6. **Back up the volume or bundle regularly** — see [13](../13-import-export/).
7. **Remember access control is per server.** Cloning a database does not carry users or
   capabilities with it; recreate them on the target.

## Traps

| Trap | Reality |
|---|---|
| Editing `TERMINUSDB_ADMIN_PASS` on a running server | Ignored. Only used at store init. Use `user password`. |
| New user can log in but does nothing | Authentication ≠ authorisation. Grant a capability. |
| Role changes not taking effect | Roles are referenced by capability; re-check the grant scope. |
| Expecting cloned permissions | They live in `_system`, per server. |
| `anonymous` has access | It has none by default — but do not grant it any. |

**Next:** [11 — Schema migration](../11-schema-migration/)
