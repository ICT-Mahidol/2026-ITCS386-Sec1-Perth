# Project 2 — Testing the WooCommerce Shop (Group 8)

- **System:** http://157.85.102.236/shop/ (WooCommerce, THB, Cash on delivery only)
- **Team:** 6688013 Korawit, 6688021 Apinut, 6688030 Sarach, 6688173 Passakorn
- **Tools:** pytest (API) · manual test cases (System) · Selenium + pytest (UI) · k6 (Performance)
- **Rules:** every product, coupon, name and e-mail we create starts with `G08` and includes a timestamp; only fake data (`@example.com`, `0800000000`).


---

## 1. API Testing

### Test suite 1 — `GET /wc/store/v1/products` (list and search products)

**Input space partition**

| Characteristic | Blocks | Values in the tests |
|---|---|---|
| C1 `search` | a1 none · a2 matches our G08 product · a3 matches nothing | no field, our product's name, `G08nothing<time>` |
| C2 `per_page` | b1 below 1 · b2 1 to 100 · b3 above 100 | `0`, `5`, `101` |
| C3 sorting | c1 default · c2 price ascending | no field, `orderby=price&order=asc` |

**Approach:** Pair-Wise Coverage (PWC) → 3 × 3 = **9 tests**

| Test | C1 | C2 | C3 | Expected result |
|---|---|---|---|---|
| T1 | a1 | b1 | c1 | `400` `rest_invalid_param` |
| T2 | a1 | b2 | c2 | `200`, ≤ 5 items, prices ascending |
| T3 | a1 | b3 | c1 | `400` `rest_invalid_param` |
| T4 | a2 | b1 | c2 | `400` |
| T5 | a2 | b2 | c1 | `200`, 1 item, `id` = our product, `price = "19900"` |
| T6 | a2 | b3 | c2 | `400` |
| T7 | a3 | b1 | c1 | `400` |
| T8 | a3 | b2 | c2 | `200`, empty list `[]` |
| T9 | a3 | b3 | c2 | `400` |

### Test suite 2 — `POST /wc/store/v1/cart/add-item` (add to cart — changes data)

**Input space partition**

| Characteristic | Blocks | Values in the tests |
|---|---|---|
| C1 product | **a1 our G08 simple product (stock 50)** · a2 does not exist · a3 variable product · a4 out of stock | new G08 product, `999999999`, demo id `12`, new G08 product with stock 0 |
| C2 `quantity` | b1 negative · b2 zero · **b3 1 to stock** · b4 above stock | `-1`, `0`, `1`, `51` |
| C3 `Cart-Token` | **c1 own token from `GET /cart`** · c2 none | from the fixture, no header |

**Approach:** Base Choice Coverage (BCC), base = (a1, b3, c1) → 1 + 3 + 3 + 1 = **8 tests**, plus 1 boundary value test (quantity exactly equal to the stock, 50) → **9 tests**

| Test | Input | Expected result |
|---|---|---|
| T1 | base | `201`, 1 item, `quantity = 1`, `total_price = "19900"` |
| T2 | product does not exist | `400`, cart empty |
| T3 | variable product | `400` (variation needed), cart empty |
| T4 | out of stock | `400`, cart empty |
| T5 | quantity `-1` | `400`, cart empty |
| T6 | quantity `0` | `400`, cart empty |
| T7 | quantity `51` | `400` (not enough stock), cart empty |
| T8 | no Cart-Token | `401` `woocommerce_rest_missing_nonce` |
| T9 | quantity `50` (boundary: equal to stock) | `201`, `quantity = 50` |

### Test suite 3 — `POST /wc/v3/products` (admin creates a product — creates data)

**Input space partition**

| Characteristic | Blocks | Values in the tests |
|---|---|---|
| C1 login | **a1 group user + Shop API password** · a2 none · a3 wrong password | from environment variables, no auth, `wrong-password` |
| C2 `regular_price` | b1 negative · b2 zero · **b3 positive** · b4 not a number | `"-100"`, `"0"`, `"199"`, `"abc"` |
| C3 `stock_quantity` | c1 negative · c2 zero · **c3 positive** | `-5`, `0`, `50` |
| C4 `type` | **d1 valid** · d2 invalid | `"simple"`, `"banana"` |

**Approach:** Base Choice Coverage (BCC), base = (a1, b3, c3, d1) → 1 + 2 + 3 + 2 + 1 = **9 tests**

