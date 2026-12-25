FROM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app
COPY pubspec.yaml ./
RUN flutter pub get
COPY . .
RUN flutter create --platforms=android --org com.mjkai --project-name app .
RUN mkdir -p assets && python3 - <<'PY'
from pathlib import Path
import re, base64
source = Path('lib/mjkai_logo.dart').read_text()
match = re.search(r"_mjkAiLogoBase64\\s*=\\s*'([^']+)'", source)
if not match:
    raise SystemExit('Original MjkAI logo was not found')
Path('assets/mjkai_logo.jpg').write_bytes(base64.b64decode(match.group(1)))
PY
RUN dart run flutter_launcher_icons
RUN flutter build web --release --pwa-strategy=none

FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
