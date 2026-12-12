# Architectural Decisions

## ADR 001: ES Module Adoption and PostCSS Config Format

- **Context**: The project was configured with `"type": "module"` in `package.json`, causing PostCSS loading to fail because `postcss.config.js` was using CommonJS (`module.exports` and `require`).
- **Decision**: Converted `postcss.config.js` to ESM syntax using `import autoprefixer from 'autoprefixer'` and `export default { plugins: [ autoprefixer(...) ] }`.
- **Consequences**: Compatible with native Node ESM and Vite's PostCSS loader without needing `.cjs` workarounds.

## ADR 002: Containerization & GitHub Release Pipeline

- **Context**: Deployments on container PaaS platforms (e.g., DigitalOcean App Platform) expect root-path serving (`/`) and configurable `PORT` binding, while `deploy.sh` targets `/apps/dragonbane/`.
- **Decision**:
  1. Made `publicPath` in `quasar.config.ts` configurable via `PUBLIC_PATH` (defaulting to `/apps/dragonbane/`, overridden to `/` in `Dockerfile`).
  2. Configured rootless `docker.io/nginxinc/nginx-unprivileged:alpine` (`USER 101`, group `0` writable runtime dirs) via `docker/nginx.conf.template` to bind `$PORT` (default `8080`) with `/healthz` and SPA fallback.
  3. Used fully-qualified `docker.io/...` base images and omitted BuildKit-only `# syntax=` and non-OCI `HEALTHCHECK` directives so the image builds cleanly with Podman/Buildah as well as Docker.
  4. Added `.github/workflows/release-container.yml` to push multi-arch images (`linux/amd64`, `linux/arm64`) to GHCR and attach a `linux/amd64` `docker save` archive to a GitHub Release on `v*` tags or manual dispatch.
- **Consequences**: Zero-config deployment on DigitalOcean App Platform and similar hosts while preserving existing `deploy.sh` behavior.
