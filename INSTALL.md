# Install, update, uninstall

Everything you do from your own machine, in one place, for the data engineering toolkit in the
Incorta marketplace: the plugin `incorta-data-engineer`.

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
  `/incorta/mcp/` endpoint, or lacks the tools the skills name. When a session starts, the
  plugin reads the cluster's version and tells you whether it is compatible.
* **The MCP server switched on for the tenant**, in the CMC: the tenant's **MCP Server**
  settings. Their **Tools** setting turns tool groups on and off; see *CMC groups* below.
* **[`uv`](https://docs.astral.sh/uv/) on your PATH.** The plugin starts two small local MCP
  servers with `uv run`; the first start downloads their pinned Python dependencies.
* **`npm` on your PATH** (it comes with [Node.js](https://nodejs.org/)). The plugin is the npm
  package `@incorta/incorta-data-engineer`, and Claude Code fetches it with your npm client; no package script
  runs and nothing is installed globally. The version check runs on the `node` that comes with it.
  Claude on the web and Claude Desktop take the plugin as a zip instead
  ([Claude on the web and Claude Desktop](#claude-on-the-web-and-claude-desktop)).

## Install

With `incorta-load-optimizer`, `incorta-mv-migration` or `incorta-schema-migration` installed,
follow [From the three earlier plugins](#from-the-three-earlier-plugins) instead.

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

### 3. Install the plugin

```
/plugin install incorta-data-engineer@incorta-plugins
```

It may ask for **Incorta MCP endpoint**, which the load analysis signs in to. Leave it empty:
the load analysis then uses the address of the core MCP server you added in step 1, the one
named `incorta`. Give `https://<host>/incorta/mcp/<tenant>` only for a server with another name
or another tenant; change it later in `/config`.

Run `/reload-plugins`, or start a new session.

## Claude on the web and Claude Desktop

The marketplace installs in Claude Code. Claude on the web and Claude Desktop install no plugin
from npm, so their **Add marketplace** refuses `Incorta/incorta-plugins` with *"1 plugin failed
validation"*: upload the plugin as a zip instead. Build it in `bash` with `curl`, `tar`, and
`zip` or `python3`; on Windows, in WSL or Git Bash:

```bash
curl -fsSL https://raw.githubusercontent.com/Incorta/incorta-plugins/main/plugin-zip.sh | bash -s -- incorta-data-engineer
```

It writes `incorta-data-engineer-<version>.zip` in the current directory, from the npm package
of the latest version; another version goes after the plugin name. Then:

1. **Connect the tenant's core MCP server** as a custom connector, `https://<host>/incorta/mcp/<tenant>`,
   and sign in to Incorta when asked. On Pro and Max: **Customize > Connectors**, **+ Add**, **Add
   custom connector**. On Team and Enterprise an owner adds it in **Organization settings >
   Connectors**, and each member connects it in **Customize > Connectors**. Claude reaches it
   from Anthropic's cloud, not from your machine, so the endpoint must answer from the internet
   on port 443; behind a VPN or a firewall, Anthropic's IP addresses must be let through.
2. **Upload the plugin**: in **Customize**, **Plugins**, **Add > Upload plugin**, and pick the zip.

To update, build the zip of the new version and upload it again; the CHANGELOG says what each
version brings.

What loads there:

| Part of the plugin | Chat | Cowork |
|---|---|---|
| The skills | yes | yes |
| The agents `schema-auditor` and `mv-reviewer`, and the version check when a session starts | no | yes |
| The local server `incorta-data-engineer` (`compare_snapshots`, for `verify-a-tenant-after-a-change`) | no | only when Cowork runs on your computer, with `uv` on its PATH |
| The local server `incorta-load-optimizer` (`analyze_load` and `render_load_report`, for `optimize-a-tenant-load`) | no | not tested: it needs **Incorta MCP endpoint**, which Cowork does not ask for, or a Claude Code MCP server named `incorta` on the same computer |

The load analysis runs in Claude Code only.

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
| Dashboards & Insights | yes (deleting off) | `diagnose-a-number-that-does-not-reconcile`, `land-a-new-reporting-requirement` |
| Data Modeling | **no** | `fix-a-join-or-a-column`, `discover-a-model-from-a-source`, `land-a-new-reporting-requirement` |
| Materialized Views | **no** | `move-materialized-views-to-incorta-sql` (`translate_mv`, `compare_mv`, `migrate_mv`, `migrate_mvs`) |
| Data Loading | **no** | `optimize-a-tenant-load` (`get_load_timeline`, `get_load_plan`) |
| Data Sets | **no** | `bulk-update-data-sets` (`update_data_set`) |

## Check it worked

Start a session. Its first lines say whether the cluster is compatible, for example
*"Incorta v8.3-2026.8-<build> on <host> is compatible with the Incorta plugins."* A cluster on
an older release is named as not compatible; Claude says so again before the first Incorta
task. *"Could not read the Incorta version"* means the cluster did not answer
`https://<host>/incorta/version.html` with its version, for example while it is asleep. Behind
a proxy, a cluster the check cannot reach is not mentioned.

Ask: *"List the schemas in this tenant."* The answer comes from `list_schemas`. For the load
analysis, ask it to analyse a recent schema load. The first call answers at once with an
Incorta sign-in address (and opens it in a browser where it can): approve there, then ask
again. The sign-in is kept, and refreshed without a browser from then on.

### The load analysis over SSH

After you approve, the browser returns to `http://127.0.0.1:33418/callback` on the machine
Claude Code runs on, which waits for it for ten minutes. When that machine is remote, forward
the port first (`ssh -L 33418:127.0.0.1:33418 <remote>`), then open the address the tool
answered with in your local browser. Another port: set `INCORTA_PLUGIN_CALLBACK_PORT` in the
environment Claude Code starts from.

## Update

In a session, `/plugin marketplace update incorta-plugins`; or from your shell:

```bash
claude plugin update incorta-data-engineer@incorta-plugins
```

The plugin updates only when its version changed; its CHANGELOG says what each version brings.

### From the three earlier plugins

Until its 0.13.0, `incorta-data-engineer` was one of four plugins, with `incorta-load-optimizer`,
`incorta-mv-migration` and `incorta-schema-migration`; it now holds all four. The other three
are no longer released, and the marketplace no longer lists them. With any of them installed,
uninstall them first, before updating, or their skills and local servers load twice:

```bash
claude plugin uninstall incorta-load-optimizer@incorta-plugins
claude plugin uninstall incorta-mv-migration@incorta-plugins
claude plugin uninstall incorta-schema-migration@incorta-plugins
claude plugin marketplace update incorta-plugins
claude plugin install incorta-data-engineer@incorta-plugins
```

With `incorta-data-engineer` already installed, run
`claude plugin update incorta-data-engineer@incorta-plugins` in place of the last command.

The load analysis asks you to sign in to Incorta again the first time you use it.

## Another tenant

Replace the core MCP server (`claude mcp remove incorta`, then step 1 with the new address),
and, if you set **Incorta MCP endpoint** of `incorta-data-engineer`, change it in `/config`
too. The load analysis keeps one sign-in per endpoint.

## Uninstall

```bash
claude plugin uninstall incorta-data-engineer@incorta-plugins
claude plugin marketplace remove incorta-plugins
claude mcp remove incorta
```

Uninstalling removes the plugin's data directory, which holds the load analysis's sign-in.
