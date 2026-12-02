# Brainlets

Build, run and debug brainlets: small AI agents that each live at their
own URL on [brainlets.ai](https://brainlets.ai). Write a prompt, grant
tools, pick a model tier, and call it from a script, a form or a webhook.

## What's included

- **Brainlets MCP server** (`https://brainlets.ai/mcp`): create, run,
  inspect and manage brainlets, versions, runs and linked services.
  Signs in with OAuth on first use.
- **build-brainlet** skill: turns a plain-language request into a
  working brainlet, with least-privilege grants, a test run and
  iteration until the trace shows it works.
- **debug-brainlet** skill: finds the cause of a failed or wrong run in
  its trace, fixes the spec and proves the fix with a new run.

## Install in Claude Code

```
/plugin marketplace add brainlets-ai/brainlets-plugin
/plugin install brainlets@brainlets
```

## Requirements

A free brainlets.ai account. Linking third-party services is optional;
keys are entered in a form and never pass through the chat.

## Support

support@brainlets.ai · [Docs](https://brainlets.ai/docs) ·
[Privacy](https://brainlets.ai/privacy) · [Terms](https://brainlets.ai/terms)
