---
title: DynaPay API
description: The DynaPay service's one endpoint, the simulated payment gateway that approves or declines Bookstore payments, optionally by asking an AWS Lambda function.
type: reference
order: 70
---

DynaPay is the simulated payment gateway. It keeps no payment records, and only `payments` calls it. Its path is on the service itself; through the ingress, prefix it with `/api/dynapay`.

| Method | Path | Purpose | Body / parameters |
|---|---|---|---|
| `POST` | `/api/v1/dynapay` | Approve or decline a payment. | A [payment](../data-model.md#payment): `orderId`, `amount`, `email` |

The call always returns `200`. The answer is in the body: `succeeded` is `true` with the message `Payment succeeded`, or `false` with `Payment failed`.

## How DynaPay decides

The config map key `DT_BANK_CHECK` chooses how:

| `DT_BANK_CHECK` | Decision |
|---|---|
| `rand` (default) | DynaPay decides itself whether each payment goes through. |
| `lambda` | DynaPay sends `{"used_bank": "<bank name>"}`, with a bank name picked from a fixed list, to the AWS Lambda function at `AWS_LAMBDA_URL`. A `200 OK` answer approves the payment; any other successful status declines it. If the function can't be reached or answers with an error, DynaPay decides itself, as with `rand`. |

See [Configuration](../configuration.md) and [Integrations](../../integrations/index.md).
