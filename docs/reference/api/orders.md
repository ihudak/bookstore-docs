---
title: Orders API
description: Endpoints of the Bookstore orders service, which places orders, pays for them through payments and DynaPay, and cancels paid ones.
type: reference
order: 50
---

The `orders` service stores orders in PostgreSQL. Every path below is on the service itself; through the ingress, prefix it with `/api/orders`. It calls `books`, `clients`, `storage` and `payments`. A client has one order per book: an order is identified by its client's email address and its ISBN.

| Method | Path | Purpose | Body / parameters |
|---|---|---|---|
| `GET` | `/api/v1/orders` | List all orders. | — |
| `GET` | `/api/v1/orders/{id}` | Get one order. `404` if there is none with that ID. | `id` in the path |
| `GET` | `/api/v1/orders/findByEmail` | List one client's orders. | `email` query parameter |
| `GET` | `/api/v1/orders/findByISBN` | List the orders for one book. | `isbn` query parameter |
| `POST` | `/api/v1/orders` | Place an order at the catalogue price. If the client already has an order for the book, it is replaced. With `"completed": true`, the order is also paid; the body must then carry a positive `price` before `completed`, or the call returns `400`. The catalogue price replaces it. | An [order](../data-model.md#order): `email`, `isbn`, `quantity` |
| `PUT` | `/api/v1/orders/{id}` | Replace an order. Changing `completed` from `false` to `true` pays it; from `true` to `false` returns its copies to storage. Storage must hold `quantity` copies. | `id` in the path; an order with the same `id` |
| `POST` | `/api/v1/orders/submit` | Pay for the client's order for the book, with the quantity given. If there is none, one is created from the body, which must then carry a `price` at or above the catalogue price: without one the call returns `500`, and with a lower one `403`. An order already paid is returned unchanged. | An order: `email`, `isbn`, `quantity` |
| `POST` | `/api/v1/orders/cancel` | Cancel a paid order: return `quantity` copies to storage and mark it not paid. | An order: `email`, `isbn`, `quantity` |
| `DELETE` | `/api/v1/orders/{id}` | Delete an order. A paid order's copies don't go back to storage. | `id` in the path |
| `DELETE` | `/api/v1/orders/delete-all` | Delete every order. | — |

## Paying for an order

Paying takes the copies out of `storage` and sends the amount—price times quantity—to `payments`, which forwards it to [DynaPay](dynapay.md).

| Situation | Response | Effect |
|---|---|---|
| The payment goes through | `200` with the order, `completed: true` | Copies taken out of storage. |
| The book is missing or not vendible | `404` | None. |
| The client is missing | `404` | None. |
| Storage holds fewer copies than `quantity` | `417` | None. |
| The catalogue price is higher than the order's | `403` | None; the order stays not paid. |
| The catalogue price is lower than the order's | `200` | The order is paid at the lower price. |
| DynaPay declines the payment | `403` | Copies returned to storage; the order stays not paid. |

## Cancelling

| Situation | Response |
|---|---|
| The order is paid | `200` with the order, `completed: false`; copies returned to storage. |
| The client has no order for that book | `400` |
| The order is not paid | `422` |

Cancelling doesn't send a refund to `payments` or DynaPay.

Place the order, then pay for it:

```bash
curl -X POST http://kubernetes.docker.internal/api/orders/api/v1/orders \
  -H 'Content-Type: application/json' \
  -d '{"email": "pat.brown@example.com", "isbn": "9783161484100", "quantity": 1}'

curl -X POST http://kubernetes.docker.internal/api/orders/api/v1/orders/submit \
  -H 'Content-Type: application/json' \
  -d '{"email": "pat.brown@example.com", "isbn": "9783161484100", "quantity": 1}'
```
