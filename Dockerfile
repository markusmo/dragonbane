# syntax=docker/dockerfile:1

FROM node:24-alpine AS builder

WORKDIR /app

ARG PUBLIC_PATH=/
ARG QUASAR_MODE=spa
ENV PUBLIC_PATH=${PUBLIC_PATH}

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN if [ "$QUASAR_MODE" = "pwa" ]; then \
      npm --prefix src-pwa install --no-audit --no-fund; \
    fi && \
    npx quasar build -m "${QUASAR_MODE}" && \
    mv "/app/dist/${QUASAR_MODE}" /app/dist/out

FROM nginx:alpine AS runtime

ENV PORT=8080

COPY --from=builder /app/dist/out /usr/share/nginx/html
COPY docker/nginx.conf.template /etc/nginx/templates/default.conf.template

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null "http://127.0.0.1:${PORT}/healthz" || exit 1
