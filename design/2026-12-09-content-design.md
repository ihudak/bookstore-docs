# Bookstore documentation content — design

Date: 2026-12-09 · Status: approved

## Intent

Hand-written documentation for the Bookstore as it exists on the code repository's
`master` branch (`origin/master` of `ihudak/bookstore`) — the original project, without
the unmerged BOOK-2-01 storefront-ratings pull requests. Two halves: a **public**
portal for people running and using the Bookstore, and a **technical (internal)**
portal for people building and operating it. The portal must build and serve so it can
be read in a browser.

## Goals

- Every page carries real content sourced from `origin/master`; no placeholder stubs in
  either published site.
- Public portal (`mkdocs.yml`, port 8000): what Bookstore is, how to install it on
  Kubernetes, how to use the web app, the REST API, configuration, scripts, integrations,
  troubleshooting and release history.
- Internal portal (`mkdocs.internal.yml`, port 8001): everything public plus
  `docs/internal/` — architecture, build and test, images and CI, runbooks, and decision
  records.

## Non-goals and anti-goals

- **Never document the fault-injection system** (bookstore `CLAUDE.md`): no
  `SecurityController`, no `configs` table, no `dt.failure.*` / `dt.slowdown.*` /
  `dt.crash.*` / `dt.work.hard` / `dt.simulate.crash` keys, no web-app **Configs**
  screens, and no "unhealthy environment" framing of the product's purpose.
- No Dynatrace tenant or MCP URLs, and no secret values from `k8s/secret.yaml` —
  secret *names* only.
- Nothing from the unmerged PRs (`version/v1.7.7`, PRs #13, #15, #16).
- No invented facts: a fact the code does not support is left out.

## Approaches considered

- **A — generated with `/docs-workflows:docs-audit` + `/docs-write`:** a backlog and
  per-unit drafting runs; thorough, but heavyweight for a small project.
- **B — single-pass import of the README:** fast, but thin and repeats its gaps.
- **C — scaffold with `/docs-init`, then write every page by hand from `origin/master`
  (chosen):** the operator accepts hand-writing for a small project; the scaffold gives
  the structure, CI and lint, and the content is sourced directly from the code.

## Decisions

- **Product framing:** a microservices bookstore demo used to showcase observability
  with Dynatrace, with a built-in load generator (the `ingest` service).
- **Public sections:** discover (overview, how it works, use cases, roles, glossary);
  get started (requirements, install on Docker Desktop / AKS / Minikube); guides (one
  task page per web-app area: books, clients, carts, storage, orders, ratings, load
  generator); reference (REST API per service as endpoint tables from the controllers,
  noting the Swagger UI the services serve; configuration — configmap keys, agent
  selection, secret names; scripts — replaces the CLI stub; data model; errors);
  integrations (OneAgent / OpenTelemetry / no-agent images, AWS Lambda bank-info check);
  administration; troubleshooting; what's new (v1 history from the tags).
- **Internal sections:** architecture (services, ports, PostgreSQL/MySQL split,
  RestTemplate calls, load-generator flow); build and test (Gradle, Angular); images and
  CI workflows; runbooks (redeploy, reset databases, shell into a pod, clean up);
  decision records reconstructed from the code, each marked as reconstructed.
- **Stubs without a factual basis are deleted** (likely `reference/limits.md`,
  `whats-new/deprecations.md`), not left as placeholders.
- The nav label "What is bookstore" is capitalised to "What is Bookstore".
- Work lands on branch `ih/docs-content` through a pull request.

## Verification

- `mkdocs build --strict` for both configs passes.
- `vale docs/` exits 0 (no errors).
- Gate 2: the internal marker is absent from the public build.
- The forbidden terms above are absent from `docs/` (grep check).
- The operator views the result with `/docs-workflows:docs-serve`.

## Left to the builder

Page wording, page order within a section (frontmatter `order`), and the exact split of
API tables across pages.
