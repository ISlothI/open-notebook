# syntax=docker/dockerfile:1
FROM node:26-trixie-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS dev
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci --ignore-scripts --no-audit --no-fund
COPY . .
# Vite keeps its cache next to the dependencies.
RUN mkdir -p node_modules/.vite node_modules/.vite-temp && chown -R 1000:1000 node_modules/.vite node_modules/.vite-temp
USER 1000:1000
CMD ["npm", "run", "dev"]

FROM dev AS builder
RUN npm run build -- --outDir /tmp/dist

FROM mcr.microsoft.com/playwright:v1.66.1-noble@sha256:6e51ecafc37cbc4a35e851b5610767561f89e7f0de7d2e91032b74a24f854199 AS e2e
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts --no-audit --no-fund
COPY playwright.config.ts tsconfig.json ./
COPY e2e ./e2e
USER 1001:1001
CMD ["npm", "run", "e2e"]

FROM caddy:2-alpine@sha256:003a97808e781aa9f7e75cc2f43d34d461099031faf5e20faefb9f61126836f0 AS runtime
# Security updates are applied, because fixes appear faster than new base images; Alpine
# removes superseded package versions, so they are not pinned. Review by 2027-06-30.
# The low-port capability is not needed, and it prevents starting without capabilities.
# hadolint ignore=DL3017,DL3018
RUN apk upgrade --no-cache && setcap -r /usr/bin/caddy
COPY Caddyfile /etc/caddy/Caddyfile
COPY --from=builder /tmp/dist /srv
USER 65532:65532
EXPOSE 8080
