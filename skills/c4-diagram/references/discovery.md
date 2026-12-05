# Discovering architecture facts in a repository

Goal: base every diagram element on evidence. Look in roughly this order and
note file paths for each finding.

## System and users (context level)

- `README*`, `docs/`, product docs: what the system does, for whom.
- Auth/roles: role enums, permission tables, OAuth scopes, route guards,
  admin areas → **people/roles** (e.g. Customer, Admin, Support agent).
- Inbound integrations: webhooks, public APIs, partner endpoints → other
  **systems that use ours**.

## Containers (container level)

| Evidence | Likely container |
|---|---|
| `Dockerfile`, `docker-compose*.yml` services | apps, services, databases, brokers |
| Kubernetes/Helm (`Deployment`, `StatefulSet`, `CronJob`) | services, workers, jobs |
| Monorepo apps (`apps/*`, `services/*`, `packages/*` with a start script, Nx/Turbo/Lerna workspaces, Gradle/Maven modules with `main`) | separate deployables |
| `serverless.yml`, SAM/CDK functions, `functions/` | serverless functions |
| Frontend build (`vite.config.*`, `next.config.*`, `angular.json`) | web app / SPA |
| Mobile (`android/`, `ios/`, `pubspec.yaml`) | mobile app |
| DB clients, ORMs, migrations (`prisma/`, `migrations/`, `flyway`, `liquibase`) | database (+ technology) |
| Kafka/RabbitMQ/SQS/PubSub clients, topic/queue names | message broker / queues |
| S3/GCS/Azure Blob clients | object storage |
| Redis/Memcached clients | cache |
| Separate `main`/entry point in the same codebase (e.g. worker vs. web) | separate container from one codebase |

Shared libraries, packages without their own runtime and Docker sidecars for
local dev (e.g. `adminer`, `mailhog`) are **not** containers of the system.

## External systems

- HTTP clients with base URLs, SDKs (Stripe, Auth0/Keycloak, SendGrid, Twilio,
  Salesforce, OpenAI, …), env vars like `*_URL`, `*_API_KEY`, `*_ENDPOINT`.
- `.env.example`, config files, Helm values, Terraform outputs.
- Owned by another team in the same company? Still an external **software
  system** from this system's perspective (mark it `External` or with a tag
  such as `Internal` if you want to distinguish it).

## Relationships

- Who calls whom: HTTP clients and routes, gRPC stubs, GraphQL clients,
  message producers/consumers (topic names link producer → consumer), DB
  connection strings, scheduled jobs.
- Label with **intent** ("Publishes order events to") and **technology**
  ("Kafka", "HTTPS/JSON", "gRPC", "SQL/TCP").
- Direction = who initiates. For async messaging, draw producer → topic and
  topic → consumer, or producer → consumer "via topic X" (pick one style and
  keep it consistent across the model).

## Components (component level, one container)

- Top-level packages/modules/namespaces, bounded contexts, feature folders.
- Framework stereotypes: controllers/routes, services/use cases, repositories,
  message handlers, scheduled jobs, adapters/clients for external systems.
- Group by responsibility, not by file. 5–15 components per container is typical.

## Deployment

- Terraform/Pulumi/CDK/Bicep: cloud provider, regions, managed services, clusters.
- Helm charts, Kustomize overlays (`overlays/prod`), namespaces, replica counts.
- CI/CD (`.github/workflows`, `.gitlab-ci.yml`): which environments exist and
  where each artifact is deployed.

## When evidence is missing

Don't guess silently. Either ask the user, or add the element with a
`# TODO verify` marker (DSL) / a "To verify" list (sketch) and report it.
