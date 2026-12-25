FROM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app
COPY pubspec.yaml ./
RUN flutter pub get
COPY . .
RUN flutter create --platforms=android --org com.mjkai --project-name app .
RUN python3 tool/extract_logo.py
RUN dart run flutter_launcher_icons
RUN flutter build web --release --pwa-strategy=none

FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
