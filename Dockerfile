# syntax=docker/dockerfile:1

FROM ghcr.io/cirruslabs/flutter:3.50.1 AS build

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
RUN flutter build web --release --base-href /

FROM nginx:1.29-alpine

COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1

LABEL org.opencontainers.image.title="TolochaMeteo" \
      org.opencontainers.image.description="Previsión y datos meteorológicos de AEMET" \
      org.opencontainers.image.source="https://github.com/izquierdojl/tolochameteo"
