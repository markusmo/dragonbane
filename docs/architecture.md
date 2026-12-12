# Architecture

## Project Structure
- Single Page Application (PWA ready) using Quasar Framework v2 and Vue 3.
- Build tool: Vite via `@quasar/app-vite` (v3).
- Module system: Node ESM (`"type": "module"`).
- State Management: Pinia with persisted state.
- Routing: Vue Router (hash mode).
- Containerization: Multi-stage [Dockerfile](file:///Users/mohi/Programming/dragonbane/Dockerfile) (Node 24 builder -> `nginx:alpine` runtime serving on `$PORT`, default `8080`).
- CI/CD: [release-container.yml](file:///Users/mohi/Programming/dragonbane/.github/workflows/release-container.yml) builds multi-arch images to GHCR and attaches a `linux/amd64` archive to GitHub Releases.
