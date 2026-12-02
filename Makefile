# The plugin for OpenAI's apps directory, which takes an upload: a zip of
# the committed plugin (everything git tracks, at the zip's root). OpenAI
# reads .codex-plugin/ and what it points at; Anthropic's directory reads
# this repo's main branch directly, so it needs no zip.

ZIP := dist/brainlets-plugin.zip

.PHONY: zip check

# Build the zip to upload to OpenAI, from the last commit (commit first:
# uncommitted changes aren't in it).
zip: check
	@mkdir -p dist
	@git diff --quiet HEAD -- || echo "warning: uncommitted changes aren't in the zip"
	git archive --format=zip -o $(ZIP) HEAD
	@echo "$(ZIP): version $$(python3 -c "import json; print(json.load(open('.codex-plugin/plugin.json'))['version'])")"

# The manifests and MCP configs are valid JSON, both manifests carry the
# same version, and the files OpenAI's manifest names exist.
check:
	@python3 scripts/check.py
