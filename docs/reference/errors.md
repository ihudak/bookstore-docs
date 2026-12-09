---
title: Error codes
description: The HTTP status codes the Bookstore services return when they refuse a request, what causes each, and what to do about it.
type: reference
order: 60
---

A refused request returns one of the status codes below, with Spring Boot's standard error body:

```json
{"timestamp": "2026-03-03T11:25:16.000+00:00", "status": 404, "error": "Not Found", "path": "/api/v1/books/find"}
```

The body carries no reason. To find out which rule refused a request, check the request against the causes below, or read the service's log with `kubectl logs -n bookstore deployment/<service>`.

| Status | Name in the code | Causes | What to do |
|---|---|---|---|
| `400 Bad Request` | `BadRequestException` | A field breaks its rule: an ISBN that is not 13 digits, an invalid email address, a negative quantity, an order quantity below 1, a price out of range, a language that is not two letters, a rating outside 1 to 5. On `PUT /{id}`, the body's `id` differs from the path's. On `PUT /api/v1/carts`, the client has no cart line for that book. On `POST /api/v1/orders/cancel`, the client has no order for that book. | Correct the request. See [Data model](data-model.md) for each field's rules. |
| `403 Forbidden` | `PurchaseForbiddenException` | When an order is paid: the catalogue price is higher than the order's price, or storage refused to release the copies. | Place the order again at the new price, or add stock. |
| `403 Forbidden` | `PaymentException` | DynaPay declined the payment, or `payments` could not reach it. | Try paying again. If every payment fails, check `dynapay` and, with `DT_BANK_CHECK` set to `lambda`, the AWS Lambda function. |
| `404 Not Found` | `ResourceNotFoundException` | No record with that ID, email address or ISBN. When ordering or paying: the book is not vendible. | Create the record first, or make the book vendible. |
| `417 Expectation Failed` | `InsufficientResourcesException` | Storage holds fewer copies than the request needs. | Add copies with `POST /api/v1/storage/ingest-book`, or ask for fewer. |
| `422 Unprocessable Entity` | `AlreadyPaidException` | On `POST /api/v1/orders/cancel`: the order is not paid, so there is nothing to cancel. The name is misleading. | Pay the order first, or leave it. |
| `500 Internal Server Error` | — | Anything else, such as a second book with the same ISBN, a second client with the same email address, or a service the request depends on being down. | Check the request for duplicates, then check that every pod is running. |

The shared `exceptions` module also defines `ServiceBusyException` (`429 Too Many Requests`) and `TimeOutException` (`408 Request Timeout`). No service raises them in this version.
