# Bookstore documentation content Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace every scaffold stub in `bookstore-docs` with real, sourced documentation of the Bookstore as it is on `ihudak/bookstore` `origin/master`, in a public and an internal portal.

**Architecture:** One content check script (`scripts/check-content.sh`) is written first and fails while stubs remain; each later task fills one section from named source files read with `git -C ~/dev/demo/bookstore show origin/master:<path>`, then runs the script and both strict builds until its section passes. Navigation lives in both `mkdocs.yml` and `mkdocs.internal.yml` and is edited together.

**Tech Stack:** MkDocs Material 9.x (`--strict`), Vale 3.x (`.vale.ini`: Vale, Google, write-good), bash.

**Spec:** `design/2026-12-09-content-design.md`

## Global Constraints

- Source of truth: `ihudak/bookstore` at `origin/master`, read only with `git -C /home/ihudak/dev/demo/bookstore show origin/master:<path>` or `git ls-tree origin/master` — never the clone's working tree (it is on an unmerged feature branch). Release history uses `git tag --merged origin/master` (28 tags, `v1.*`, newest `v1.9.0`).
- Never document the fault-injection system: no `SecurityController`, no `configs` table / `ConfigModel`, no `/api/v1/config` endpoints (present on every service), no web-app Configs screens (`configs`, `create-config`, `update-config` routes), no `dt.failure.*` / `dt.slowdown.*` / `dt.crash.*` / `dt.work.hard` / `dt.simulate.crash`, no "unhealthy" / "fault" / "failure rate" framing.
- No Dynatrace tenant or MCP URLs (`amd808`, `tac886`, `.vscode/mcp.json`); no values from `k8s/secret.yaml` — the secret's name (`bookstore-secret`) and key names only.
- Nothing from the unmerged BOOK-2-01 storefront-ratings work (`version/v1.7.7`, PRs #13, #15, #16). The ratings service and its admin screens on `master` are in scope.
- Product framing: "a microservices bookstore demo used to showcase observability with Dynatrace, with a built-in load generator (the `ingest` service)". Name the product "Bookstore" in prose.
- Frontmatter (generic repo — the example-docs `## Fields` do not apply): keep every existing key; `title` sentence case, no trailing period; `description` one sentence, no `: ` unquoted; reserved keys per `frontmatter-guidelines.md` §Reserved keys — public pages `type: tutorial|how-to|reference|explanation`, internal pages `audience: engineering`, `visibility: internal`, `type: architecture|decision|runbook|api-reference`; `order` sets position. No `changelog:` entries: filling a stub is the page's first publication. Every internal page keeps `<!-- docs-visibility: internal -->` as its first body line.
- Nav: a page added or removed is added to or removed from **both** `mkdocs.yml` and `mkdocs.internal.yml` (the internal nav is the public nav plus `Internal documentation`), sorted by `order`, then title. Rename the label `'What is bookstore'` to `'What is Bookstore'` in both.
- Images: in-repo under `docs/assets/`, ≤ 307200 bytes each.
- Vale vocabulary: add a real technical term to `styles/config/vocabularies/Project/accept.txt` only when Vale raises an error on it; one regex-escaped term per line, capital-admitting form (`[Kk]ubectl`).

## Review Focus

1. **The `/api/v1/config` endpoints leak into an API table** — every service has a `ConfigController`; a reader expects only the business endpoints. Check script forbids `/api/v1/config` and `ConfigController` in `docs/`.
2. **A secret value lands on the configuration page** — a reader copying the page must never get a real token. Check script compares `docs/` against each value in `origin/master:k8s/secret.yaml` and reports only a count.
3. **Unmerged or wrong-branch content** — a ratings storefront screen or a feature only on `version/v1.7.7` documented as existing. Pinned by the source rule; the check script forbids `storefront`.
4. **A public page links into `internal/`** — the public build then has a broken link. Pinned by `mkdocs build --strict -f mkdocs.yml` in the script, plus gate 2.
5. **The two navs drift** — a page reachable in one portal and not the other. Check script compares the public nav with the internal nav minus its `Internal documentation` block.

---

### Task 1: Content check script

**Files:**
- Create: `scripts/check-content.sh`

**Interfaces:**
- Produces: `scripts/check-content.sh [<path>...]` — exit 0 when every check passes, 1 otherwise; with paths (files or directories, e.g. `docs/index.md docs/discover`), the stub check covers only those, every other check runs repo-wide. Prints one `FAIL <check>: <detail>` line per failure, never a secret value.

- [ ] **Step 1: Write `scripts/check-content.sh`** with these checks, in order:
  1. `stub` — a page under the given paths still contains `**What belongs here:**` (the scaffold's stub marker); detail = the file path.
  2. `forbidden` — `grep -rniE` over `docs/` for `SecurityController|ConfigModel|/api/v1/config|dt\.(failure|slowdown|crash|work\.hard|simulate)|\bfault|unhealthy|storefront|amd808|tac886|mcp\.json` (`\bfault`, so `default` does not match) and `grep -rnw` for `configs`; detail = file:line, the term.
  3. `secret` — each value under `data:` / `stringData:` of `origin/master:k8s/secret.yaml` that is ≥ 8 characters, and its base64-decoded form, each searched with `grep -rFq` in `docs/`; detail = `N secret value(s) found`, never the value.
  4. `nav` — the `nav:` list of `mkdocs.yml` equals that of `mkdocs.internal.yml` with its `'Internal documentation'` block removed (compare with the mkdocs interpreter's `yaml.safe_load`, `!!python/name` tags ignored).
  5. `build` — `mkdocs build --strict -q -f mkdocs.yml` and `-f mkdocs.internal.yml` both exit 0.
  6. `vale` — `vale --no-global --minAlertLevel=error docs/` exits 0.
  7. `gate2` — `grep -rl 'docs-visibility: internal' site/` finds nothing.

- [ ] **Step 2: Run it to see it fail**

Run: `bash scripts/check-content.sh`
Expected: exit 1, `FAIL stub:` lines for all 31 stub pages; `forbidden`, `secret`, `nav`, `build`, `vale`, `gate2` pass.

- [ ] **Step 3: Commit**

```bash
git add scripts/check-content.sh design/
git commit -m "docs: add the content design, plan and check script"
```

### Task 2: Home and "What is Bookstore"

**Files:**
- Modify: `docs/index.md`, `docs/discover/{index,how-it-works,use-cases,roles,glossary}.md`, `mkdocs.yml`, `mkdocs.internal.yml` (nav label)

**Sources:** `README.md`, `CLAUDE.md` § Project Overview, § Architecture (Gradle modules, inter-service communication, database split, `ingest` service, K8s service ports), `settings.gradle`, `web/src/app/app-routing.module.ts`, `BookStore.png` (37157 bytes — may be copied to `docs/assets/bookstore.png`).

- [ ] **Step 1: Run the check on the section** — `bash scripts/check-content.sh docs/index.md docs/discover` → `FAIL stub` for `docs/index.md` and the 5 discover pages.
- [ ] **Step 2: Write the pages.** Home: what Bookstore is, the two portals, where to start. How it works: the 9 services (books, clients, carts, storage, orders, ratings, payments, dynapay, ingest), the Angular web app, ingress `/api`, MySQL vs PostgreSQL. Use cases: observability demos, load generation, API exploration. Roles: shop administrator (web app), operator (deploys on Kubernetes), developer. Glossary: every product term the portal uses (storage = inventory, vend, ingest, DynaPay, agent image).
- [ ] **Step 3: Run the check** — `bash scripts/check-content.sh docs/index.md docs/discover` → exit 0.
- [ ] **Step 4: Commit** — `git commit -m "docs: describe what Bookstore is and how it works"`

### Task 3: Get started

**Files:**
- Modify: `docs/get-started/{index,requirements,install}.md`

**Sources:** `README.md` § Build (Prerequisite, Configuration, Deployment), `k8s/README.adoc`, `k8s/namespace.yaml`, `k8s/ingress.yaml`, `k8s/preset_deployment.sh`, `k8s/restart.sh`.

- [ ] **Step 1:** `bash scripts/check-content.sh docs/get-started` → 3 stub failures.
- [ ] **Step 2: Write the pages.** Requirements: Kubernetes (Docker Desktop, AKS or Minikube), ingress-nginx, `kubectl`, a Dynatrace tenant only for instrumented images. Install: ingress controller per platform; set the ingress host; configmap, agent configmap, secret (key names only); `preset_deployment.sh` modes; manual `kubectl apply` order (namespace → configmaps → secret → databases → services → web → ingress) and the `restart.sh -web` shortcut; open the web app at the ingress host.
- [ ] **Step 3:** `bash scripts/check-content.sh docs/get-started` → no failures for the section.
- [ ] **Step 4: Commit** — `git commit -m "docs: add requirements and Kubernetes installation"`

### Task 4: Guides — using the web app

**Files:**
- Modify: `docs/guides/index.md`
- Create: `docs/guides/{books,clients,carts,storage,orders,ratings,load-generator}.md` (+ nav entries in both configs)

**Sources:** `web/src/app/app-routing.module.ts`, `web/src/app/<area>/**/*.component.{html,ts}` for books, clients, carts, storage, orders, ratings, ingest (data-generator, settings, versions — **not** `ingest/configs`), `web/src/app/app.component.html` (menu).

- [ ] **Step 1:** `bash scripts/check-content.sh docs/guides` → 1 stub failure.
- [ ] **Step 2: Write one how-to per area**, each listing what the screens do as numbered tasks (list, create, view, update, delete; storage also ingest-book and sell-book; orders also submit and cancel). The load-generator page covers the data-generator screen, versions and the environment settings screen — the settings only as far as their purpose is established from `ingest` code; leave out what cannot be established.
- [ ] **Step 3:** `bash scripts/check-content.sh docs/guides` → no failures; `nav` passes.
- [ ] **Step 4: Commit** — `git commit -m "docs: add web app guides"`

### Task 5: Reference

**Files:**
- Modify: `docs/reference/{index,configuration,data-model,errors}.md`, `docs/reference/api/index.md`
- Create: `docs/reference/api/{books,clients,carts,storage,orders,ratings,payments,dynapay,ingest}.md`
- Rename: `docs/reference/cli.md` → `docs/reference/scripts.md` (`git mv`)
- Delete: `docs/reference/limits.md`
- Modify: navs in both configs

**Sources:** every `*/src/main/java/**/controller/*Controller.java` except `ConfigController` and `SecurityController` (method, path, parameters, request body, responses; `@Operation` texts where present); `build.gradle` (springdoc → Swagger UI path); `k8s/configmap.yaml` (33 keys), `k8s/config_agents.yaml`, `k8s/secret.yaml` (names only), `*/src/main/resources/application*.properties`; `k8s/*.sh`, `k8s/*.bat`, `*/push_docker.sh`; `common` and service `model/` classes except `ConfigModel`; `exceptions/src/main/**` and each service's exception handler.

- [ ] **Step 1:** `bash scripts/check-content.sh docs/reference` → stub failures for the reference pages.
- [ ] **Step 2: Write the API pages** — API index: base path `/api/v1/<resource>` behind the ingress `/api`, per-service K8s ports (clients 81 … ingest 89), JSON, `GET /api/v1/version` on every service, Swagger UI. One page per service: a table `Method | Path | Purpose | Body / parameters` from its business controller(s).
- [ ] **Step 3: Write configuration, scripts, data model, errors** — configuration: each configmap key with meaning (tenant keys `DT_ENV_ID`, `DT_ENV_URL` with placeholder values only), agent configmap values `oneAgent | otelAgent | none`, secret key names, Spring profiles via `DT_BOOKSTORE_PROFILE`. Scripts: each script, flags, effect. Data model: Book, Client, Cart, Storage, Order, Rating, Payment, DynaPay, Version fields. Errors: each exception class → HTTP status → when it is raised (excluding `SecurityException` raised by the excluded system — omit it).
- [ ] **Step 4:** `bash scripts/check-content.sh docs/reference` → no failures; `forbidden` passes (no `/api/v1/config`).
- [ ] **Step 5: Commit** — `git commit -m "docs: add API, configuration, scripts, data model and error reference"`

### Task 6: Integrations, administration, troubleshooting, what's new, support

**Files:**
- Modify: `docs/integrations/index.md`, `docs/administration/index.md`, `docs/troubleshooting/{index,faq,known-issues}.md`, `docs/whats-new/{index,v1/index,v1/maintenance}.md`, `docs/support.md`
- Delete: `docs/whats-new/deprecations.md` (+ navs)

**Sources:** `agents/README.adoc`, `agents/Dockerfile`, `agents/scripts/*`, `noagent/README.adoc`, `web/base/{oneagent,noagent}`, `k8s/config_agents.yaml`, `lambda-bankinfo/*`, `dynapay/**/BankInfoController.java`, `dynapay/**/LambdaValidator.java`, `DT_BANK_CHECK` / `AWS_LAMBDA_URL`; `README.md` notes; `git tag --merged origin/master` with `git log -1 --format=%cs <tag>` and `git log --oneline <prev>..<tag>`.

- [ ] **Step 1:** `bash scripts/check-content.sh docs/integrations docs/administration docs/troubleshooting docs/whats-new docs/support.md` → stub failures.
- [ ] **Step 2: Write the pages.** Integrations: OneAgent, OpenTelemetry and no-agent images and how `AGENT` selects them; the AWS Lambda bank-info check (`DT_BANK_CHECK: lambda | rand`). Administration: namespaces, data persistence (a DB restart resets data; `restart.sh -nodb`), managing ingress, removing the app. Troubleshooting: ingress not reachable (restart Docker Desktop after ingress-nginx), pods not starting (image, configmap), connecting to a pod. What's new: v1 history from the tags — one line per tag with date and the user-visible changes, no commit hashes. Support: where to report issues (the GitHub repository).
- [ ] **Step 3:** the same command → exit 0.
- [ ] **Step 4: Commit** — `git commit -m "docs: add integrations, administration, troubleshooting and release history"`

### Task 7: Internal portal

**Files:**
- Modify: `docs/internal/index.md`, `docs/internal/architecture/index.md`, `docs/internal/decisions/index.md`, `docs/internal/runbooks/index.md`
- Create: `docs/internal/architecture/{services,build-and-test,images-and-ci}.md`, `docs/internal/decisions/{0001-rest-calls-between-services,0002-two-database-engines,0003-agent-selected-per-service}.md`, `docs/internal/runbooks/{redeploy,reset-databases,shell-into-a-pod,remove-the-app}.md` (+ internal nav only)

**Sources:** `CLAUDE.md` § Build Commands, § Architecture, § Kubernetes Conventions (not § Fault Injection System, § Dynatrace Problem Analysis, § Dynatrace MCP Server); `settings.gradle`, root and module `build.gradle`, `gradle.properties`; `*/Dockerfile`; `.github/workflows/{gradle,docker-images,deploy-otel}.yml`; `k8s/*.yaml`, `k8s/*.sh`; `database/{mysql,pg}/*`; `ingest/src/main/java/**` (load-generator call flow).

- [ ] **Step 1:** `bash scripts/check-content.sh docs/internal` → 4 stub failures.
- [ ] **Step 2: Write the pages** with the visibility marker as the first body line. Architecture: module map, request path browser → ingress → web/API services → DBs, service-to-service RestTemplate calls with env-var URLs, port table, ingest flow. Build and test: Java 21 / Gradle commands, Angular commands, H2 in tests. Images and CI: image names `ghcr.io/ihudak/{service}-agents|noagent`, what each workflow does. Decisions: Context / Decision / Consequences, each headed "Reconstructed from the code on 2026-12-09". Runbooks: trigger, checks, steps, rollback.
- [ ] **Step 3:** `bash scripts/check-content.sh docs/internal` → no failures; `gate2` passes.
- [ ] **Step 4: Commit** — `git commit -m "docs: add the internal architecture, decisions and runbooks"`

### Task 8: Whole-portal verification and delivery

**Files:** none new.

- [ ] **Step 1:** `bash scripts/check-content.sh` → exit 0, no `FAIL` lines.
- [ ] **Step 2:** fact-check pass — for each API page, every row's method and path appear in its controller on `origin/master` (grep), and no row is missing.
- [ ] **Step 3:** push `ih/docs-content`, open the PR (title `docs: write the Bookstore public and internal documentation`, body ending with the Claude Code line), wait for CI to finish, merge with `--merge --delete-branch`, update local `main`.
- [ ] **Step 4:** the operator runs `/docs-workflows:docs-serve /home/ihudak/dev/demo/bookstore-docs`.