| Test | Input | Expected result |
|---|---|---|
| T1 | base | `201`, `price = "199"`, `stock_quantity = 50`, `stock_status = instock` |
| T2 | no login | `401`, no product created |
| T3 | wrong password | `401`, no product created |
| T4 | price `-100` | `400` (other groups' products show −100 is accepted → likely defect) |
| T5 | price `0` | `201`, `price = "0"` |
| T6 | price `abc` | `400` |
| T7 | stock `-5` | `201`, `stock_status = outofstock` |
| T8 | stock `0` | `201`, `stock_status = outofstock` |
| T9 | type `banana` | `400` `rest_invalid_param` |

---

## 2. System Testing

### ST-01

| | |
|---|---|
| **Test case ID** | ST-01 |
| **Title** | Product + coupon → customer buys with coupon → staff completes order |
| **Objective** | Check that a product and coupon made by staff can be bought, and the order status is shown to both sides |
| **Preconditions** | Staff logged in to wp-admin; customer is a guest in a private window |
| **Test data** | Product `G08 ST01 Mug` 200 THB, stock 10; coupon `G08ST01` 10 %; unusual: quantity `0`, coupon `G08WRONG` |
| **Tested by and date** | |

| Step | Action | Input data | Expected result | Actual result | Pass or fail |
|---|---|---|---|---|---|
| 1 | Staff creates the product | Name `G08 ST01 Mug`, price 200, stock 10 | Product is published | | |
| 2 | Staff creates the coupon | Code `G08ST01`, percentage discount 10 | Coupon is saved | | |
| 3 | Customer searches for the product | `G08 ST01` | Product is found | | |
| 4 | Add to cart with quantity 0 (unusual) | Quantity `0` | Not added | | |
| 5 | Add to cart | Quantity `2` | Cart total 400 THB | | |
| 6 | Apply a wrong coupon (unusual) | `G08WRONG` | "Coupon does not exist" | | |
| 7 | Apply the real coupon | `G08ST01` | Discount −40, total 360 THB | | |
| 8 | Go to checkout, press browser **Back**, return (outside normal flow) | — | Cart and coupon are kept | | |
| 9 | Place order | Fake address, Cash on delivery | Order received page with order number | | |
| 10 | Staff marks the order Completed | Status `Completed` | Status Completed; stock 10 → 8 | | |

### ST-02

| | |
|---|---|
| **Test case ID** | ST-02 |
| **Title** | Staff sets sale price and stock → customer hits stock limit → staff sees stock change |
| **Objective** | Check that sale price and stock set by staff are shown and enforced |
| **Preconditions** | Staff logged in to wp-admin; customer is a guest in a private window |
| **Test data** | Product `G08 ST02 Tee`, category Tshirts, price 500, sale 350, stock 3; unusual: quantity `4`, search `G08nothing` |
| **Tested by and date** | |

| Step | Action | Input data | Expected result | Actual result | Pass or fail |
|---|---|---|---|---|---|
| 1 | Staff creates the product | Name `G08 ST02 Tee`, category Tshirts, price 500, sale 350, stock 3 | Product is published | | |
| 2 | Customer opens the category | Tshirts | Product shows ~~500~~ 350 | | |
| 3 | Search for a product that does not exist (unusual) | `G08nothing` | "No products were found" | | |
| 4 | Add more than the stock (unusual) | Quantity `4` | Refused, stock message | | |
| 5 | Add to cart, remove it, add again (outside normal flow) | Quantity `2` | Cart total 700 THB | | |
| 6 | Place order | Fake address, Cash on delivery | Order received page with order number | | |
| 7 | Staff opens the product | — | Stock 3 → 1 | | |

### ST-03

| | |
|---|---|
| **Test case ID** | ST-03 |
| **Title** | Customer registers and orders → staff changes status → customer sees it |
| **Objective** | Check the customer account flow and that staff can see the customer and change the order status |
| **Preconditions** | Staff logged in to wp-admin; the customer e-mail has not been used before |
| **Test data** | `g08.st03.<date-time>@example.com`; unusual: e-mail `g08@@example`, wrong password |
| **Tested by and date** | |

| Step | Action | Input data | Expected result | Actual result | Pass or fail |
|---|---|---|---|---|---|
| 1 | Register with an invalid e-mail (unusual) | `g08@@example` | Error, not registered | | |
| 2 | Register with a valid e-mail | `g08.st03.<date-time>@example.com` | Account created | | |
| 3 | Log out, log in with a wrong password (unusual) | Wrong password | Error, not logged in | | |
| 4 | Log in and order one product | Correct password, fake address, Cash on delivery | Order received page with order number | | |
| 5 | Refresh the order received page (outside normal flow) | — | No second order | | |
| 6 | Staff opens Customers | — | New customer is listed | | |
| 7 | Staff changes the order status | Status `Cancelled` | Status saved | | |
| 8 | Customer opens My account → Orders | — | Order shows Cancelled | | |

### Traceability matrix

| Feature | ST-01 | ST-02 | ST-03 |
|---|---|---|---|
| Browse / categories | | ✔ | |
| Search | ✔ | ✔ | |
| Product detail | ✔ | ✔ | ✔ |
| Cart | ✔ | ✔ | ✔ |
| Coupon at cart | ✔ | | |
| Checkout (COD) | ✔ | ✔ | ✔ |
| Customer account | | | ✔ |
| Staff: products | ✔ | ✔ | |
| Staff: orders | ✔ | ✔ | ✔ |
| Staff: coupons | ✔ | | |
| Staff: customers | | | ✔ |

---

## 3. Automated UI Testing

Selenium WebDriver + pytest. One automated test per system test case, with the same steps and the same checks.

| Test | From | Checks on the page |
|---|---|---|
| UI-01 `test_coupon_purchase` | ST-01 | "Coupon does not exist", total 360 THB, order number, status Completed |
| UI-02 `test_sale_and_stock` | ST-02 | Sale price 350, "No products were found", stock message, total 700 THB |
| UI-03 `test_customer_order_status` | ST-03 | Registration error, login error, order shown as Cancelled |

---

## 4. Performance Testing

k6, Store API only. Each virtual user browses products, searches, opens a product, and adds then removes one cart item. **No orders.**

| Test | Virtual users | Duration | Thresholds |
|---|---|---|---|
| Average load | 20 | 13 min | p95 < 1 s, errors < 1 % |
| Stress | 10 → 100 in steps | ~26 min | p95 < 2 s, errors < 5 % |
| Soak | 15 | 60 min | p95 < 1 s, errors < 1 % |
| Spike | 5 → 80 in 10 s → 5 | ~8 min | p95 < 3 s, errors < 10 % |

**Why these numbers:** 1 s is the usual limit for a page to feel fast. Load is kept modest because every group shares one server. Stress and spike are allowed to be slower but must not break.
