#!/usr/bin/env python3
import json
import os
import re
import subprocess
import sys
import urllib.request
from pathlib import Path

LOG = Path("Artifacts/error-report.txt")
PATCH = Path("Artifacts/ai-patch.diff")

def run(command):
    return subprocess.run(command, shell=True, text=True, capture_output=True)

report = LOG.read_text(errors="replace") if LOG.exists() else "No diagnostic report was generated."
report = report[-40000:]
api_key = os.environ.get("OPENAI_API_KEY")
if not api_key:
    print("OPENAI_API_KEY is missing; preserving the diagnostic report.")
    sys.exit(2)

prompt = f'''You are a careful Godot 4 GDScript maintainer. Fix only the first real compile or test error.
Return ONLY a unified diff suitable for `git apply`, or NO_SAFE_PATCH.
Do not modify .github/workflows, secrets, project settings, or delete tests.
Do not rewrite the whole game. Keep the procedural 3D village and army battle.
Every claimed fix must reference the exact file and line from the report.

DIAGNOSTIC REPORT:
{report}
'''

payload = json.dumps({"model": "gpt-4.1-mini", "input": prompt, "temperature": 0.0}).encode()
request = urllib.request.Request(
    "https://api.openai.com/v1/responses",
    data=payload,
    headers={"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"},
    method="POST",
)
with urllib.request.urlopen(request, timeout=120) as response:
    data = json.load(response)
patch = data.get("output_text", "")
PATCH.parent.mkdir(parents=True, exist_ok=True)
PATCH.write_text(patch)
if "NO_SAFE_PATCH" in patch:
    print("AI returned NO_SAFE_PATCH")
    sys.exit(3)

check = run(f"git apply --check {PATCH}")
if check.returncode != 0:
    print(check.stderr)
    sys.exit(4)
apply = run(f"git apply {PATCH}")
if apply.returncode != 0:
    print(apply.stderr)
    sys.exit(5)
changed = run("git diff --name-only")
for path in changed.stdout.splitlines():
    if path.startswith(".github/workflows/") or path == "project.godot":
        print(f"Protected file changed: {path}")
        sys.exit(6)
print("Applied one guarded AI repair:")
print(changed.stdout)
