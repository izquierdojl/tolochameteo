# syntax=docker/dockerfile:1

# La versión de Flutter sale de .fvmrc, igual que en el CI.
FROM --platform=linux/amd64 debian:bookworm-slim AS build

ENV FLUTTER_HOME=/opt/flutter
ENV PATH="${FLUTTER_HOME}/bin:${PATH}"
ENV PUB_CACHE=/root/.pub-cache

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      git \
      unzip \
      xz-utils \
      zip \
    && rm -rf /var/lib/apt/lists/*

COPY .fvmrc /tmp/.fvmrc
RUN FLUTTER_VERSION="$(sed -n 's/.*"flutter": *"\([0-9.]*\)".*/\1/p' /tmp/.fvmrc)" \
    && curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
      -o /tmp/flutter.tar.xz \
    && tar -xJf /tmp/flutter.tar.xz -C /opt \
    && rm /tmp/flutter.tar.xz \
    && git config --global --add safe.directory "${FLUTTER_HOME}" \
    && flutter config --no-analytics \
    && flutter --version

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

# La imagen web usa el proxy de solo lectura de nginx para AEMET porque el
# navegador no puede llamar a AEMET directamente (no envía cabeceras CORS).
ARG AEMET_API_BASE=/aemet-api
ARG AEMET_XML_BASE=/aemet-xml
ARG AEMET_ELTIEMPO_BASE=/aemet-eltiempo
ARG AEMET_AVISOS_BASE=/aemet-avisos
RUN flutter build web --release --base-href / \
    --dart-define=AEMET_API_BASE=${AEMET_API_BASE} \
    --dart-define=AEMET_XML_BASE=${AEMET_XML_BASE} \
    --dart-define=AEMET_ELTIEMPO_BASE=${AEMET_ELTIEMPO_BASE} \
    --dart-define=AEMET_AVISOS_BASE=${AEMET_AVISOS_BASE}

FROM nginx:1.29-alpine

COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/healthz || exit 1

LABEL org.opencontainers.image.title="TolochaMeteo" \
      org.opencontainers.image.description="Previsión y datos meteorológicos de AEMET" \
      org.opencontainers.image.source="https://github.com/izquierdojl/tolochameteo"
