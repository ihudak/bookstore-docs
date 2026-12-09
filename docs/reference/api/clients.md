---
title: Clients API
description: Endpoints of the Bookstore clients service, which stores the shop's clients and answers whether a client with a given email address exists.
type: reference
order: 10
---

The `clients` service stores clients in MySQL. Every path below is on the service itself; through the ingress, prefix it with `/api/clients`. Other services call `GET /api/v1/clients/find` to check that a client exists.

| Method | Path | Purpose | Body / parameters |
|---|---|---|---|
| `GET` | `/api/v1/clients` | List all clients. | — |
| `GET` | `/api/v1/clients/{id}` | Get one client. `404` if there is none with that ID. | `id` in the path |
| `GET` | `/api/v1/clients/find` | Find a client by email address. `404` if there is none. | `email` query parameter |
| `POST` | `/api/v1/clients` | Create a client. | A [client](../data-model.md#client) |
| `PUT` | `/api/v1/clients/{id}` | Replace a client. `404` if there is none with that ID; `400` if the body's `id` differs from the path's. | `id` in the path; a client with the same `id` |
| `DELETE` | `/api/v1/clients/{id}` | Delete a client. | `id` in the path |
| `DELETE` | `/api/v1/clients/delete-all` | Delete every client. | — |

An email address must be valid and unique. Deleting a client leaves their carts, orders and ratings in place.

```bash
curl -X POST http://kubernetes.docker.internal/api/clients/api/v1/clients \
  -H 'Content-Type: application/json' \
  -d '{"firstName": "Pat", "lastName": "Brown", "email": "pat.brown@example.com"}'
```
