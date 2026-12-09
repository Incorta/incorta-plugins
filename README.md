# Incorta plugins for Claude Code

Claude Code plugins for working on an Incorta tenant: survey and model it, load and verify
data, find why a load takes as long as it does, and move materialized views or data sets. They
call the core MCP server of your tenant (`https://<host>/incorta/mcp/<tenant>`) as you, with
your Incorta permissions.

This repository is a Claude Code marketplace. Each plugin is an npm package, `@incorta/<plugin>`,
which Claude Code fetches with your npm client.

| Plugin | Version | What it does |
|---|---|---|
| `incorta-data-engineer` | 0.13.0 | The data engineering toolkit: survey, model, load, verify and diagnose an Incorta tenant, rank what would shorten a load, move materialized views to Incorta SQL, and bulk update data sets. |

## Install

You need Claude Code, Incorta 8.3 or later, `npm` on your PATH, and [`uv`](https://docs.astral.sh/uv/) on your PATH
(the plugin starts two small local MCP servers with it). Then, in a Claude Code session:

```
/plugin marketplace add Incorta/incorta-plugins
/plugin install incorta-data-engineer@incorta-plugins
```

Claude on the web and Claude Desktop take a plugin as a zip, which
[`plugin-zip.sh`](plugin-zip.sh) builds from its npm package
([INSTALL.md](INSTALL.md#claude-on-the-web-and-claude-desktop)):

```bash
curl -fsSL https://raw.githubusercontent.com/Incorta/incorta-plugins/main/plugin-zip.sh | bash -s -- incorta-data-engineer
```

With `incorta-load-optimizer`, `incorta-mv-migration` or `incorta-schema-migration` installed,
uninstall them first: they are now part of `incorta-data-engineer`
([INSTALL.md](INSTALL.md#from-the-three-earlier-plugins)).

[INSTALL.md](INSTALL.md) has every step: connecting the tenant's core MCP server, the CMC
settings the plugin needs, updating, and uninstalling.

## Releases

Each plugin version is a [release](https://github.com/Incorta/incorta-plugins/releases) of this
repository, `<plugin>-v<version>`, with what it changes.

## License

Proprietary: see [LICENSE](LICENSE).
