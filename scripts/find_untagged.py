import json
import subprocess
import sys

TAG = "owner"

result = subprocess.run(
    ["az", "resource", "list", "--output", "json"],
    capture_output=True, text=True, check=True,
    shell=(sys.platform == "win32"),
)
resources = json.loads(result.stdout)

missing = [r for r in resources if TAG not in (r.get("tags") or {})]

for r in missing:
    print(f"{r['resourceGroup']:32} {r['name']}")

print(f"\n{len(missing)} of {len(resources)} resources have no '{TAG}' tag")