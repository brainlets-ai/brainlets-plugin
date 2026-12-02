"""make openai: the plugin as OpenAI's apps directory takes it, from the last
commit.

The repo holds both directories' plugins side by side: Anthropic's reads
.claude-plugin/ and .mcp.json (with "type": "http") straight from this
repo, while OpenAI takes an upload with only its own files. The zip has:

    .codex-plugin/plugin.json   OpenAI's manifest, its mcpServers -> ./.mcp.json
    .mcp.json                   this repo's codex.mcp.json (the URL alone)
    assets/, skills/            as committed

and nothing of Anthropic's.
"""
import io
import json
import subprocess
import sys
import zipfile

OUT = sys.argv[1] if len(sys.argv) > 1 else "dist/brainlets-openai.zip"


def committed(path: str) -> bytes:
    return subprocess.run(["git", "show", f"HEAD:{path}"], check=True, capture_output=True).stdout


def tracked(prefix: str) -> list[str]:
    out = subprocess.run(["git", "ls-tree", "-r", "--name-only", "HEAD", prefix],
                         check=True, capture_output=True, text=True).stdout
    return [p for p in out.splitlines() if p]


manifest = json.loads(committed(".codex-plugin/plugin.json"))
manifest["mcpServers"] = "./.mcp.json"

buf = io.BytesIO()
with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr(".codex-plugin/plugin.json", json.dumps(manifest, indent=2, ensure_ascii=False) + "\n")
    z.writestr(".mcp.json", committed("codex.mcp.json"))
    for path in tracked("assets") + tracked("skills"):
        z.writestr(path, committed(path))

with open(OUT, "wb") as f:
    f.write(buf.getvalue())
print(f"{OUT}: version {manifest['version']}")
