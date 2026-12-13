# Architecture

## Project Structure
- Single Page Application (PWA ready) using Quasar Framework v2 and Vue 3.
- Build tool: Vite via `@quasar/app-vite` (v3).
- Module system: Node ESM (`"type": "module"`).
- State Management: Pinia with persisted state.
- Routing: Vue Router (hash mode).
- Containerization: Multi-stage [Dockerfile](file:///Users/mohi/Programming/dragonbane/Dockerfile) (Node 24 builder -> rootless `nginxinc/nginx-unprivileged:alpine` runtime on UID `101` and `$PORT`, default `8080`), OCI/Podman/Docker compatible.
- CI/CD: [release.yml](file:///Users/mohi/Programming/dragonbane/.github/workflows/release.yml) creates `v*` release tags and invokes [deploy-static.yml](file:///Users/mohi/Programming/dragonbane/.github/workflows/deploy-static.yml) to deploy the DigitalOcean App Platform Static Site ([.do/app.yaml](file:///Users/mohi/Programming/dragonbane/.do/app.yaml)).
