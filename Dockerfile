ARG NODE_VERSION=24

FROM docker.io/library/node:${NODE_VERSION}-alpine AS builder

WORKDIR /app

ARG PUBLIC_PATH=/
ARG QUASAR_MODE=spa
ENV PUBLIC_PATH=${PUBLIC_PATH}

COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts

COPY . .
RUN npx quasar prepare && \
    if [ "$QUASAR_MODE" = "pwa" ]; then \
      npm --prefix src-pwa install --no-audit --no-fund; \
    fi && \
    npx quasar build -m "${QUASAR_MODE}" && \
    mv "/app/dist/${QUASAR_MODE}" /app/dist/out

FROM docker.io/nginxinc/nginx-unprivileged:alpine AS runtime

ENV PORT=8080

USER 0
COPY --from=builder --chown=101:0 /app/dist/out /usr/share/nginx/html
COPY --chown=101:0 docker/nginx.conf.template /etc/nginx/templates/default.conf.template
RUN chgrp -R 0 /etc/nginx/conf.d /var/cache/nginx /var/log/nginx && \
    chmod -R g=u /etc/nginx/conf.d /var/cache/nginx /var/log/nginx && \
    chmod -R a+rX /usr/share/nginx/html
USER 101

EXPOSE 8080
