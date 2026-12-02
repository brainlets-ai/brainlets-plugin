"""make check: the plugin's manifests are valid, agree on the version, and
name files that exist."""
import json
import os
import sys

FILES = (".claude-plugin/plugin.json", ".claude-plugin/marketplace.json",
         ".codex-plugin/plugin.json", ".mcp.json", "codex.mcp.json")

manifests = {}
for f in FILES:
    with open(f) as fh:
        manifests[f] = json.load(fh)

codex = manifests[".codex-plugin/plugin.json"]
versions = {manifests[".claude-plugin/plugin.json"]["version"], codex["version"]}
if len(versions) != 1:
    sys.exit(f"check: the two manifests have different versions: {sorted(versions)}")

named = [codex["skills"], codex["mcpServers"], codex["interface"]["composerIcon"], codex["interface"]["logo"]]
missing = [p for p in named if not os.path.exists(p)]
if missing:
    sys.exit(f"check: OpenAI's manifest names files that don't exist: {missing}")

tests = codex["extensions"]["com.openai"]["review"]["test_cases"]
if len(tests["positive"]) < 5 or len(tests["negative"]) < 3:
    sys.exit("check: OpenAI wants at least 5 positive and 3 negative test cases")

print("check: ok, version", codex["version"])
