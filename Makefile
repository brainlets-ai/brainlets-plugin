# Release tasks for the Brainlets plugin and its directory listings.
#
#   make check                 manifests are valid and agree
#   make openai                build the zip to upload to OpenAI
#   make bump VERSION=x.y.z    set one version everywhere
#   make publish               publish server.json to the MCP Registry
#   make keygen                one time: registry key and auth file
#
# Anthropic's directory reads this repo's main branch directly, so it
# needs no build step.

VERSION_FILES := .claude-plugin/plugin.json .codex-plugin/plugin.json \
	.cursor-plugin/plugin.json server.json

.PHONY: check openai bump keygen auth-file check-auth login validate \
	publish

# The manifests and MCP configs are valid JSON, the plugin manifests carry the
# same version, and the files they name exist.
check:
	@python3 scripts/check.py

# Set the version in the plugin manifests and server.json, so the
# plugin and its registry entry are released together. The registry
# won't accept a version twice: bump before each publish.
bump:
	@test -n "$(VERSION)" \
		|| { echo "usage: make bump VERSION=x.y.z"; exit 1; }
	@for f in $(VERSION_FILES); do \
		tmp="$$(mktemp)"; \
		jq --indent 2 --arg v '$(VERSION)' '.version = $$v' "$$f" \
			> "$$tmp" && mv "$$tmp" "$$f" || exit 1; \
		echo "$$f: $(VERSION)"; \
	done

# --- OpenAI -----------------------------------------------------------
#
# The plugin for OpenAI's apps directory, which takes an upload. The zip
# has only OpenAI's files (scripts/openai_zip.py): .codex-plugin/, its
# .mcp.json (codex.mcp.json here), assets/ and skills/.

OPENAI_ZIP := dist/brainlets-openai.zip

# Build the zip to upload to OpenAI, from the last commit (commit first:
# uncommitted changes aren't in it).
openai: check
	@mkdir -p dist
	@git diff --quiet HEAD -- \
		|| echo "warning: uncommitted changes aren't in the zip"
	@python3 scripts/openai_zip.py $(OPENAI_ZIP)

# --- MCP Registry -----------------------------------------------------
#
# server.json is published to the official MCP Registry, which other
# directories copy from. We prove we own $(DOMAIN) with a key pair:
# key.pem is the private key (never commit it); mcp-registry-auth holds
# the public key, served as plain text at
# https://$(DOMAIN)/.well-known/mcp-registry-auth.

DOMAIN ?= brainlets.ai
KEY ?= key.pem
AUTH ?= mcp-registry-auth

keygen:
	@test ! -e $(KEY) \
		|| { echo "$(KEY) exists; not overwriting"; exit 1; }
	@grep -qx '$(KEY)' .gitignore 2>/dev/null \
		|| { echo '$(KEY)' >> .gitignore; \
			echo "added $(KEY) to .gitignore"; }
	openssl genpkey -algorithm Ed25519 -out $(KEY)
	@chmod 600 $(KEY)
	@$(MAKE) --no-print-directory auth-file

auth-file:
	@test -e $(KEY) || { echo "no $(KEY): run make keygen"; exit 1; }
	@pub="$$(openssl pkey -in $(KEY) -pubout -outform DER \
		| tail -c 32 | base64)"; \
	echo "v=MCPv1; k=ed25519; p=$$pub" > $(AUTH)
	@echo "wrote $(AUTH): serve it at" \
		"https://$(DOMAIN)/.well-known/mcp-registry-auth"

# The live auth file matches our key (run it if a login fails).
check-auth: auth-file
	@live="$$(curl -fsS https://$(DOMAIN)/.well-known/mcp-registry-auth)" \
		|| { echo "can't fetch the live auth file"; exit 1; }; \
	test "$$live" = "$$(cat $(AUTH))" \
		|| { echo "live auth file doesn't match $(KEY)"; exit 1; }; \
	echo "live auth file matches $(KEY)"

# The private key is read inside the recipe, so it's never echoed.
login:
	@test -e $(KEY) || { echo "no $(KEY): run make keygen"; exit 1; }
	@priv="$$(openssl pkey -in $(KEY) -noout -text | grep -A3 'priv:' \
		| tail -n +2 | tr -d ' :\n')"; \
	mcp-publisher login http --domain $(DOMAIN) --private-key "$$priv"

validate:
	mcp-publisher validate

publish: check validate login
	mcp-publisher publish
