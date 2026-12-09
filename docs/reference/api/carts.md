---
title: Carts API
description: Endpoints of the Bookstore carts service, which keeps one line per client and book with the quantity the client wants, and adds to or reduces it.
type: reference
order: 30
---

The `carts` service stores cart lines in MySQL. Every path below is on the service itself; through the ingress, prefix it with `/api/carts`. A line is identified by its client's email address and its ISBN: a client has one line per book.

| Method | Path | Purpose | Body / parameters |
|---|---|---|---|
| `GET` | `/api/v1/carts` | List all cart lines. | — |
| `GET` | `/api/v1/carts/{id}` | Get one line. `404` if there is none with that ID. | `id` in the path |
| `GET` | `/api/v1/carts/findByEmail` | List one client's lines. The client must exist. | `email` query parameter |
| `GET` | `/api/v1/carts/findByISBN` | List the lines for one book. The book must exist. | `isbn` query parameter |
| `POST` | `/api/v1/carts` | Add to a cart: create the line, or add `quantity` to an existing one. The client and the book must exist. | A [cart line](../data-model.md#cart) |
| `PUT` | `/api/v1/carts` | Set the quantity of an existing line. `400` if the client has no line for that book. | A cart line: `email`, `isbn` and the new `quantity` |
| `DELETE` | `/api/v1/carts` | Reduce a line by `quantity`, or remove it when `quantity` is at least the line's quantity. | A cart line: `email`, `isbn`, `quantity`, and the line's `id` to remove it |
| `DELETE` | `/api/v1/carts/delete-all` | Delete every line. | — |

The service has no `DELETE /api/v1/carts/{id}`. To remove a line, send `DELETE /api/v1/carts` with the line's `id`, `email`, `isbn` and its full `quantity`: without the `id`, the call returns `200` but the line stays. See [Known issues](../../troubleshooting/known-issues.md).

A quantity can't be negative.

```bash
curl -X POST http://kubernetes.docker.internal/api/carts/api/v1/carts \
  -H 'Content-Type: application/json' \
  -d '{"email": "pat.brown@example.com", "isbn": "9783161484100", "quantity": 2}'
```
