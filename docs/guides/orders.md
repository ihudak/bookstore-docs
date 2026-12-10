---
title: Place and pay for orders
description: Place Bookstore orders, pay for them through DynaPay, cancel paid orders, and understand why an order is refused.
type: how-to
order: 50
changelog:
  - 2026-12-10 Linked paying and cancelling an order to the rule that only buyers can rate a book.
  - 2026-12-10 Reworded the menu step to match the other guides.
---

Go to **Orders** in the menu. The list shows each order's client email address, ISBN, quantity, price, whether it is **Paid**, and when it last changed.

A client has one order per book. Ordering the same book again changes the existing order.

## Place an order

1. Select **New Order**.
2. Enter the client's **e-mail**, the book's **ISBN** and the **Quantity**.
3. Select **Submit**.

The price is taken from the catalogue, and the order is saved as not paid. The order is refused if:

- the book does not exist, or is not vendible;
- the client does not exist;
- storage holds fewer copies than the quantity.

## Pay for an order

Select **Pay** in the order's row.

Paying takes the copies out of storage and sends the payment through the `payments` service to DynaPay. Then one of these happens:

| Situation | Result |
|---|---|
| The payment goes through | The order is **Paid**. |
| The book's price has risen since the order was placed | The payment is refused; the order stays not paid. |
| The book's price has fallen | The order is paid at the lower price. |
| DynaPay declines the payment | The copies go back to storage and the order stays not paid. |
| Storage no longer holds enough copies | The payment is refused. |

Paying an order that is already paid changes nothing.

A paid order is what lets the client rate the book. See [Manage ratings](ratings.md).

## Cancel a paid order

Select **Cancel** in the order's row. The copies go back to storage, and the order is marked not paid again. Only paid orders can be cancelled. After a cancellation the client can't add or change a rating of that book until the order is paid again; the existing rating stays. See [Manage ratings](ratings.md#change-a-rating).

## Change an order

1. Select **Update** in the order's row.
2. Change the **Quantity**. Storage must hold at least that many copies.
3. Select **Submit**.

## Remove orders

- Select **Delete** in an order's row to remove that order.
- Select **Delete All** below the list to remove every order.

Removing an order does not return its copies to storage. Cancel a paid order first if its copies should go back.

**Details** in an order's row shows the order on its own page.
