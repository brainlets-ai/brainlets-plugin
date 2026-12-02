---
name: build-brainlet
description: This skill should be used when the user wants a new brainlet (a small AI agent at its own URL on brainlets.ai), or asks to "make an agent that...", "turn this prompt into a URL", "create a brainlet", "build an endpoint that uses AI to...", or wants an agent their script, form or webhook can call.
---

# Build a brainlet

A brainlet is a spec (system prompt, model tier, tool grants, host
allowlists) served at its own URL. Build one that works on the first real
call: least privilege, verified with a test run, and honest about failure.

## Workflow

1. **Pin down the job.** Get from the user: what the input is (body text,
   JSON, a URL subpath, or nothing), what the output must be (format,
   length, content type), and which sites or services it must reach.
   Ask only what the request leaves unclear.
2. **Check for a ready-made one.** Call `search_brainlets` with a few words
   from the task. If a published brainlet fits, offer it before building.
   Runs of someone else's brainlet count against the user's quota.
3. **Choose grants.** Call `list_tool_grants` and grant only what the task
   needs (see `references/spec-guide.md`). No grant at all is right for
   pure text tasks.
4. **Write the spec** and call `create_brainlet`. Leave it unpublished
   unless the user asks to publish it.
5. **Test it.** Call `run_brainlet` with realistic input, then `get_run`
   on that run. Judge success from the trace, not from the output text:
   check each tool call's arguments and result.
6. **Iterate** with `update_brainlet` (send the full spec, starting from
   `get_brainlet`) and rerun until the trace shows the job done right.
   Hand off to the debug-brainlet skill for stubborn failures.
7. **Report** the run_url, how to call it (body, subpath, query), what
   it can reach, and anything it can't do.

## Rules that prevent most failures

- **Allow every host it touches.** Add each host to `egress_allowlist`
  and `dns_allowlist`. `search` finds pages, but reading one needs
  `http_fetch` with that page's host allowed.
- **Turn the cache off** (`cache_enabled: false`) for anything
  time-dependent, side-effecting or input-sensitive in ways the cache
  can't see. The cache is on by default for an hour.
- **Set `requires_input: false`** when the brainlet takes no input.
- **Make the prompt verify its own success.** For any action (sending,
  writing, posting), tell it what a successful response looks like and to
  report failure otherwise, e.g. "If the response has an id, answer Sent;
  otherwise answer Not sent: and the error. Never say Sent unless you saw
  the id." Without this, models claim success after a 404.
- **Prefer one-string tool calls for requests with headers or a body.**
  With the `shell` grant, a single `curl` command (body from
  `"$INPUT_FILE"`) is more reliable than a multi-argument `http_fetch`
  call on smaller tiers.
- **Pick the smallest tier that does the job** (`iq-80` for single-step
  text or fetch, `iq-100` for a few tool calls, `iq-200` for multi-step
  work or exact formats). Move up a tier if the trace shows malformed
  tool arguments or ignored instructions.
- **Services:** a linked service's key is added to requests to its hosts,
  but the brainlet still needs a grant that reaches those hosts and the
  hosts in its allowlist. Name the service id in `services`.
- **Keys never go through the chat.** To link or change a service, use
  `link_service_in_browser` or `update_service_in_browser`, and let the
  user type the key in the form.

## Side effects

A brainlet with a messaging service (email, SMS, Slack, push) or write
access sends real messages when run. Before running one, tell the user
what it will send and where. For tests, use a safe target (a test channel,
a private ntfy topic, the user's own address).

## References

- `references/spec-guide.md`: spec fields, tool grants, input handling,
  access modes and publishing rules.
