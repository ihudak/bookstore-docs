---
title: Error codes
description: The HTTP status codes the Bookstore services return when they refuse a request, what causes each, and what to do about it.
type: reference
order: 60
changelog:
  - "2026-12-09 Listed the ratings service's refusals: 403 for a client with no paid order for the book, 503 when the purchase check is unavailable, and the reason in the error body."
---

A refused request returns one of the status codes below, with Spring Boot's standard error body:

```json
{"timestamp": "2026-03-03T11:25:16.000+00:00", "status": 404, "error": "Not Found", "path": "/api/v1/books/find"}
```

The body carries no reason, with one exception: when the `ratings` service refuses `POST /api/v1/ratings`, `PUT /api/v1/ratings/{id}`, or `GET /api/v1/ratings/summary` with a `400` that names a reason, a `403`, or a `503`, the body carries the reason in `message`:

```json
{"timestamp": "2026-03-03T11:25:16.000+00:00", "status": 403, "error": "Forbidden", "message": "Only customers who have bought this book can rate it.", "path": "/api/v1/ratings"}
```

Any other `400` on these requests, such as one for a missing `isbn` parameter or a body that is not valid JSON, keeps the standard body, and so does every other error. [Ratings API](api/ratings.md#refusals) lists each ratings refusal with its `message`. To find out which rule refused a request, check the request against the causes below, or read the service's log with `kubectl logs -n bookstore deployment/<service>`.

| Status | Name in the code | Causes | What to do |
|---|---|---|---|
| `400 Bad Request` | `BadRequestException` | A field breaks its rule: an ISBN that is not 13 digits, an invalid email address, a negative quantity, an order quantity below 1, a price out of range, a language that is not two letters, a rating that is not a whole number from 1 to 5. On `PUT /{id}`, the body's `id` differs from the path's. On `PUT /api/v1/carts`, the client has no cart line for that book. On `POST /api/v1/orders/cancel`, the client has no order for that book. On `PUT /api/v1/ratings/{id}`, the body's `id` is missing or differs from the path's, or its `email` or `isbn` differs from the stored rating's. On `GET /api/v1/ratings/summary`, `isbn` is empty or only spaces. | Correct the request. See [Data model](data-model.md) for each field's rules, and [Rating](data-model.md#rating) for a rating's. |
| `403 Forbidden` | `PurchaseForbiddenException` | When an order is paid: the catalogue price is higher than the order's price, or storage refused to release the copies. | Place the order again at the new price, or add stock. |
| `403 Forbidden` | `PurchaseForbiddenException` | On `POST /api/v1/ratings` or `PUT /api/v1/ratings/{id}`: the email address has no paid order for the book. | Rate with the email address of a client who has a paid order for the book; see [Pay for an order](../guides/orders.md#pay-for-an-order). |
| `403 Forbidden` | `PaymentException` | DynaPay declined the payment, or `payments` could not reach it. | Try paying again. If every payment fails, check `dynapay` and, with `DT_BANK_CHECK` set to `lambda`, the AWS Lambda function. |
| `404 Not Found` | `ResourceNotFoundException` | No record with that ID, email address, or ISBN. When ordering or paying: the book is not vendible. | Create the record first, or make the book vendible. |
| `417 Expectation Failed` | `InsufficientResourcesException` | Storage holds fewer copies than the request needs. | Add copies with `POST /api/v1/storage/ingest-book`, or ask for fewer. |
| `422 Unprocessable Entity` | `AlreadyPaidException` | On `POST /api/v1/orders/cancel`: the order is not paid, so there is nothing to cancel. The name is misleading. | Pay the order first, or leave it. |
| `500 Internal Server Error` | — | Anything else, such as a second book with the same ISBN, a second client with the same email address, or a service the request depends on being down. A rating write answers `503` instead when `orders` is down. | Check the request for duplicates, then check that every pod is running. |
| `503 Service Unavailable` | `OrdersUnavailableException` | On `POST /api/v1/ratings` or `PUT /api/v1/ratings/{id}`: `ratings` could not check the purchase with `orders`, because of no connection within 1 s, no answer within 3 s, an error answer other than `404`, or an answer it cannot read. When `orders` answers `404`, `ratings` refuses the rating with `403` instead, as not bought. Nothing is saved. | Check that the `orders` pod runs and that `DT_ORDERS_SERVER` is right (see [Databases and addresses](configuration.md#databases-and-addresses)), then try again. |

Spring itself, not `BadRequestException`, refuses some requests with `400` and the standard body: a required query parameter that is missing, such as `isbn` on `GET /api/v1/ratings/summary`; a body that is not valid JSON; and a path ID that is not a number, such as `DELETE /api/v1/ratings/delete-all`, a request that was removed.

The shared `exceptions` module also defines `ServiceBusyException` (`429 Too Many Requests`) and `TimeOutException` (`408 Request Timeout`). No service raises them in this version.
