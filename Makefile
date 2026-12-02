# The plugin for OpenAI's apps directory, which takes an upload. The zip
# has only OpenAI's files (scripts/openai_zip.py): .codex-plugin/, its
# .mcp.json (codex.mcp.json here), assets/ and skills/. Anthropic's
# directory reads this repo's main branch directly, so it needs no zip.

OPENAI_ZIP := dist/brainlets-openai.zip

.PHONY: openai check

# Build the zip to upload to OpenAI, from the last commit (commit first:
# uncommitted changes aren't in it).
openai: check
	@mkdir -p dist
	@git diff --quiet HEAD -- || echo "warning: uncommitted changes aren't in the zip"
	@python3 scripts/openai_zip.py $(OPENAI_ZIP)

# The manifests and MCP configs are valid JSON, both manifests carry the
# same version, and the files OpenAI's manifest names exist.
check:
	@python3 scripts/check.py
