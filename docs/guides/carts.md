---
title: Manage carts
description: Record which books Bookstore clients want, and change the quantities in their carts.
type: how-to
order: 40
changelog:
  - 2026-12-10 Reworded the menu step to match the other guides.
---

Go to **Carts** in the menu. Each line is one client's wish for one book: the client's email address, the ISBN, the quantity and when it last changed. A client has one line per book.

A cart does not reserve stock and does not turn into an order by itself. Orders are placed separately; see [Place and pay for orders](orders.md).

## Add to a cart

1. Select **New Cart**.
2. Enter the client's **e-mail**, the book's **ISBN** and the **Quantity**. The client and the book must exist.
3. Select **Submit**.

If the client already has a line for that book, the quantity is added to it.

## Change a quantity

1. Select **Update** in the line's row.
2. Change the **Quantity**. The email address and the ISBN cannot be changed.
3. Select **Submit**.

## Remove carts

Select **Delete All** below the list to remove every cart line.

!!! warning "Deleting a single line"
    The **Delete** button in a line's row does not work in this version: the carts service does not accept the request it sends. To remove one line, reduce it through the API instead; see [Known issues](../troubleshooting/known-issues.md).

**Details** in a row shows the line on its own page.
