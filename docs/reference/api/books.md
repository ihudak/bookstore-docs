---
title: Books API
description: Endpoints of the Bookstore books service, which stores the catalogue, looks books up by ISBN and switches them between vendible and not vendible.
type: reference
order: 20
---

The `books` service stores the catalogue in PostgreSQL. Every path below is on the service itself; through the ingress, prefix it with `/api/books`. Other services call `GET /api/v1/books/find` to check that a book exists and is vendible.

| Method | Path | Purpose | Body / parameters |
|---|---|---|---|
| `GET` | `/api/v1/books` | List all books. | — |
| `GET` | `/api/v1/books/{id}` | Get one book. `404` if there is none with that ID. | `id` in the path |
| `GET` | `/api/v1/books/find` | Find a book by ISBN. `404` if there is none. | `isbn` query parameter |
| `POST` | `/api/v1/books` | Create a book. | A [book](../data-model.md#book) |
| `PUT` | `/api/v1/books/{id}` | Replace a book. `404` if there is none with that ID; `400` if the body's `id` differs from the path's. | `id` in the path; a book with the same `id` |
| `DELETE` | `/api/v1/books/{id}` | Delete a book. | `id` in the path |
| `DELETE` | `/api/v1/books/delete-all` | Delete every book. | — |
| `POST` | `/api/v1/books/vend` | Switch one book between vendible and not vendible, and return it. `404` if there is none with that ISBN. | `isbn` query parameter |
| `POST` | `/api/v1/books/vend-all` | Make every book vendible. | — |
| `DELETE` | `/api/v1/books/vend-all` | Make every book not vendible. | — |

A book is vendible when its `published` field is `true`. The ISBN must be 13 digits and unique, the price more than 0 and less than 1,000,000, and the language a two-letter code.

```bash
curl -X POST http://kubernetes.docker.internal/api/books/api/v1/books \
  -H 'Content-Type: application/json' \
  -d '{"isbn": "9783161484100", "title": "A Sample Book", "author": "A. Writer",
       "language": "en", "price": 12.50, "published": true}'
```
