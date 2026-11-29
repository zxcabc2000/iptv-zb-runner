import os
import platform
import sys
from datetime import datetime, timezone

print("PUBLIC RUNNER TEST: START")
print("UTC time:", datetime.now(timezone.utc).isoformat())
print("Python:", sys.version.replace("\n", " "))
print("Platform:", platform.platform())
print("Architecture:", platform.machine())
print("Working directory:", os.getcwd())

output = "public runner Python test passed\n"
with open("runner-test-result.txt", "w", encoding="utf-8") as f:
    f.write(output)

print("RESULT:", output.strip())
print("PUBLIC RUNNER TEST: PASS")
