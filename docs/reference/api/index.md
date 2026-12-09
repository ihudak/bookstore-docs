---
title: API reference
description: How to call the Bookstore REST APIs—addresses, ports, the version and health endpoints, and Swagger UI.
type: reference
order: 10
---

Every Bookstore service is a Spring Boot application with a JSON REST API under `/api/v1/`. The pages in this section list each service's endpoints:

| Service | Resource path | Kubernetes service and port | Local port |
|---|---|---|---|
| [`clients`](clients.md) | `/api/v1/clients` | `clients-svc:81` | 8081 |
| [`books`](books.md) | `/api/v1/books` | `books-svc:82` | 8082 |
| [`carts`](carts.md) | `/api/v1/carts` | `carts-svc:83` | 8083 |
| [`storage`](storage.md) | `/api/v1/storage` | `storage-svc:84` | 8084 |
| [`orders`](orders.md) | `/api/v1/orders` | `orders-svc:85` | 8085 |
| [`payments`](payments.md) | `/api/v1/payment` | `payments-svc:86` | 8086 |
| [`dynapay`](dynapay.md) | `/api/v1/dynapay` | `dynapay-svc:87` | 8087 |
| [`ratings`](ratings.md) | `/api/v1/ratings` | `ratings-svc:88` | 8088 |
| [`ingest`](ingest.md) | `/api/v1/ingest`, `/api/v1/settings` | `ingest-svc:89` | 8089 |

Inside the cluster, every service container listens on port 8080, set by `DT_SERVER_PORT` in the config map. The local ports are the ones each service listens on under the `dev` Spring profile when `DT_SERVER_PORT` is not set, which is how the services run side by side on one machine without Kubernetes.

## Calling a service through the ingress

The ingress forwards `http://<host>/api/<service>/<path>` to `<path>` on that service. Prefix every path on these pages with `/api/<service>`:

```bash
curl http://kubernetes.docker.internal/api/books/api/v1/books
curl -X POST http://kubernetes.docker.internal/api/books/api/v1/books/vend-all
```

`payments` and `dynapay` are reached the same way, as `/api/payments/` and `/api/dynapay/`.

## Requests and responses

- Bodies are JSON. Send `Content-Type: application/json`.
- An ISBN is 13 digits without dashes or spaces; an email address must be valid. Invalid values are refused with `400 Bad Request`.
- A successful call returns `200 OK` with the resulting object, a list, or no body. Errors return the status codes in [Errors](../errors.md).
- The APIs need no authentication.

## Endpoints every service has

| Method | Path | Returns |
|---|---|---|
| `GET` | `/api/v1/version` | The service's [version](../data-model.md#version): version number, image version, build date, status, message and agent. On `ingest`, a list with the versions of all services. |
| `GET` | `/actuator/health` | Spring Boot health, with liveness and readiness probes. |
| `GET` | `/actuator/info` | Spring Boot application information. |

## Swagger UI

Every service describes its own API with OpenAPI and serves Swagger UI at `/swagger-ui/index.html` and the OpenAPI document at `/v3/api-docs`. Open them on the service's own address—for example after `kubectl port-forward -n bookstore svc/books-svc 8082:82`, at `http://localhost:8082/swagger-ui/index.html`.
