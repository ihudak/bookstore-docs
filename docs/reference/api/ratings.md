---
title: Ratings API
description: Endpoints of the Bookstore ratings service, which stores buyers' ratings of books from 1 to 5, one per client and book, and answers each book's average.
type: reference
order: 80
changelog:
  - 2026-12-09 Described buyers-only rating, one rating per client and book, the new rating summary endpoints and refusal reasons, and removed the delete-all request.
---

The `ratings` service stores ratings in MySQL. Every path below is on the service itself; through the ingress, prefix it with `/api/ratings`. It calls `orders`: before it saves a new or changed rating, it calls `GET /api/v1/orders/findByEmail` with the email address exactly as sent, and saves the rating only when the answer holds an order for that ISBN with `completed` set to `true`, which is a paid order. See [Orders API](orders.md). A client has one rating per book.

| Method | Path | Purpose | Body / parameters |
|---|---|---|---|
| `GET` | `/api/v1/ratings` | List all ratings. | — |
| `GET` | `/api/v1/ratings/{id}` | Get one rating. `404` if there is none with that ID. | `id` in the path |
| `GET` | `/api/v1/ratings/findByEmail` | List one client's ratings. | `email` query parameter |
| `GET` | `/api/v1/ratings/findByISBN` | List the ratings of one book. | `isbn` query parameter |
| `GET` | `/api/v1/ratings/summary` | Get one book's [rating summary](../data-model.md#rating-summary): its number of ratings and their average. `400` if `isbn` is missing or blank. | `isbn` query parameter |
| `GET` | `/api/v1/ratings/summaries` | List the rating summary of every book that has at least one rating. | — |
| `POST` | `/api/v1/ratings` | Create a rating, or change the client's existing rating of the book. Answers `200` with the saved rating. | A [rating](../data-model.md#rating): `email`, `isbn`, `rating`, and an optional `comment` |
| `PUT` | `/api/v1/ratings/{id}` | Change a rating's `rating` and `comment` only. The body's `id` must equal the path's. `email` and `isbn` may be left out, or must equal the stored rating's, `email` compared ignoring letter case. `404` if there is none with that ID. | `id` in the path; a rating with the same `id` |
| `DELETE` | `/api/v1/ratings/{id}` | Delete a rating. Answers `200` with an empty body, also for an ID that holds no rating. | `id` in the path |

`DELETE /api/v1/ratings/{id}` is how operators remove a rating, for example for a client's erasure request or to clean up fraudulent ratings. Like every Bookstore API, it needs no authentication; see [API reference](index.md).

Rate a book. The email address must hold a paid order for the book:

```bash
curl -X POST http://kubernetes.docker.internal/api/ratings/api/v1/ratings \
  -H 'Content-Type: application/json' \
  -d '{"email": "pat.brown@example.com", "isbn": "9783161484100", "rating": 5, "comment": "Loved it"}'
```

Read the book's rating summary. Quote the address, because it holds a `?`:

```bash
curl 'http://kubernetes.docker.internal/api/ratings/api/v1/ratings/summary?isbn=9783161484100'
```

```json
{"isbn": "9783161484100", "count": 1, "average": 5.0}
```

## Refusals

A refused `POST`, `PUT`, or `GET /api/v1/ratings/summary` answers with one of these, or with one of the other `400` refusals named below the table.

| Situation | Response | Effect |
|---|---|---|
| `rating` is not a JSON integer from 1 to 5; `4.0`, `"4"`, and `3.5` are refused too | `400`, `message` "Invalid rating. Must be a whole number from 1 to 5." | Nothing saved. |
| `email` is not a valid email address, or is missing on `POST` | `400`, `message` "Invalid email address" | Nothing saved. |
| `isbn` is not 13 digits, or is missing on `POST`. An ISBN may be sent as a string or as a 13-digit number. | `400`, `message` "ISBN must be a 13-digits value" | Nothing saved. |
| On `PUT`: `email` or `isbn` differs from the stored rating's | `400`, `message` "A rating's e-mail and ISBN cannot be changed." | The rating stays as it was. |
| On `PUT`: the body's `id` is missing or differs from the path's | `400`, `message` "bad rating id" | The rating stays as it was. |
| On `PUT`: no rating has that ID | `404` | Nothing saved. |
| On `GET /summary`: `isbn` is empty or only spaces | `400`, `message` `isbn is required` | Nothing read. |
| On `GET /summary`: no `isbn` parameter | `400`, standard body with no `message` | Nothing read. |
| The email address has no paid order for the ISBN, whatever the reason | `403`, with one identical body for every reason: `message` "Only customers who have bought this book can rate it." | Nothing saved; a rating being changed stays as it was. |
| `orders` could not answer: no connection within 1 s, no answer within 3 s, an error answer other than `404`, or an answer that cannot be read | `503`, `message` "Service Unavailable" | Nothing saved. Check `DT_ORDERS_SERVER`; see [Databases and addresses](../configuration.md#databases-and-addresses). When `orders` answers `404`, `ratings` refuses the rating with `403`, as not bought. |

The `400` and `404` checks run before `orders` is called. Only the refusals above that show a `message` carry one in the error body; see [Error codes](../errors.md). A `400` the table does not list, such as one for a body that is not valid JSON, keeps the standard body, as do the `404` and every other error.

## Changes, comments, and summaries

- A change, by `PUT` or by a `POST` for a client and book that already have a rating, keeps `createdAt` and sets `updatedAt`.
- On a change, an empty, absent, or spaces-only `comment` keeps the stored comment; any other `comment` replaces it.
- `comment` is stored, but no response carries it.
- A rating keeps counting in its book's summary after its order is cancelled.
- A summary is `{isbn, count, average}`. `average` is rounded half up to one decimal place from the exact quotient, so 4.25 gives 4.3, and it is `null` when `count` is `0`. `/summaries` lists rated ISBNs only, sorted by ISBN.

## What callers must change

Callers written for earlier versions of the `ratings` service must allow for these changes:

- The service no longer checks that the client and the book exist. It needs a paid order for the book instead.
- `DELETE /api/v1/ratings/delete-all` is gone: it answers `400` and removes nothing. Remove ratings one at a time with `DELETE /api/v1/ratings/{id}`.
- A `POST` for a client and book that already have a rating changes that rating, instead of adding a second one.
- Responses no longer include `comment`.
- Most refusals of `POST`, `PUT`, and `GET /api/v1/ratings/summary` now carry their reason in `message`; the [Refusals](#refusals) table shows which.
