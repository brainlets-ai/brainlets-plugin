# Brainlet spec guide

## Spec fields

| Field | Default | Notes |
|---|---|---|
| `system_prompt` | required | What the brainlet does, its output format, and how to handle failure |
| `model.tier` | | `iq-80`, `iq-100` or `iq-200` |
| `model.max_tokens` | 4096 | Lower it for short answers |
| `model.temperature` | 0.7 | 0.1 to 0.3 for exact or factual output |
| `model.max_iterations` | 10 | Tool-call rounds before the run stops |
| `tool_grants` | `[]` | See below; grant the minimum |
| `egress_allowlist` | `[]` | Hosts it may connect to |
| `dns_allowlist` | `[]` | Hosts it may resolve; usually the same list |
| `services` | `[]` | Linked service ids (from `list_services`) |
| `requires_input` | true | false for brainlets called with no body |
| `output_content_type` | null | e.g. `application/json`, `text/csv` |
| `cache_enabled` | true | false for anything time- or state-dependent |
| `cache_ttl_seconds` | 3600 | |
| `access` | owner | See access modes |
| `webhook.async` | false | true answers at once with a run id |

## Tool grants

Call `list_tool_grants` for the current list. Typical choices:

| Grant | Use for | Needs hosts allowed |
|---|---|---|
| `http_fetch` | Calling an API or reading a page | yes |
| `search` | Finding pages (Brave); reading results needs `http_fetch` | for reading |
| `browser` | JavaScript-heavy pages, screenshots (20 pages a run) | yes |
| `shell` | curl, jq, python3, ffmpeg, pdftotext, tesseract and more | for network |
| `file` | Scratch files during the run | no |
| `image` | Resize, crop, convert, EXIF | no |
| `data` | base64 and URL encoding | no |

## Input

- The request body arrives as the brainlet's input. In the shell it is
  also a file whose path is in `INPUT_FILE`.
- A URL subpath (what follows `/<slug>/`) arrives as JSON such as
  `{"path": "America/Indianapolis"}`. Tell the prompt to read it from
  there.
- Test both with `run_brainlet` (`input`, `subpath`, `query`).

## Access modes

- `owner` (default): the owner's session or API key.
- `secret`: also anyone presenting the access secret where `secret_from`
  says (query `key`, header `X-Webhook-Token`, basic or bearer). Create it
  with `rotate_access_secret` and give it to the user once; replacing it
  breaks anything using the old one.
- `signature`: also deliveries signed by the sender, with presets
  `stripe`, `twilio`, `github`, or `generic` HMAC.

## Publishing

`published: true` lists it in search and lets anyone signed in run it on
their own quota (and, where the site allows, anyone at all). A brainlet
on a linked model provider, or with secret or signature access, can't be
published. The system prompt is never shown to others; write the
`description` for people searching.
