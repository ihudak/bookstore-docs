---
title: Configuration
description: Every Bookstore configuration key—the config map, the agents config map, the secret's keys and the Spring profiles—with its meaning and shipped value.
type: reference
order: 20
changelog:
  - 2026-12-09 Noted that the ratings service checks purchases with orders through DT_ORDERS_SERVER and logs refused ratings in every Spring profile.
---

Bookstore reads its configuration from two config maps and one secret in the `bookstore` namespace, all in the code repository's `k8s/` folder. Every service loads `bookstore-configmap` and `bookstore-secret` whole, as environment variables; the databases read their user names and passwords from the secret. Apply a change with `kubectl apply -f <file>`, then restart the deployments that read it; see [Scripts](scripts.md).

## Config map: `bookstore-configmap`

File: `k8s/configmap.yaml`.

### Databases and addresses

| Key | Meaning | Shipped value |
|---|---|---|
| `DT_MYSQL_SERVER` | MySQL host. Append `.databases` if MySQL runs in a `databases` namespace. | `mysql-service` |
| `DT_MYSQL_PORT` | MySQL port. | `3306` |
| `DT_PG_SERVER` | PostgreSQL host. Append `.databases` if PostgreSQL runs in a `databases` namespace. | `postgres-service` |
| `DT_PG_PORT` | PostgreSQL port. | `5432` |
| `DT_CLIENTS_SERVER` | Host and port other services use to call `clients`. | `clients-svc:81` |
| `DT_BOOKS_SERVER` | The same, for `books`. | `books-svc:82` |
| `DT_CARTS_SERVER` | The same, for `carts`. | `carts-svc:83` |
| `DT_STORAGE_SERVER` | The same, for `storage`. | `storage-svc:84` |
| `DT_ORDERS_SERVER` | The same, for `orders`. `ratings` also uses it to check a purchase before saving a rating. If it cannot reach `orders` there, every rating write is refused `503`; if the address answers `404`, every rating is refused as not bought (`403`); see [Ratings API](api/ratings.md#refusals) and [Error codes](errors.md). `ratings` waits at most 1 s to connect and 3 s for an answer, without retrying; these limits are set in the service's own properties, not in this config map. | `orders-svc:85` |
| `DT_PAYMENTS_SERVER` | The same, for `payments`. | `payments-svc:86` |
| `DT_DYNAPAY_SERVER` | The same, for `dynapay`. | `dynapay-svc:87` |
| `DT_RATINGS_SERVER` | The same, for `ratings`. | `ratings-svc:88` |
| `DT_INGEST_SERVER` | The same, for `ingest`. | `ingest-svc:89` |
| `DT_WEB_SERVER` | The same, for the web app. | `web-svc:90` |
| `DT_SERVER_PORT` | Port every service container listens on. | `8080` |
| `VERCALL_TIMEOUT` | Seconds between the periodic calls of the helper containers in the `ingest` and `web` pods: to the versions of `ingest`, and to the web app's screens. | `240` |

### Dynatrace

| Key | Meaning | Shipped value |
|---|---|---|
| `DT_ENV_ID` | Your Dynatrace environment ID. The web app's `custom` profile also uses it. | `<tenant-id>` |
| `DT_ENV_URL` | Your Dynatrace environment URL. In the `agents` and `preinstrument` images, every service whose agent is `oneAgent` or `otelAgent` uses it when it starts. | `<tenant-url>` |
| `OTEL_JAVAAGENT_DEBUG` | Turns on the OpenTelemetry Java agent's debug logging. | `true` |

### Names and resource attributes

Each service's manifest builds its service name as `<APP_NAME>.<service>.<SVC_SUFFIX>`, for example `BookStore.Books.dev`, and passes the rest to the agents as OpenTelemetry resource attributes.

| Key | Resource attribute |
|---|---|
| `APP_NAME` | First part of every service name. Shipped as `BookStore`. |
| `SVC_SUFFIX` | Last part of every service name. Shipped as `dev`. |
| `SECURITY_CIRCLE` | `dt.security_circle` |
| `MANAGEMENT_ZONE` | `dt.management_zone` |
| `OWNER_TEAM` | `dt.owner_team` |
| `OWNER` | `dt.owner` |
| `COST_CENTER` | `dt.cost.costcenter` |
| `COST_PRODUCT` | `dt.cost.product` |
| `GIT_REPO` | `my.resource.attribute` |

Set these to your own team's values.

### Behaviour

| Key | Values | Meaning |
|---|---|---|
| `DT_BOOKSTORE_PROFILE` | `prod`, `stage` (shipped), `dev` | Spring profile of every service. See [Spring profiles](#spring-profiles). |
| `DT_ACTIVE_WEB_ENV` | `production`, `staging`, `development`, `custom` (shipped) | Which addresses the web app calls the APIs at. `production`: Docker Desktop Kubernetes with the ingress. `staging`: Docker Desktop Kubernetes without the ingress. `development`: services on the local machine, without Kubernetes. `custom`: the address in `BOOKSTORE_BASE_SRV_URL`. |
| `BOOKSTORE_BASE_SRV_URL` | A URL | With `DT_ACTIVE_WEB_ENV` set to `custom`: the external address the web app calls the APIs at, such as `http://<host>/api`. The web app then accepts requests for that host only. Required with `custom`: without it the web app does not start. |
| `DT_BANK_CHECK` | `rand` (shipped), `lambda` | How DynaPay decides whether a payment goes through. See [DynaPay API](api/dynapay.md). |
| `AWS_LAMBDA_URL` | A URL | The AWS Lambda function DynaPay calls when `DT_BANK_CHECK` is `lambda`. |

## Config map: `bookstore-agents-configmap`

File: `k8s/config_agents.yaml`. One key per service chooses the agent that service starts with:

| Key | Shipped value |
|---|---|
| `clients_agent` | `otelAgent` |
| `books_agent` | `oneAgent` |
| `carts_agent` | `otelAgent` |
| `storage_agent` | `otelAgent` |
| `orders_agent` | `oneAgent` |
| `payments_agent` | `otelAgent` |
| `dynapay_agent` | `oneAgent` |
| `ratings_agent` | `otelAgent` |
| `ingest_agent` | `oneAgent` |
| `web_agent` | `oneAgent` |

| Value | Agent |
|---|---|
| `oneAgent` | Dynatrace OneAgent. |
| `otelAgent` | The OpenTelemetry Java agent. |
| `none`, or any other value | No agent. |

The agent starts only in the `agents` and `preinstrument` images. There, a service set to `oneAgent` or `otelAgent` always tries to start it, whatever `DT_ENV_URL` and `DT_TOKEN` hold: with `-g yes`, a `oneAgent` service that can't download OneAgent exits. Without Dynatrace, use `none`. The `noagent` images ignore this setting, and the web app always runs from its `noagent` image, so `web_agent` has no effect. See [Integrations](../integrations/index.md).

## Secret: `bookstore-secret`

File: `k8s/secret.yaml`. Every value is base64-encoded.

| Key | Meaning |
|---|---|
| `DT_MYSQL_USER` | MySQL user name. |
| `DT_MYSQL_PASS` | MySQL password. |
| `DT_PG_USER` | PostgreSQL user name. |
| `DT_PG_PASS` | PostgreSQL password. |
| `DT_MONGO_USER` | Not used by any service in this version. |
| `DT_MONGO_PASS` | Not used by any service in this version. |
| `DT_TOKEN` | Dynatrace API token. See [Requirements](../get-started/requirements.md) for its scopes. |

The databases take their credentials from the same keys when they are first created. Keep both user names as shipped, and change only the passwords, before the databases are first deployed: MySQL creates no user from `DT_MYSQL_USER`, and the PostgreSQL init script makes the shipped user own the databases, so any other name leaves the services unable to connect. See [Known issues](../troubleshooting/known-issues.md).

## Spring profiles

`DT_BOOKSTORE_PROFILE` picks the Spring profile:

| Profile | Log level | Notes |
|---|---|---|
| `prod` | `ERROR` | Each service listens on port 80 unless `DT_SERVER_PORT` is set. |
| `stage` | `INFO` | Shipped in the config map. Port as for `prod`. |
| `dev` | `DEBUG` | Used when `DT_BOOKSTORE_PROFILE` is not set. Each service listens on its own local port, 8081 to 8089, unless `DT_SERVER_PORT` is set. |

Whatever the profile, `prod` included, `ratings` logs each rating it refuses for want of a paid order at `INFO` on the logger `com.dynatrace.ratings.refusals`, as `Rating refused: isbn=<ISBN> reason=<reason>`. The reason is `NOT_A_CUSTOMER`, `NO_ORDER_FOR_BOOK`, or `ORDER_NOT_COMPLETED`, and the entry never names the email address. Read the entries with `kubectl logs -n bookstore deployment/ratings`.

Every profile exposes `/actuator/health` and `/actuator/info`, with liveness and readiness probes.
