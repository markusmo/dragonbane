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
  4. Added `.github/workflows/release-container.yml` to resolve the Node.js version from `.nvmrc` (`actions/setup-node@v4`), pass it as `NODE_VERSION` to `Dockerfile`, push multi-arch images (`linux/amd64`, `linux/arm64`) to GHCR, and attach a `linux/amd64` `docker save` archive to a GitHub Release on `v*` tags or manual dispatch.
- **Consequences**: Zero-config deployment on DigitalOcean App Platform and similar hosts while preserving existing `deploy.sh` behavior.

## ADR 003: Dependency & TypeScript Config Cleanup

- **Context**: `.npmrc` contained pnpm-only options (`shamefully-hoist`, `strict-peer-dependencies`), and `package.json` still listed legacy `electron-packager@17.1.2` alongside `@electron/packager@20.3.0`, pulling in deprecated transitive packages (`inflight`, `lodash.get`, `glob@7`, `boolean`, `rcedit`). Pruning those orphaned root packages also exposed `src-pwa/*.ts` failing root `vue-tsc` checks when `src-pwa/node_modules` is not installed.
- **Decision**: Removed `.npmrc` and `electron-packager`, excluded `./../src-pwa` from root `.quasar/tsconfig.json` via `extendTsConfig` in `quasar.config.ts`, and set `"exclude": []` in `src-pwa/tsconfig.json` so ESLint's project service still resolves `src-pwa` files.
- **Consequences**: `npm install`, `npm run lint`, and `npm run build` succeed cleanly on fresh installs without npm config or deprecation warnings.

## ADR 004: DigitalOcean App Platform Static Site Deployment

- **Context**: The app is a client-only SPA (`localStorage` persistence via `pinia-plugin-persistedstate`) targeting `dragonbane.mohanty.dev`.
- **Decision**: Added `.do/app.yaml` (`static_sites`, `deploy_on_push: false`, `PUBLIC_PATH=/`, `output_dir: dist/spa`), `.github/workflows/deploy-static.yml` (triggered on `v*` tags, `workflow_dispatch`, and `workflow_call`), and `.github/workflows/release.yml` (creates a `v*` tag and calls `deploy-static.yml`).
- **Consequences**: Zero idle compute cost, fixed domain/TLS certificate preserving `localStorage`, and tag-gated deployments.
