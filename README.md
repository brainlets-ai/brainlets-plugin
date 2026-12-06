# Brainlets

[![mcptry](https://mcptry.com/badge/ai.brainlets/brainlets)](https://mcptry.com/servers/ai.brainlets/brainlets)

Build, run and debug brainlets: small AI agents that each live at their
own URL on [brainlets.ai](https://brainlets.ai). Write a prompt, grant
tools, pick a model tier, and call it from a script, a form or a webhook.

## What's included

- **Brainlets MCP server** (`https://brainlets.ai/mcp`): create, run,
  inspect and manage brainlets, versions, runs and linked services.
- **build-brainlet** skill: turns a plain-language request into a
  working brainlet, with least-privilege grants, a test run and
  iteration until the trace shows it works.
- **debug-brainlet** skill: finds the cause of a failed or wrong run in
  its trace, fixes the spec and proves the fix with a new run.

## Add the MCP server

The server is `https://brainlets.ai/mcp` (streamable HTTP). Claude,
ChatGPT and VS Code sign in with your brainlets.ai account on first use;
other clients send an API key, which you create under
[API keys](https://brainlets.ai/dashboard/api-keys). Step-by-step guides
for each client, with troubleshooting, are at
[brainlets.ai/docs/mcp](https://brainlets.ai/docs/mcp).

### Claude Code: the plugin (server and skills)

```
/plugin marketplace add brainlets-ai/brainlets-plugin
/plugin install brainlets@brainlets
```

This repo is the marketplace (`.claude-plugin/marketplace.json`) and the
plugin (`.claude-plugin/plugin.json`). Installing it adds the MCP server
from `.mcp.json` and the two skills in `skills/`.

### Claude Code: the server alone

```
claude mcp add --transport http brainlets https://brainlets.ai/mcp
```

Or copy `.mcp.json` into a project's root to share the server with
everyone who works on it.

### Claude (web, desktop, mobile)

Settings → Connectors → Add custom connector, named `brainlets`, with the
URL `https://brainlets.ai/mcp`. Then Connect, and sign in.

### ChatGPT

Settings → Apps & Connectors → Advanced settings → Developer mode on;
then Create, with the URL `https://brainlets.ai/mcp` and OAuth.

### VS Code (Copilot agent mode)

Run **MCP: Add Server...**, choose HTTP and paste the URL, or add this to
`mcp.json`:

```json
{ "servers": { "brainlets": { "type": "http", "url": "https://brainlets.ai/mcp" } } }
```

### Cursor: the plugin (server and skills)

Install **Brainlets** from the Cursor Marketplace, and give it an API
key, created under [API keys](https://brainlets.ai/dashboard/api-keys),
as its `BRAINLETS_API_KEY` (Cursor's dashboard, Plugins → Configure).
The plugin's manifest is `.cursor-plugin/plugin.json`: it adds the MCP
server from `cursor.mcp.json`, which sends that key, and the two skills
in `skills/`. Cursor can't sign in with a brainlets.ai account, so it
always uses a key.

### Cursor and other clients (API key)

```json
{
  "mcpServers": {
    "brainlets": {
      "url": "https://brainlets.ai/mcp",
      "headers": { "Authorization": "Bearer <api-key>" }
    }
  }
}
```

Keep the key in your own config (`~/.cursor/mcp.json`), never in a file
you commit.

## The files

| File | What it is | Used by |
|---|---|---|
| `.claude-plugin/plugin.json` | The Claude Code plugin's manifest | Claude Code, Anthropic's directory |
| `.claude-plugin/marketplace.json` | Makes this repo a plugin marketplace | `/plugin marketplace add` |
| `.mcp.json` | The plugin's MCP server | Claude Code |
| `skills/` | The build-brainlet and debug-brainlet skills | All three plugins |
| `.codex-plugin/plugin.json` | The OpenAI plugin's manifest: listing, review test cases, demo video | OpenAI's apps directory |
| `codex.mcp.json` | The OpenAI plugin's MCP server (`.mcp.json` in its zip) | OpenAI's apps directory |
| `cursor.mcp.json` | The Cursor plugin's MCP server, with the user's API key (`${BRAINLETS_API_KEY}`) | The Cursor Marketplace |
| `.cursor-plugin/plugin.json` | The Cursor plugin's manifest | The Cursor Marketplace |
| `assets/` | The icon | OpenAI's apps directory, the Cursor Marketplace |
| `server.json` | The server's entry in the official MCP Registry | `mcp-publisher` |
| `mcp-registry-auth` | Proof that brainlets.ai publishes `ai.brainlets/*`: the public key, served at `https://brainlets.ai/.well-known/mcp-registry-auth` | The MCP Registry |

## Publishing (maintainers)

- **Anthropic's directory** reads this repo's `main` branch: push.
- **The Cursor Marketplace** reads this repo (`.cursor-plugin/`): submit
  it once at cursor.com/marketplace/publish; after that, push.
- **OpenAI's apps directory** takes an upload. Commit, then `make openai`
  builds `dist/brainlets-openai.zip` (`make check` runs first: valid JSON,
  the plugin manifests on one version, the files they name).
  `make bump VERSION=x.y.z` sets the version everywhere; bump for each
  new upload.
- **The official MCP Registry** (`server.json`, name `ai.brainlets/brainlets`):
  the registry checks that brainlets.ai serves `mcp-registry-auth`, then
  takes entries signed with the matching private key, `key.pem`. That key
  stays with the maintainer and is never committed (`.gitignore`).
  Bump `version` in `server.json` for each publish; the registry refuses
  one it already has.

  ```
  MCP_PRIVATE_KEY="$(openssl pkey -in key.pem -noout -text | sed -n '/priv:/,/pub:/p' | sed '1d;$d' | tr -d ' :\n')" \
    mcp-publisher login http --domain brainlets.ai
  mcp-publisher publish
  ```

  The registry fetches `https://brainlets.ai/.well-known/mcp-registry-auth`
  itself and needs a `200` with no redirect; check it with `curl` first.

## Requirements

A brainlets.ai account. Linking third-party services is optional;
keys are entered in a form and never pass through the chat.

## Support

support@brainlets.ai · [Docs](https://brainlets.ai/docs) ·
[Privacy](https://brainlets.ai/privacy) · [Terms](https://brainlets.ai/terms)
