---
name: debug-brainlet
description: This skill should be used when a brainlet failed, gave a wrong or empty answer, claimed to do something it didn't, ran out of quota, or the user asks "why did my brainlet fail", "my agent isn't working", "fix my brainlet", "what went wrong with that run", or wants to make a brainlet more reliable.
---

# Debug a brainlet

Find the cause in the run trace, fix the spec, and prove the fix with a
new run. Never trust a brainlet's output text alone: the trace shows what
actually happened.

## Workflow

1. **Find the run.** If the user didn't give a run id, call `list_runs`
   for the brainlet, filtered by outcome when that helps
   (`model_error`, `upstream_error`, `internal_error`, `quota_exceeded`).
   A run marked `success` can still be wrong; check the newest ones.
2. **Read the trace.** Call `get_run`. For each step, compare the tool
   call's arguments with what the prompt asked for, and read the result.
   Note `blocked_hosts`, `error_message`, the tier and the version run.
3. **See the spec that ran.** Call `get_brainlet_version` with the run's
   version, and `get_brainlet` for the current spec.
4. **Diagnose** with the table below. Tell the user the cause in one or
   two sentences, quoting the decisive line of the trace.
5. **Fix** with `update_brainlet` (full spec, starting from
   `get_brainlet`), unless the user asked only for a diagnosis.
6. **Prove it.** Rerun with the same input, then `get_run` the new run
   and confirm from the trace, not the output, that the cause is gone.
   If it isn't, return to step 2. After two failed fixes, report what
   was tried and what remains.

## Common causes

| Symptom in the trace | Cause | Fix |
|---|---|---|
| `blocked_hosts` lists a host, `via: egress` or `dns` | Host not allowed | Add it to `egress_allowlist` and `dns_allowlist`, if the user wants it reachable |
| Tool result is a 4xx, but output says it worked | Prompt doesn't make it check success | Add an explicit success check and a failure answer to the prompt |
| Only `respond_text` was called; nothing was done | No grant reaches the target | Grant `http_fetch` or `shell` and allow the host |
| Arguments malformed: text stuck in a URL, missing body or headers | Multi-argument call garbled, often on small tiers | Move up a tier, or use `shell` with one `curl` command |
| Same tool call repeated, run ends "repeated tool calls" | Model can't recover from an error | Read the first call's error; fix the prompt or tier |
| Output stale or identical across inputs | Cache returned an earlier answer | `cache_enabled: false` |
| Ignores subpath or input | Prompt doesn't say where input arrives | Tell the prompt the subpath comes as `{"path": ...}` |
| `quota_exceeded` | Period quota used up | `get_usage`; wait for the reset or use a linked model provider |
| Wrong format or extra text | Prompt too loose, temperature high | State the exact format; temperature 0.1 to 0.3; move up a tier |
| `max_iterations` reached | Task needs more rounds | Raise `model.max_iterations`, or simplify the steps |
| Webhook rejected before running | Access mode or signature mismatch | Check `access.mode`, preset and secret; `get_access_secret_status` |

## Care

- A rerun of a brainlet with a messaging or write service repeats its side
  effect. Say so before rerunning, and use safe test input.
- To roll back, `list_brainlet_versions`, then `update_brainlet` with the
  old version's spec. This creates a new version; history is kept.
- Only change what the diagnosis supports. Don't widen allowlists or
  grants beyond what the task needs.
