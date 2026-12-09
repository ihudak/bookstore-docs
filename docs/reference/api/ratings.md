---
title: Ratings API
description: Endpoints of the Bookstore ratings service, which stores clients' scores of books from 1 to 5 with an optional comment.
type: reference
order: 80
---

The `ratings` service stores ratings in MySQL. Every path below is on the service itself; through the ingress, prefix it with `/api/ratings`. It calls `books` and `clients`.

| Method | Path | Purpose | Body / parameters |
|---|---|---|---|
| `GET` | `/api/v1/ratings` | List all ratings. | — |
| `GET` | `/api/v1/ratings/{id}` | Get one rating. `404` if there is none with that ID. | `id` in the path |
| `GET` | `/api/v1/ratings/findByEmail` | List one client's ratings. | `email` query parameter |
| `GET` | `/api/v1/ratings/findByISBN` | List the ratings of one book. | `isbn` query parameter |
| `POST` | `/api/v1/ratings` | Create a rating. The book and the client must exist. | A [rating](../data-model.md#rating) |
| `PUT` | `/api/v1/ratings/{id}` | Replace a rating. `404` if there is none with that ID; `400` if the body's `id` differs from the path's. | `id` in the path; a rating with the same `id` |
| `DELETE` | `/api/v1/ratings/{id}` | Delete a rating. | `id` in the path |
| `DELETE` | `/api/v1/ratings/delete-all` | Delete every rating. | — |

`rating` must be a whole number from 1 to 5; anything else returns `400`.

Swagger UI describes `POST /api/v1/ratings` as not needing the client or the book to exist. It does need both.

```bash
curl -X POST http://kubernetes.docker.internal/api/ratings/api/v1/ratings \
  -H 'Content-Type: application/json' \
  -d '{"email": "pat.brown@example.com", "isbn": "9783161484100", "rating": 5, "comment": "Loved it"}'
```
