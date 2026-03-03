---
paths:
  - "Dockerfile*"
  - "docker-compose*"
  - ".dockerignore"
---
# Skill: Docker & Containers

## When This Applies
Dockerfile creation, docker-compose, container optimization, image security.

## Core Patterns
- Multi-stage builds (build stage + runtime stage)
- Smallest base image possible (alpine, distroless, slim)
- .dockerignore to exclude node_modules, .git, secrets
- Non-root user in runtime stage
- COPY before RUN for cache efficiency (dependencies before source)
- Explicit EXPOSE for documentation
- HEALTHCHECK instruction for orchestrator integration

## Anti-Patterns
- `latest` tag in production (always pin versions)
- Running as root in containers
- Copying entire project context (use .dockerignore)
- Installing dev dependencies in production image
- Storing secrets in image layers (use runtime env or secrets manager)

## Gotchas
- Each RUN creates a layer — combine related commands with &&
- COPY --chown is cheaper than COPY + RUN chown (single layer)
- Alpine uses musl libc — some Node.js native modules need rebuilding
- Docker layer cache invalidates from the changed layer downward

## Security Considerations
- Scan images with Trivy, Snyk, or ECR scanning
- Pin base image digests for reproducibility
- No secrets in ENV or ARG instructions (visible in image history)
- Read-only filesystem where possible (--read-only flag)

## Reference Commands
- `docker build -t app:v1 --target production .`
- `docker scan app:v1` — vulnerability scan
- `docker history app:v1` — inspect layers
- `docker compose up -d --build`
