"""make check: the plugin's manifests are valid, agree on the version, and
name files that exist."""
import json
import os
import re
import sys

FILES = (".claude-plugin/plugin.json", ".claude-plugin/marketplace.json",
         ".codex-plugin/plugin.json", ".cursor-plugin/plugin.json", ".mcp.json",
         "codex.mcp.json", "cursor.mcp.json")

manifests = {}
for f in FILES:
    with open(f) as fh:
        manifests[f] = json.load(fh)

codex = manifests[".codex-plugin/plugin.json"]
cursor = manifests[".cursor-plugin/plugin.json"]
versions = {manifests[".claude-plugin/plugin.json"]["version"], codex["version"], cursor["version"]}
if len(versions) != 1:
    sys.exit(f"check: the plugin manifests have different versions: {sorted(versions)}")

named = [codex["skills"], codex["mcpServers"], codex["interface"]["composerIcon"], codex["interface"]["logo"]]
missing = [p for p in named if not os.path.exists(p)]
if missing:
    sys.exit(f"check: OpenAI's manifest names files that don't exist: {missing}")

named = [cursor["skills"], cursor["mcpServers"], cursor["logo"]]
missing = [p for p in named if not os.path.exists(p)]
if missing:
    sys.exit(f"check: Cursor's manifest names files that don't exist: {missing}")
# Cursor has no sign-in with us: its MCP config sends the API key the user
# gives the plugin, so every ${VAR} it uses must be a declared variable.
used = set(re.findall(r"\$\{(\w+)\}", open(cursor["mcpServers"]).read()))
declared = set(cursor.get("variables", {}).get("properties", {}))
if used - declared:
    sys.exit(f"check: cursor.mcp.json uses undeclared variables: {sorted(used - declared)}")

tests = codex["extensions"]["com.openai"]["review"]["test_cases"]
if len(tests["positive"]) < 5 or len(tests["negative"]) < 3:
    sys.exit("check: OpenAI wants at least 5 positive and 3 negative test cases")

print("check: ok, version", codex["version"])
