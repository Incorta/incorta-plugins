# Install, update, uninstall

Everything you do from your own machine, in one place, for the plugins of the data engineering
toolkit in the Incorta marketplace: `incorta-data-engineer`, `incorta-load-optimizer`,
`incorta-mv-migration` and `incorta-schema-migration`.

## The two values

| Value | Example | Where it comes from |
|---|---|---|
| `<host>` | `incorta.example.com` | The host people open Incorta Analytics on |
| `<tenant>` | `default` | The Incorta tenant: the `!<tenant>` in `https://<host>/incorta/!<tenant>/` |

The **core MCP endpoint** of the tenant is then `https://<host>/incorta/mcp/<tenant>`. It is
not the analytics address: that one answers a web page, this one answers JSON.

## Before you start

* **Claude Code**, signed in.
* **Incorta 8.3 or later, with the core MCP server and its core tools.** An older release has no
  `/incorta/mcp/` endpoint, or lacks the tools the skills name. When a session starts, each
  plugin reads the cluster's version and tells you whether it is compatible.
* **The MCP server switched on for the tenant**, in the CMC: the tenant's **MCP Server**
  settings. Their **Tools** setting turns tool groups on and off; see *CMC groups* below.
* **[`uv`](https://docs.astral.sh/uv/) on your PATH.** `incorta-data-engineer` and
  `incorta-load-optimizer` each start a small local MCP server with `uv run`; the first start downloads its pinned Python dependencies.
* **`npm` on your PATH** (it comes with [Node.js](https://nodejs.org/)). Each plugin is the npm
  package `@incorta/<plugin>`, and Claude Code fetches it with your npm client; no package script
  runs and nothing is installed globally. The version check runs on the `node` that comes with it.

## Install

### 1. Connect the tenant's core MCP server

The skills call its tools. Without it they have nothing to call.

```bash
claude mcp add --scope user --transport http incorta 'https://<host>/incorta/mcp/<tenant>'
```

`--scope user` keeps the server for every directory; the default `local` scope binds it to the
directory you ran the command in. The first tool call opens a browser to sign in to Incorta as
yourself.

### 2. Add the marketplace

In a Claude Code session:

```
/plugin marketplace add Incorta/incorta-plugins
```

### 3. Install the plugins

```
/plugin install incorta-data-engineer@incorta-plugins
/plugin install incorta-load-optimizer@incorta-plugins
/plugin install incorta-mv-migration@incorta-plugins
/plugin install incorta-schema-migration@incorta-plugins
```

Install only the ones you need. `incorta-load-optimizer`, `incorta-mv-migration` and `incorta-schema-migration` depend on
`incorta-data-engineer` and install it too. When `incorta-load-optimizer` is enabled, it asks for **Incorta MCP endpoint**: give `https://<host>/incorta/mcp/<tenant>`.
Change it later in `/config`.

Run `/reload-plugins`, or start a new session.

## CMC groups

The core MCP server serves its tools in groups that an administrator turns on and off in the
CMC, in the tenant's **MCP Server** settings under **Tools**. **Data Modeling**, **Data
Loading**, **Materialized Views** and **Data Sets** are off by default, and so is every tool that deletes. **Read-only Mode** in the same
settings hides every writing tool. A skill that needs a group that is off says so when its tool
is missing.

| Group | On by default | Needed by |
|---|---|---|
| Data Discovery | yes | every skill; `analyze_load` and `render_load_report` (scripts and readers) |
| Data Analysis | yes | the skills that read numbers; the data half of `verify-a-tenant-after-a-change` |
| SQL | yes, with the SQL engine configured | the steps that use `run_sql` |
| Dashboards & Insights | yes (deleting off) | `trace-a-dashboard-to-its-data`, `publish-an-answer-to-a-dashboard`, `diagnose-a-number-that-does-not-reconcile` |
| Data Modeling | **no** | `add-a-table-or-a-schema`, `fix-a-join-or-a-column`, `discover-a-model-from-a-source`, `land-a-new-reporting-requirement` |
| Materialized Views | **no** | `build-a-materialized-view`; `incorta-mv-migration` (`translate_mv`, `compare_mv`, `migrate_mv`, `migrate_mvs`) |
| Data Loading | **no** | `run-and-verify-a-load`; `incorta-load-optimizer` (`get_load_timeline`, `get_load_plan`) |
| Data Sets | **no** | `incorta-schema-migration` (`update_data_set`) |

## Check it worked

Start a session. Its first lines say whether the cluster is compatible, for example
*"Incorta v8.3-2026.8-<build> on <host> is compatible with the Incorta plugins."* A cluster on
an older release is named as not compatible; Claude says so again before the first Incorta
task. *"Could not read the Incorta version"* means the cluster did not answer
`https://<host>/incorta/version.html` with its version, for example while it is asleep. Behind
a proxy, a cluster the check cannot reach is not mentioned.

Ask: *"List the schemas in this tenant."* The answer comes from `list_schemas`. For the load
optimizer, ask it to analyse a recent schema load. The first call answers at once with an
Incorta sign-in address (and opens it in a browser where it can): approve there, then ask
again. The sign-in is kept, and refreshed without a browser from then on.

### The load optimizer over SSH

After you approve, the browser returns to `http://127.0.0.1:33418/callback` on the machine
Claude Code runs on, which waits for it for ten minutes. When that machine is remote, forward
the port first (`ssh -L 33418:127.0.0.1:33418 <remote>`), then open the address the tool
answered with in your local browser. Another port: set `INCORTA_PLUGIN_CALLBACK_PORT` in the
environment Claude Code starts from.

## Update

In a session, `/plugin marketplace update incorta-plugins`; or from your shell:

```bash
claude plugin update incorta-data-engineer@incorta-plugins
claude plugin update incorta-load-optimizer@incorta-plugins
claude plugin update incorta-mv-migration@incorta-plugins
claude plugin update incorta-schema-migration@incorta-plugins
```

A plugin updates only when its version changed; the CHANGELOG of each plugin says what each
version brings.

## Another tenant

Replace the core MCP server (`claude mcp remove incorta`, then step 1 with the new address),
and change **Incorta MCP endpoint** of `incorta-load-optimizer` in `/config`. The load
optimizer keeps one sign-in per endpoint.

## Uninstall

```bash
claude plugin uninstall incorta-load-optimizer@incorta-plugins
claude plugin uninstall incorta-mv-migration@incorta-plugins
claude plugin uninstall incorta-schema-migration@incorta-plugins
claude plugin uninstall incorta-data-engineer@incorta-plugins
claude plugin marketplace remove incorta-plugins
claude mcp remove incorta
```

Uninstalling removes each plugin's data directory, which holds the load optimizer's sign-in.
