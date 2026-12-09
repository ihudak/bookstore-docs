---
title: Payments API
description: The Bookstore payments service's one endpoint, which takes a payment for an order and forwards it to the DynaPay gateway for a decision.
type: reference
order: 60
---

The `payments` service keeps no payment records. It takes a payment from `orders` and forwards it to [DynaPay](dynapay.md). Its path is on the service itself; through the ingress, prefix it with `/api/payments`.

| Method | Path | Purpose | Body / parameters |
|---|---|---|---|
| `POST` | `/api/v1/payment` | Forward a payment to DynaPay and return DynaPay's decision. | A [payment](../data-model.md#payment): `orderId`, `amount`, `email` |

The response is the payment with `succeeded` and `message` filled in. When DynaPay declines, the call returns `403` instead; see [Error codes](../errors.md).

The path is singular: `/api/v1/payment`, not `/api/v1/payments`.

```bash
curl -X POST http://kubernetes.docker.internal/api/payments/api/v1/payment \
  -H 'Content-Type: application/json' \
  -d '{"orderId": 1, "amount": 25.00, "email": "pat.brown@example.com"}'
```
