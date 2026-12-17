---
title: Manage books
description: Add books to the Bookstore catalogue, make them vendible, change or remove them, and see how each book is rated by the clients who bought it.
type: how-to
order: 10
changelog:
  - 2026-12-09 Added the catalogue's Rating column and the average rating shown on each book's page.
---

Go to **Books** in the menu. The list shows each book's ISBN, title, author, price, and language. The **OnVend** column shows whether the book is vendible, and the **Rating** column shows its average rating, such as *★ 4.3*, or *Not yet rated*, or *Rating unavailable* when the ratings cannot be read. The **Rating** column is read when the **Books** screen opens, so the **OnVend** buttons, **Vend All**, **Unvend All**, and **Delete** don't refresh it; open the screen again to see a new rating. See [how a book is rated](ratings.md#see-how-a-book-is-rated).

## Add a book

1. Select **New Book**.
2. Enter the **ISBN** as 13 digits, without dashes or spaces. Each ISBN can be in the catalogue only once.
3. Enter the **Title**, **Author**, **Price**, and **Language**.
4. Select **OnVend** if the book can be ordered straight away.
5. Select **Submit**.

## Make a book vendible

Only vendible books can be ordered. In the **OnVend** column, a book's button reads **Vended** or **NotVended**: select it to switch the book to the other state.

To switch the whole catalogue at once, select **Vend All** or **Unvend All** below the list.

## Change a book

1. Select **Update** in the book's row.
2. Change the fields, including **OnVend**.
3. Select **Submit**.

A price change does not affect orders already paid. An order that is not yet paid keeps the price it was placed at; if the price has risen when the order is paid, the payment is refused. See [Place and pay for orders](orders.md).

## Remove books

- Select **Delete** in a book's row to remove that book.
- Select **Delete All** below the list to remove every book in the catalogue.

Stock, carts, orders, and ratings that refer to a removed book's ISBN are not removed with it.

**Details** in a book's row shows the book on its own page, with its rating line, for example *★ 4.3 (12 ratings)*, or *Not yet rated*.
