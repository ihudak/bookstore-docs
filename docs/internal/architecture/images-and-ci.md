---
title: Images and CI
description: The Bookstore container images and their tags, the GitHub Actions workflows that build and publish them, and how a release is cut.
type: architecture
audience: engineering
visibility: internal
order: 40
---
<!-- docs-visibility: internal -->

All images are published to the GitHub container registry under `ghcr.io/ihudak`, for `linux/amd64` and `linux/arm64`.

## Images

| Image | Built from | Purpose |
|---|---|---|
| `java-noagent` | `noagent/Dockerfile` | Base image: the Eclipse `temurin` Java 21 image, no agent. |
| `java-agents` | `agents/Dockerfile` | Base image: downloads OneAgent or the OpenTelemetry Java agent when the pod starts. |
| `java-preinstrument` | `agents/Dockerfile`, `AGENTS_PRELOAD=true` | Base image: both agents built in. |
| `<service>-noagent`, `<service>-agents`, `<service>-preinstrument` | `<service>/Dockerfile` on the matching base | A service's JAR on a base image. |
| `node-angular-noagent` | `web/base/noagent/Dockerfile` | Base image for the web app. |
| `web-noagent` | `web/Dockerfile` | The web app, served by `ng serve`. |
| `dt-mysql`, `dt-postgres` | `database/mysql`, `database/pg` | The official database images plus init scripts that create the service databases. |

### Tags

| Tag | Meaning |
|---|---|
| `latest`, `noble` | Ubuntu (Noble) base, newest build. |
| `alpine` | Alpine base, newest build. |
| `<version>`, `<version>-alpine` | A release, such as `v1.9.0`. |
| `build_<run>`, `build_<run>-alpine` | A workflow run. |

The web app and the database images have no `noble` tag, and the web app has no agent variants. `preset_deployment.sh` writes the variant and the `latest` or `alpine` tag into the manifests.

The entry point of the `agents` base image sends a deployment event, then starts the JAR with the agent that `AGENT` names, or without one when `AGENT` is unset or `none`. It tests only that `DT_ENV_URL` and `DT_TOKEN` are defined, which the manifests always make them, so a `oneAgent` service whose OneAgent download fails exits.

## Workflows

| Workflow | Trigger | What it does |
|---|---|---|
| `gradle.yml` | Every push and pull request, every branch | `./gradlew build` on Java 21, and submits the dependency graph to GitHub. |
| `docker-images.yml` | A pushed `v*.*.*` tag, or by hand with a version and a `publish` switch | Bumps the version and date across the repository and opens a pull request with the bump; builds the JARs without tests; builds every image above. It pushes them on a tag, or by hand with `publish` set. |
| `deploy-otel.yml` | Push to `master` that changes `.github/workflows/` | Deploys the OpenTelemetry instrumentation for the repository's GitHub Actions. |
| `observability*.yml` | Workflow runs, check suites, and repository events such as pushes and pull requests | Export traces, metrics and logs of the workflows and the repository's activity. |
| `copilot-setup-steps.yml` | Push | Setup steps for GitHub Copilot's coding agent. |

The jobs of `gradle.yml`, `docker-images.yml` and `deploy-otel.yml` are instrumented with the OpenTelemetry GitHub Actions instrumentation and exports to the Dynatrace environment in the `DT_ENV_URL` and `DT_TOKEN` repository secrets. The image workflow also uses `DT_ENV_ID`; `deploy-otel.yml` uses `DEPLOY_OBSERVABILITY_TOKEN`.

## Cut a release

1. Merge the changes to `master`, with `gradle.yml` green.
2. Tag the commit and push the tag:

    ```bash
    git tag v1.9.1
    git push origin v1.9.1
    ```

3. `docker-images.yml` builds and pushes every image with the tags `latest`, `alpine`, `v1.9.1` and `build_<run>`.
4. Review and merge the pull request `chore: bump version to v1.9.1`. It sets the version in every `application.properties`, the Dockerfiles, the manifests and the web app.

The workflow builds from the bumped files, so the images carry the new version; `master` gets it when the pull request is merged. To build images without publishing them, run the workflow by hand with `publish` cleared.

## Local image builds

`k8s/build_docker_all.sh` and the `push_docker.sh` scripts build and push images from a workstation. Their image names add an architecture suffix, such as `java-agents-x64`, which the manifests don't use. Prefer the workflow.
