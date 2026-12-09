---
title: Known issues
description: Defects in the current Bookstore version—in the web app, the APIs and the load generator—with a workaround for each where one exists.
type: reference
order: 30
---

These issues are open in Bookstore v1.9.0.

## Deleting a single cart line fails

**Where:** **Carts** screen, **Delete** button.

**What happens:** the line stays. The button sends `DELETE /api/v1/carts/{id}`, which the `carts` service doesn't have.

**Workaround:** remove the line through the API, giving its `id` and its full quantity:

```bash
curl -X DELETE http://kubernetes.docker.internal/api/carts/api/v1/carts \
  -H 'Content-Type: application/json' \
  -d '{"id": 12, "email": "pat.brown@example.com", "isbn": "9783161484100", "quantity": 2}'
```

Without the `id`, the call returns `200` but removes nothing. **Delete All** works.

## Cancelling generated orders pays them instead

**Where:** `POST /api/v1/ingest/orders/cancel`.

**What happens:** it does the same as `POST /api/v1/ingest/orders/submit`: it pays orders the generator placed, and cancels none.

**Workaround:** cancel orders through `POST /api/v1/orders/cancel`, or with **Cancel** on the **Orders** screen.

## Swagger UI describes creating a rating wrongly

**Where:** Swagger UI of the `ratings` service, `POST /api/v1/ratings`.

**What happens:** the description says the client and the book need not exist. They must both exist, or the rating is refused.

## Cancelling an unpaid order returns a misleading code

**Where:** `POST /api/v1/orders/cancel`.

**What happens:** cancelling an order that isn't paid returns `422 Unprocessable Entity`, raised as `AlreadyPaidException`, although the order is not paid.

## The rating update screen says "Create Rating"

**Where:** **Ratings** screen, **Update**.

**What happens:** the screen's heading reads **Create Rating**, although it changes the existing rating.

## A different database user name breaks the databases

**Where:** `DT_MYSQL_USER` and `DT_PG_USER` in `secret.yaml`.

**What happens:**

- MySQL creates no user from `DT_MYSQL_USER`. With any other name, the five MySQL services can't connect.
- The PostgreSQL image's init script makes the user name shipped in `secret.yaml` own the service databases. With any other `DT_PG_USER`, a new PostgreSQL fails its init and doesn't start.

**Workaround:** keep both shipped user names, and change only `DT_MYSQL_PASS` and `DT_PG_PASS`.

## Duplicates return a server error

**Where:** creating a book with an ISBN already in the catalogue, or a client with an email address already registered.

**What happens:** the request is refused with `500 Internal Server Error` rather than a `400`.
