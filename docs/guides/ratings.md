---
title: Manage ratings
description: Record ratings of books from Bookstore clients who bought them, in whole stars from 1 to 5, change them, and see each book's average rating.
type: how-to
order: 60
changelog:
  - 2026-12-09 Explained that only clients with a paid order for a book can rate it, described the star choice and each book's average rating, and removed the Delete actions.
---

Go to **Ratings** in the menu. The list shows each rating's client email address, ISBN, stars, and when it last changed, in the **email**, **ISBN**, **Ratings**, and **LastUpdated** columns. Each row has **Update** and **Details**, and **New Rating** is below the list. The list shows no comment, and it has no **Delete** or **Delete All**.

**Details** in a row shows the rating on its own page: its ISBN, email address, stars, **Updated At**, and **Created At**, with no comment.

A client can rate a book only while the client has a paid order for it: an order that shows as **Paid** on the **Orders** screen. A cancelled order is no longer paid, so it doesn't count. See [Pay for an order](orders.md#pay-for-an-order) and [Cancel a paid order](orders.md#cancel-a-paid-order). Each client has one rating per book, in whole stars from 1 to 5.

Bookstore has no sign-in, so the rule is checked against the email address entered on the form. Enter it exactly as it is on the client's order.

## Add a rating

1. Select **New Rating**. The **Create Rating** form opens.
2. Enter the client's **e-mail** and the book's **ISBN**.
3. Under **Rating**, select from 1 to 5 stars. No star is selected when the form opens.
4. Optionally, enter a **Comment**. The field carries two notes: *Only Quillmark sees your comment. It is not shown to other shoppers.* and *Leave this empty to keep any comment you gave before.* A comment is kept for the shop's operators: no screen shows it, and no API response returns it.
5. Select **Submit**. It stays unavailable until the **e-mail** and the **ISBN** each hold a character other than a space and a star is selected.

When the rating is saved, the Ratings list opens. If the client has already rated the book, **Submit** changes that rating instead of adding a second one, under the same rules as [Change a rating](#change-a-rating). If nothing is saved, the form shows why; see [Messages when a rating is not saved](#messages-when-a-rating-is-not-saved).

## Change a rating

1. Select **Update** in the rating's row. The **Update Rating** form shows the **e-mail** and the **ISBN**, which cannot be changed, with the rating's current stars selected. The **Comment** field opens empty, even when the rating holds a comment.
2. Select the stars. To replace the stored comment, enter a new one; to keep it, leave the field empty.
3. Select **Submit**. When the change is saved, the Ratings list opens.

A change also needs a paid order for the book at the moment it is made. After the client's order is cancelled, the rating stays and keeps counting in the book's average, but the client can't change it until the order is paid again. Until then, a change is refused with *Only customers who have bought this book can rate it.*

If the rating was removed, the form shows *This rating no longer exists.* in place of its fields. If the rating cannot be loaded, it shows *We can't load this rating right now. Please try again in a few minutes.*

## Messages when a rating is not saved

When a rating is not saved, the **Create Rating** and **Update Rating** forms show one of these messages below **Submit**, and stay open with what was entered.

| Situation | Message |
|---|---|
| The client has no paid order for the book, whatever the reason: an email address Bookstore doesn't know, no order for the book, an order that is not paid or was cancelled, or an ISBN no book has | *Only customers who have bought this book can rate it.* |
| A value is invalid | The ratings service's reason, as given, for example *Invalid email address*, *ISBN must be a 13-digits value*, or *Invalid rating. Must be a whole number from 1 to 5.* |
| Bookstore cannot check the purchase | *We can't check your purchase right now. Nothing was saved. Please try again in a few minutes.* |
| On **Update Rating** only: the rating was removed after the form opened | *This rating no longer exists. Nothing was saved.* |
| Any other failure, or no answer | *We can't save your rating right now. Please try again in a few minutes.* |

## See how a book is rated

A book's own page, opened with **Details** in the **Books** list, shows a rating line below the book's details: its average rating and the number of ratings, for example *★ 4.3 (12 ratings)*, or *(1 rating)* for a single rating. A book with no ratings shows *Not yet rated*, with no count. *Rating unavailable* means the ratings cannot be read; the book's other details still show.

The **Books** list has a **Rating** column after **OnVend**. It shows the average alone, such as *★ 4.3*, or *Not yet rated*. When the ratings cannot be read, it shows *Rating unavailable* in every row.

The average is rounded half up to one decimal place, so an average of 4.25 shows as 4.3, and both screens show the same figure. A new, changed, or removed rating shows the next time the screen is opened. The **Books** list reads the ratings once each time it opens, so the **OnVend** buttons, **Vend All**, **Unvend All**, and **Delete** don't update the column. See [Manage books](books.md).

## Remove a rating

The web app offers no **Delete** or **Delete All** for ratings. Operators remove a rating through the ratings API, for example for a client's erasure request or to clean up fraudulent ratings:

- To remove one rating, send `DELETE /api/v1/ratings/{id}` with its ID.
- To remove every rating of one client, list them with `GET /api/v1/ratings/findByEmail`, then remove each one by its ID.

No request removes every rating at once. See [Ratings API](../reference/api/ratings.md).
