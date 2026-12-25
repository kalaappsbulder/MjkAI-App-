from pathlib import Path
import base64
import re

source = Path("lib/mjkai_logo.dart").read_text(encoding="utf-8")
match = re.search(r"_mjkAiLogoBase64\s*=\s*'([^']+)'", source)
if not match:
    raise SystemExit("Original MjkAI logo was not found")
output = Path("assets/mjkai_logo.jpg")
output.parent.mkdir(parents=True, exist_ok=True)
output.write_bytes(base64.b64decode(match.group(1)))
print(f"Extracted original MjkAI logo to {output}")
