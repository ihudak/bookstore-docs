---
title: Storage API
description: Endpoints of the Bookstore storage service, which keeps how many copies of each book are on hand and adds or takes out copies.
type: reference
order: 40
---

The `storage` service stores one stock line per ISBN in PostgreSQL. Every path below is on the service itself; through the ingress, prefix it with `/api/storage`. The `orders` service calls it to take copies out when an order is paid and to put them back when one is cancelled.

| Method | Path | Purpose | Body / parameters |
|---|---|---|---|
| `GET` | `/api/v1/storage` | List all stock lines. | — |
| `GET` | `/api/v1/storage/{id}` | Get one line. `404` if there is none with that ID. | `id` in the path |
| `GET` | `/api/v1/storage/findByISBN` | Get the line for one book. The book must exist. | `isbn` query parameter |
| `POST` | `/api/v1/storage` | Same as `POST /api/v1/storage/ingest-book`. | A [stock line](../data-model.md#storage) |
| `POST` | `/api/v1/storage/ingest-book` | Add copies: create the line, or add `quantity` to an existing one. The book must exist. | A stock line: `isbn` and `quantity` |
| `POST` | `/api/v1/storage/sell-book` | Take `quantity` copies out. `417` if the line holds fewer. | A stock line: `isbn` and `quantity` |
| `PUT` | `/api/v1/storage/{id}` | Replace a line, setting its quantity. The book must exist; `404` if there is no line with that ID or the body's `id` differs. | `id` in the path; a stock line with the same `id` |
| `DELETE` | `/api/v1/storage/{id}` | Delete a line. | `id` in the path |
| `DELETE` | `/api/v1/storage/delete-all` | Delete every line. | — |

An ISBN has one line at most. A quantity can't be negative; taking out every copy leaves the line with `0`.

Swagger UI shows no descriptions for this service's endpoints.

```bash
curl -X POST http://kubernetes.docker.internal/api/storage/api/v1/storage/ingest-book \
  -H 'Content-Type: application/json' \
  -d '{"isbn": "9783161484100", "quantity": 10}'
```
