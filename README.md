# Incorta plugins for Claude Code

Claude Code plugins for working on an Incorta tenant: survey and model it, load and verify
data, find why a load takes as long as it does, and move materialized views or data sets. They
call the core MCP server of your tenant (`https://<host>/incorta/mcp/<tenant>`) as you, with
your Incorta permissions.

This repository is a Claude Code marketplace. Each plugin is an npm package, `@incorta/<plugin>`,
which Claude Code fetches with your npm client.

| Plugin | Version | What it does |
|---|---|---|
| `incorta-data-engineer` | 0.12.0 | Data and BI engineering workflows on Incorta: survey, model, load, verify, diagnose. The base of the data engineering toolkit. |
| `incorta-load-optimizer` | 0.6.0 | Why a load or load plan takes as long as it does, and the changes that would shorten it, ranked. |
| `incorta-mv-migration` | 0.2.0 | Move Spark materialized views to Incorta SQL in place, each one only after its output is proven identical. |
| `incorta-schema-migration` | 0.2.0 | Bulk update the data sets of physical tables: validate them, move Fusion or CData tables, or a change you describe, with a dry run and an undo journal. |

## Install

You need Claude Code, Incorta 8.3 or later, `npm` on your PATH, and [`uv`](https://docs.astral.sh/uv/) on your PATH
(two plugins start a small local MCP server with it). Then, in a Claude Code session:

```
/plugin marketplace add Incorta/incorta-plugins
/plugin install incorta-data-engineer@incorta-plugins
```

[INSTALL.md](INSTALL.md) has every step: connecting the tenant's core MCP server, the CMC
settings each plugin needs, updating, and uninstalling.

## Releases

Each plugin version is a [release](https://github.com/Incorta/incorta-plugins/releases) of this
repository, `<plugin>-v<version>`, with what it changes.

## License

Proprietary: see [LICENSE](LICENSE).
