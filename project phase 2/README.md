# Project 2 — Testing the WooCommerce Shop (Group 8)

- **System:** http://157.85.102.236/shop/ (WooCommerce, THB, Cash on delivery only)
- **Team:** 6688013 Korawit Chantavilaiying, 6688021 Apinut Cotivongsa, 6688030 Sarach Islam, 6688173 Passakorn Piboonmahachotikul
- **Tools:** pytest (API) · manual test cases (System) · Robot Framework + SeleniumLibrary (UI) · k6 (Performance)
- **Rules:** every product, coupon and name we create starts with `G08` and includes a run id (date-time + short random suffix); only fake data (`@example.com`, `0800000000`); we only change or delete records that our own tests created.
- **Scope:** we test only features whose behaviour is documented in the shop's API guide or the project description.

---

## 1. API Testing

| API | Base URL | Login | Prices |
|---|---|---|---|
| Store API (shopper) | `http://157.85.102.236/shop/wp-json/wc/store/v1` | none (cart calls use a Cart-Token) | smallest unit: `"19900"` = 199.00 THB |
| Admin REST API (staff) | `http://157.85.102.236/shop/wp-json/wc/v3` | group username + Shop API password | decimal string: `"199"` = 199 THB |

### Course API guide

The API test tables use *WooCommerce Shop: API Guide*, provided in ITCS386 MyCourses. References to the guide point to §4.1 (*Cart-Token*), §4.2 (*Products*), §4.3 (*Cart*), or §6 (*Status codes*).

Section 6 gives the general HTTP status expectations. Successful requests return `200` or `201`, rejected inputs return `400`, and authorization failures can return `401` or `403`. The tests also check important response fields, including specific error codes returned by the course shop, and verify cart or product state where applicable.

### Run all API tests

From the repository root, open the API folder in PowerShell and install the dependencies once:

```powershell
Set-Location -LiteralPath '.\project phase 2\API testing'
python -m pip install -r requirements.txt
```

Set `SHOP_USER` and `SHOP_API_PASSWORD` in that terminal using your group's account and **Shop API password**. The staff browser password is a different credential.

```powershell
$env:SHOP_USER = 'itcs386-g08'
$shopApiSecret = Read-Host 'Shop API password' -AsSecureString
$env:SHOP_API_PASSWORD = [System.Net.NetworkCredential]::new('', $shopApiSecret).Password
```

Run all three suites with the first command. The second saves that same output as UTF-8.

```powershell
python -m pytest --color=no --tb=short 2>&1 | Tee-Object -Variable apiTestOutput
Set-Content -LiteralPath '.\api-test-results.txt' -Value $apiTestOutput -Encoding utf8
```

On 22 November 2026, all **30 API cases passed in 13.68 seconds**. [Full pytest output](API%20testing/api-test-results.txt), [API run analysis](API%20testing/RESULTS.md).

### Test suite 1 — `GET {Store API}/products` (list and search products)

**Fixture:** tests that need known products create and track their own G08 products through the Admin API. T2, T11 and T12 each create two products and use `include` to restrict the response to those IDs.

**Input space partition**

| Characteristic | Blocks | Values in the tests |
|---|---|---|
| C1 `search` | a1 none · a2 matches our G08 product · a3 matches nothing | no field, the unique marker, `G08nothing<run-id>` |
| C2 `per_page` | b1 below 1 · b2 1 to 100 · b3 above 100 | `0`, `5`, `101` |
| C3 sorting | c1 default · c2 product ID descending | no field, `orderby=id&order=desc` |

**Approach:** Pair-Wise Coverage (PWC). C1 and C2 have 3 blocks each, so at least 3 × 3 = **9 tests**; C3 is spread so every C1–C3 and C2–C3 pair also appears.

| Test | C1 search | C2 per_page | C3 sorting | Expected result |
|---|---|---|---|---|
| T1 | none | `0` | default | `400` `rest_invalid_param` |
| T2 | none | `5` | ID desc | `200`, exactly the two test product IDs in descending order |
| T3 | none | `101` | default | `400` `rest_invalid_param` |
| T4 | our product | `0` | ID desc | `400` `rest_invalid_param` |
| T5 | our product | `5` | default | `200`, exactly 1 item, `id` = our product, `prices.price = "19900"` |
| T6 | our product | `101` | ID desc | `400` `rest_invalid_param` |
| T7 | nothing | `0` | default | `400` `rest_invalid_param` |
| T8 | nothing | `5` | ID desc | `200`, empty list `[]` |
| T9 | nothing | `101` | ID desc | `400` `rest_invalid_param` |

T2 uses `include` to limit the response to its two test products. Price sorting is checked in T10 with products the test creates, because sorting the whole catalog by price returned prices out of order ([defect report](API%20testing/RESULTS.md#suite-1-original-t2-incorrect-price-order)).

T1, T3, T4, T6, T7 and T9 check page-size validation; they do not prove search or sorting works. Extra tests check those directly:

| Test | Input | Expected result |
|---|---|---|
| T10 | 3 G08 products priced 300, 100, 200 THB sharing one marker; search the marker, `orderby=price&order=asc` | `200`, exactly 3 items, prices `10000`, `20000`, `30000` in that order |
| T11 | `per_page=1` with two owned product IDs (lower boundary) | `200`, exactly one of those products |
| T12 | `per_page=100` with two owned product IDs (upper boundary) | `200`, both products returned |

### Test suite 2 — `POST {Store API}/cart/add-item` (add to cart — changes data)

**Fixtures:** tests that use cart authorization get their own cart token from `GET /cart`. Where a real product is needed, the test creates its own product through the Admin API and tracks it for cleanup:

| Fixture | Settings |
|---|---|
| Base product | `G08 Cart <run-id>`, simple, published, price 199, stock management on, stock 50, backorders not allowed, not sold individually |
| Out-of-stock product | same as base, stock 0 |
| Variable product | `G08 Var <run-id>`, published, one variation (size M) |
| Missing product | id `999999999`, first confirmed absent (`GET /products/999999999` → `404`) |

**Input space partition**

| Characteristic | Blocks | Values in the tests |
|---|---|---|
| C1 product | **a1 purchasable simple product** · a2 does not exist · a3 variable product, no variation chosen · a4 out of stock | base product, `999999999`, variable product, out-of-stock product |
| C2 `quantity` | b1 negative · b2 zero · **b3 1 to stock** · b4 above stock | `-1`, `0`, `1`, `51` |
| C3 cart authorisation | **c1 own Cart-Token** · c2 no Cart-Token and no Nonce | from `GET /cart`, no header |

**Approach:** Base Choice Coverage (BCC), base = (a1, b3, c1) → 1 + 3 + 3 + 1 = **8 tests**, plus 1 boundary value test → **9 tests**

| Test | Changed from base | Expected result | [Course guide section](#course-api-guide) |
|---|---|---|---|
| T1 | — (base) | `200/201`, 1 item, `id` = base product, `quantity = 1`, `totals.total_items = "19900"` (item total, before shipping) | guide §4.3 |
| T2 | product does not exist | `400`, cart still empty | guide §6 (unknown product) |
| T3 | variable product, no variation | `400`, cart still empty | guide §4.2 (variation must be chosen) |
| T4 | out-of-stock product | `400`, cart still empty | guide §6 (out of stock) |
| T5 | quantity `-1` | `400`, cart still empty | guide §6 (bad input) |
| T6 | quantity `0` | `400`, cart still empty | guide §6 (bad input) |
| T7 | quantity `51` (stock 50) | `400`, cart still empty | guide §6 (out of stock) |
| T8 | no Cart-Token and no Nonce | `401` `woocommerce_rest_missing_nonce` | guide §4.1, §6 |
| T9 | quantity `50` (boundary: equal to stock) | `200/201`, `quantity = 50` | guide §4.3 |

"Cart still empty" is checked by reading the same cart again (`GET /cart` with the same token → `items_count = 0`).

### Test suite 3 — `POST {Admin API}/products` (staff creates a product — creates data)

**Fixture:** every request uses a unique name `G08 API <run-id>`. Any product that gets created — including one from a request we expected to be refused — is deleted afterwards by its id.

**Input space partition**

| Characteristic | Blocks | Values in the tests |
|---|---|---|
| C1 login | **a1 group user + Shop API password** · a2 none · a3 wrong password | group credentials, no auth, `wrong-password` |
| C2 `regular_price` | b1 negative · b2 zero · **b3 positive** · b4 not a number | `"-100"`, `"0"`, `"199"`, `"abc"` |
| C3 `stock_quantity` (stock management on) | c1 negative · c2 zero · **c3 positive** | `-5`, `0`, `50` |
| C4 `type` | **d1 valid** · d2 invalid | `"simple"`, `"banana"` |

**Approach:** Base Choice Coverage (BCC), base = (a1, b3, c3, d1) → 1 + 2 + 3 + 2 + 1 = **9 tests**

| Test | Changed from base | Expected result |
|---|---|---|
| T1 | — (base) | `201`, `name` as sent, `regular_price = "199"`, `stock_quantity = 50`, `stock_status = instock` |
| T2 | no login | `401`, response error code and status; a staff search finds no product with the unique test name |
| T3 | wrong password | `401`, response error code and status; a staff search finds no product with the unique test name |
| T4 | negative price `"-100"` | `201`, `name` as sent, `regular_price = "-100"` with the sign preserved |
| T5 | price `0` | `201`, `regular_price = "0"` |
| T6 | price `abc` | `201`, `regular_price = ""`, `purchasable = false` |
| T7 | stock `-5` | `201`, `stock_quantity = -5`, `stock_status = outofstock` |
| T8 | stock `0` | `201`, `stock_quantity = 0`, `stock_status = outofstock` |
| T9 | type `banana` | `400` `rest_invalid_param` (invalid field value, guide §6) |

T4 and T6 record what the shop does: a negative price is saved with its minus sign, and letters become an empty price. The API guide does not forbid either, so they are not counted as defects.

---

## 2. System Testing

The tables below are the executed test cases, with the actual result and pass or fail for every step. The screenshot for every step is in each test case's file in the [`System testing`](System%20testing) folder; the results are summarised at the end of this section.

Staff use one browser (wp-admin) and the customer uses a separate browser as a guest, so the two never share a login. `<run-id>` is the date and time of the run. Totals are item totals after discount and **before shipping**. Where the guide does not give an exact message, the expected result says "an error message" and the actual text is recorded.

### ST-01

| | |
|---|---|
| **Test case ID** | ST-01 |
| **Title** | Staff creates product + coupon → guest buys with coupon → staff completes the order |
| **Objective** | Check that a product and percentage coupon made by staff can be bought by a guest, the discount is shown to both sides, and stock is reduced once |
| **Preconditions** | Staff logged in to wp-admin as ITCS386 Group 08; customer is a guest in another browser |
| **Test data** | Product `G08 ST01 Mug 20261118-2207`, 200 THB, stock 10; coupon `G08ST0120261118-2207`, 10 %; unusual: quantity `0`, coupon `G08WRONG` |
| **Tested by and date** | Korawit Chantavilaiying, 18 November 2026, 22:07 |

| Step | Action | Input data | Expected result | Actual result | Pass or fail |
|---|---|---|---|---|---|
| 1 | Staff creates the product with stock management on | `G08 ST01 Mug 20261118-2207`, price 200, stock 10 | Product is published, stock 10 | "Product published." shown; Inventory: stock tracked, quantity 10, backorders not allowed (product id 1063) | Pass |
| 2 | Staff creates the coupon | `G08ST0120261118-2207`, percentage discount, 10 | Coupon is saved | "Coupon updated." shown; status Published; discount type Percentage discount, amount 10 (coupon id 1064) | Pass |
| 3 | Customer opens Shop and finds the product in the list | Shop page (menu → Shop) | Our product is listed with ฿200.00 | Shop listing shows `G08 ST01 Mug 20261118-2207` with ฿200.00 and an Add to cart button | Pass |
| 4 | Customer opens the product page | Click the product in the list | Name, price 200 THB, in stock | Product page shows `G08 ST01 Mug 20261118-2207`, ฿200.00, "10 in stock", quantity box (1) and Add to cart | Pass |
| 5 | Set quantity 0 and click Add to cart (unusual) | Quantity `0` | Not added (record whether the browser or the shop blocks it) | Blocked by the browser: Chrome showed its validation bubble "ค่าต้องมากกว่าหรือเท่ากับ 1" ("Value must be greater than or equal to 1") and did not submit. The cart page then said "Your cart is currently empty!" | Pass |
| 6 | Add to cart | Quantity `2` | Cart: our product, quantity 2, 2 × 200 = 400 THB | Message "2 × "G08 ST01 Mug 20261118-2207" have been added to your cart."; cart shows our mug at ฿200.00, quantity 2, line total ฿400.00, estimated total ฿400.00 (no shipping line) | Pass |
| 7 | Apply a wrong coupon (unusual) | `G08WRONG` | An error message, no discount | Error under the coupon box: Coupon "g08wrong" cannot be applied because it does not exist. No discount line; line total still ฿400.00 (the estimated total was still reloading when the screenshot was taken) | Pass |
| 8 | Apply the real coupon | `G08ST0120261118-2207` | Discount 10 % × 400 = 40 THB; 400 − 40 = 360 THB | Notice "Coupon code "G08ST0120261118-2207" has been … your cart." (partly covered by the lab badge); cart totals: Subtotal ฿400.00, Discount −฿40.00 with coupon `g08st0120261118-2207`, Estimated total ฿360.00 | Pass |
| 9 | Go to checkout, press browser **Back**, then go to checkout again (outside normal flow) | — | Cart still has our product, quantity 2, the coupon and 360 THB | After Back the browser was on `/shop/cart/`: our mug, quantity 2, Subtotal ฿400.00, Discount −฿40.00 with `g08st0120261118-2207`, Estimated total ฿360.00. Checkout opened again (`/shop/checkout/`) with the same order summary and Total ฿360.00 | Pass |
| 10 | Place the order | Email `g08.st01.20261118-2207@example.com`; First name `Load`, Last name `Test`; Country Thailand; Street `1 Test Road`; City `Bangkok`; State Bangkok; Postcode `10200`; Phone `0800000000`; payment Cash on delivery | Order received page: order number, discount 40 THB, 360 THB (record the order number) | "Order received – Thank you. Your order has been received." Order # **1067**, date November 18, 2026, Total ฿360.00, email `g08.st01.20261118-2207@example.com`, payment Cash on delivery. Order details: `G08 ST01 Mug 20261118-2207` × 2 ฿400.00, Discount −฿40.00, Total ฿360.00; billing address as entered | Pass |
| 11 | Staff opens that order number | Order #1067 (WooCommerce → Orders) | Status Processing, 2 × our product, coupon and 40 THB discount | "Order #1067, Payment via Cash on delivery". Status Processing, customer Guest, billing Load Test / 1 Test Road / Bangkok / 10200. Item `G08 ST01 Mug 20261118-2207`, ฿200.00 × 2, ฿40.00 discount. Coupon(s): `g08st0120261118-2207`. Items Subtotal ฿400.00, Discount −฿40.00, Order Total ฿360.00 | Pass |
| 12 | Staff opens the product | Product id 1063, Inventory tab | Stock 8 | Inventory tab of `G08 ST01 Mug 20261118-2207`: stock tracked, Quantity 8 (was 10), backorders not allowed | Pass |
| 13 | Staff sets the order status | Order #1067, status `Completed`, Update | Status Completed | "Order updated." shown; Status Completed; header now says "Payment via Cash on delivery. Paid on November 18, 2026 at 3:51 pm"; Order Total still ฿360.00 | Pass |
| 14 | Staff opens the product again | Product id 1063, Inventory tab | Stock still 8 (not reduced twice) | Inventory tab after the order was Completed: stock tracked, Quantity still 8 | Pass |

### ST-02

| | |
|---|---|
| **Test case ID** | ST-02 |
| **Title** | Staff sets sale price and stock → customer hits the stock limit → staff sees the order and stock change |
| **Objective** | Check that a sale price and stock limit set by staff are shown and enforced, and that the order reduces the stock |
| **Preconditions** | Staff logged in to wp-admin in Brave as ITCS386 Group 08; customer is a guest in Chrome (separate browsers, so they never share a login) |
| **Test data** | Product `G08 ST02 Tee 20261124-2340`, category Tshirts, regular 500, sale 350, stock 3, backorders not allowed; unusual: quantity `4`, search `G08nothing20261124-2340` |
| **Tested by and date** | Korawit Chantavilaiying, 24 November 2026, 23:40 |

| Step | Action | Input data | Expected result | Actual result | Pass or fail |
|---|---|---|---|---|---|
| 1 | Staff creates the product with stock management on | `G08 ST02 Tee 20261124-2340`, Tshirts, regular 500, sale 350, stock 3, no backorders | Product is published | "Product published." shown (product id 1797); General: regular price 500, sale price 350; category Tshirts ticked; Inventory: stock tracked, quantity 3, backorders not allowed, not sold individually | Pass |
| 2 | Customer opens the category | Tshirts | Our product is listed with ~~500~~ 350 THB | Tshirts category page ("Showing all 7 results", sorted by latest) lists `G08 ST02 Tee 20261124-2340` with a SALE badge and ~~฿500.00~~ ฿350.00 | Pass |
| 3 | Search for a product that does not exist (unusual) | `G08nothing20261124-2340` (search URL) | "No products were found" | Page "Search results for: "G08nothing20261124-2340"" says "No products were found matching your selection." (the results page also shows a search box) | Pass |
| 4 | Search for our product and open its page | `G08 ST02 Tee 20261124-2340` (search URL) | Sale price 350 THB, in stock | With one match the search opened the product page (`/shop/product/g08-st02-tee-20261124-2340/`): "Sale!" badge, ~~฿500.00~~ ฿350.00, "3 in stock", category Tshirts | Pass |
| 5 | Add more than the stock (unusual) | Quantity `4` | Not added; a stock message (record whether the browser or the shop blocks it) | Blocked by the browser: Chrome showed its validation bubble "ค่าต้องน้อยกว่าหรือเท่ากับ 3" ("Value must be less than or equal to 3") and did not submit. The cart panel (cart icon) then said "Your cart is currently empty!" | Pass |
| 6 | Add to cart | Quantity `2` | Cart: quantity 2, 2 × 350 = 700 THB | Message "2 × "G08 ST02 Tee 20261124-2340" have been added to your cart."; cart shows our tee at ~~฿500.00~~ ฿350.00, quantity 2, line total ฿700.00 ("Save ฿300.00"), estimated total ฿700.00 | Pass |
| 7 | Remove the item from the cart (outside normal flow) | Trash icon next to the quantity | Cart is empty | After clicking the trash icon the cart page shows "Your cart is currently empty!" | Pass |
| 8 | Add to cart again | Quantity `2` | Cart: quantity 2 (not 4), 700 THB | Cart shows our tee, quantity 2 (not 4), ~~฿500.00~~ ฿350.00, line total ฿700.00 ("Save ฿300.00"), estimated total ฿700.00 | Pass |
| 9 | Place the order | Email `g08.st02.20261124-2340@example.com`; First name `Load`, Last name `Test`; Country Thailand; Street `1 Test Road`; City `Bangkok`; State Bangkok; Postcode `10200`; Phone `0800000000`; payment Cash on delivery | Order received page: order number, 700 THB (record the order number) | "Order received – Thank you. Your order has been received." Order # **1802**, date November 24, 2026, Total ฿700.00, email `g08.st02.20261124-2340@example.com`, payment Cash on delivery. Order details: `G08 ST02 Tee 20261124-2340` × 2 ฿700.00, Total ฿700.00; billing address as entered | Pass |
| 10 | Staff opens that order number | Order #1802 (WooCommerce → Orders) | Status Processing, 2 × our product at 350 THB | "Order #1802, Payment via Cash on delivery". Status Processing, customer Guest, billing Load Test / 1 Test Road / Bangkok / 10200. Item `G08 ST02 Tee 20261124-2340`, ฿350.00 × 2 = ฿700.00. Items Subtotal ฿700.00, Order Total ฿700.00 | Pass |
| 11 | Staff opens the product | Product id 1797, Inventory tab | Stock 1 | Inventory tab of `G08 ST02 Tee 20261124-2340`: stock tracked, Quantity 1 (was 3) | Pass |

### ST-03

| | |
|---|---|
| **Test case ID** | ST-03 |
| **Title** | Staff creates product + fixed coupon → customer finds it by category and buys with the coupon → staff puts the order on hold and cancels it |
| **Objective** | Check category browsing, a fixed-amount coupon (apply, re-apply, remove), and staff order status changes |
| **Preconditions** | Staff logged in to wp-admin in Brave as ITCS386 Group 08; customer is a guest in Chrome (separate browsers, so they never share a login) |
| **Test data** | Product `G08 ST03 Cap 20261125-1215`, 150 THB, category Accessories, stock 4; coupon `G08FIX20261125-1215`, fixed cart discount 50 THB; unusual: empty coupon code, the same coupon applied twice |
| **Tested by and date** | Korawit Chantavilaiying, 25 November 2026, 00:15 (Bangkok time) |

| Step | Action | Input data | Expected result | Actual result | Pass or fail |
|---|---|---|---|---|---|
| 1 | Staff creates the product with stock management on | `G08 ST03 Cap 20261125-1215`, Accessories, price 150, stock 4 | Product is published | "Product published." shown (product id 1807); General: regular price 150, no sale price; category Accessories (top level) ticked; Inventory: stock tracked, quantity 4, backorders not allowed | Pass |
| 2 | Staff creates the coupon | `G08FIX20261125-1215`, fixed cart discount, 50 | Coupon is saved | "Coupon updated." shown; coupon `G08FIX20261125-1215`, status Published; discount type Fixed cart discount, amount 50 | Pass |
| 3 | Customer opens the category and finds the product | Accessories | Our product is listed in the category at 150 THB | Accessories category ("Showing 1–16 of 58 results") lists `G08 ST03 Cap 20261125-1215` at ฿150.00 with an Add to cart button | Pass |
| 4 | Add to cart, then change the quantity in the cart | Quantity `1` on the product page, then **+** in the cart | Cart: quantity 2, 2 × 150 = 300 THB | Product page: ฿150.00, "4 in stock". After Add to cart: "“G08 ST03 Cap 20261125-1215” has been added to your cart."; cart panel and cart page showed quantity 1, ฿150.00. After clicking **+** once on the cart page: quantity 2, line total ฿300.00, estimated total ฿300.00 | Pass |
| 5 | Click Apply with an empty coupon box (unusual) | (empty) | The empty code is refused: either Apply cannot be used or an error message is shown; no discount | The Apply button is greyed out and cannot be clicked while the "Enter code" box is empty, so no request is sent and no message appears. No discount; estimated total stays ฿300.00 | Pass |
| 6 | Apply the coupon | `G08FIX20261125-1215` | Discount 50 THB; 300 − 50 = 250 THB | Notice "Coupon code "G08FIX20261125-1215" has been applied …" (partly covered by the lab badge); cart totals: Subtotal ฿300.00, Discount −฿50.00 with coupon `g08fix20261125-1215`, Estimated total ฿250.00 | Pass |
| 7 | Apply the same coupon again (unusual) | `G08FIX20261125-1215` | A message that it is already applied; discount still 50 THB | Error under the coupon box: Coupon code "g08fix20261125-1215" has already been applied. Discount still −฿50.00 (one coupon chip), Subtotal ฿300.00, Estimated total ฿250.00 | Pass |
| 8 | Remove the coupon, then apply it again (outside normal flow) | `G08FIX20261125-1215` | 300 THB after removing, 250 THB after re-applying | Clicking × on the coupon chip: notice "Coupon code "g08fix20261125-1215" has been removed …", no discount line, estimated total ฿300.00. Applying it again: notice "Coupon code "G08FIX20261125-1215" has been applied …", Subtotal ฿300.00, Discount −฿50.00, estimated total ฿250.00 | Pass |
| 9 | Place the order | Email `g08.st03.20261125-1215@example.com`; First name `Load`, Last name `Test`; Country Thailand; Street `1 Test Road`; City `Bangkok`; State Bangkok; Postcode `10200`; Phone `0800000000`; payment Cash on delivery | Order received page: order number, discount 50 THB, 250 THB (record the order number) | "Order received – Thank you. Your order has been received." Order # **1831**, date November 24, 2026 (server date), Total ฿250.00, email `g08.st03.20261125-1215@example.com`, payment Cash on delivery. Order details: `G08 ST03 Cap 20261125-1215` × 2 ฿300.00, Discount −฿50.00, Total ฿250.00; billing address as entered | Pass |
| 10 | Staff opens that order number | Order #1831 | Status Processing, 2 × our product, coupon and 50 THB discount | "Order #1831, Payment via Cash on delivery". Status Processing, customer Guest, billing Load Test / 1 Test Road / Bangkok / 10200. Item `G08 ST03 Cap 20261125-1215`, ฿150.00 × 2, ฿250.00 (฿50.00 discount). Coupon(s): `g08fix20261125-1215`. Items Subtotal ฿300.00, Discount −฿50.00, Order Total ฿250.00 | Pass |
| 11 | Staff sets the order status | `On hold` | Status On hold | "Order updated." shown; Status On hold; Order Total still ฿250.00 with coupon `g08fix20261125-1215`. While on hold the order became editable again (Add item(s), Apply coupon, Recalculate buttons appeared) | Pass |
| 12 | Staff sets the order status | `Cancelled` | Status Cancelled | "Order updated." shown; Status Cancelled; "This order is no longer editable."; Customer history now shows Total orders 0 and Total revenue ฿0.00 | Pass |

### Traceability matrix

Features from the guide (§3 "What the application can do"), with the steps that cover each one.

| Feature (guide) | Side | ST-01 | ST-02 | ST-03 |
|---|---|---|---|---|
| Browse catalog (shop listing) | Customer | step 3 | | step 3 |
| Search | Customer | | steps 3–4 | |
| Categories | Customer | | step 2 | step 3 |
| Product detail | Customer | step 4 | step 4 | |
| Cart (add, change quantity, remove, coupons) | Customer | steps 5–9 | steps 5–8 | steps 4–8 |
| Checkout (Cash on delivery) | Customer | step 10 | step 9 | step 9 |
| Manage products | Staff | steps 1, 12, 14 | steps 1, 11 | step 1 |
| Manage orders (list, change status) | Staff | steps 11, 13 | step 10 | steps 10–12 |
| Coupons | Staff | step 2 | | step 2 |
| Customers (list registered customers) | Staff | **Not tested** | | |

### Results

All three test cases were run by hand on the live shop: staff in Brave (wp-admin, group account ITCS386 Group 08) and the customer as a guest in Chrome. Every step has its actual result, pass/fail and a screenshot.

| Test case | Run on (Bangkok time) | Steps | Passed | Failed | Order | Record |
|---|---|---|---|---|---|---|
| ST-01 Coupon purchase | 18 Nov 2026, 22:07 | 14 | 14 | 0 | #1067 (฿360.00) | [ST-01.md](System%20testing/ST-01.md) |
| ST-02 Sale price and stock limits | 24 Nov 2026, 23:40 | 11 | 11 | 0 | #1802 (฿700.00) | [ST-02.md](System%20testing/ST-02.md) |
| ST-03 Fixed coupon and order status | 25 Nov 2026, 00:15 | 12 | 12 | 0 | #1831 (฿250.00) | [ST-03.md](System%20testing/ST-03.md) |
| **Total** | | **37** | **37** | **0** | | [Traceability matrix](System%20testing/traceability-matrix.md) |

---

## 3. Automated UI Testing

Robot Framework + SeleniumLibrary (Chrome). Each automated test follows the **full step table** of its system test case, including the staff steps, all in the browser. Staff (wp-admin) and the customer (guest) use two separate browser sessions. Every run uses a new run id in product and coupon names and a fake `@example.com` e-mail; the order number from checkout is passed to the staff checks. After each test, the products and coupons it created are moved to Trash; orders stay as test records.

| Test | File | From | Checks on the page |
|---|---|---|---|
| UI-01 Coupon Purchase | `tests/ui_01_coupon_purchase.robot` | ST-01, 14 steps | quantity 0 not added and cart empty; wrong-coupon error; discount 40 and 360 THB; cart and coupon kept after Back; order number, quantities and totals on the order received page; staff order shows coupon and Processing; stock 8; Completed; stock still 8 |
| UI-02 Sale Price And Stock Limit | `tests/ui_02_sale_and_stock.robot` | ST-02, 11 steps | regular 500 and sale 350 in Tshirts; "No products were found"; quantity 4 refused (stock 3); cart empty after removal; quantity 2 (not 4) and 700 THB; order number; staff order at 350, Processing; stock 1 |
| UI-03 Fixed Coupon And Order Status | `tests/ui_03_fixed_coupon_order_status.robot` | ST-03, 12 steps | our product in Accessories at 150 THB (following pages if needed); 4 in stock; cart + from 1 to 2, 300 THB; Apply disabled for an empty code; discount 50 and 250 THB; "already been applied" message; 300 then 250 after remove and re-apply; order number; staff order shows the coupon; On hold and Cancelled saved |

Shared keywords are in `resources/`: `common.resource` (browsers, run id, screenshots, clean-up), `staff.resource` (wp-admin), `customer.resource` (shop, cart, checkout) and `locators.resource` (page locators and the shop URL).

**How each check is made**

- Product and coupon creation reloads the editor and checks the saved values (price, stock, category, coupon type and amount).
- Staff order checks read quantity, unit price, line total, subtotal, discount and total. Status changes click **Update**, then reopen the order to check the saved status.
- ST-03 step 5: the block cart disables **Apply** while the code box is empty, so the test checks the empty box, the disabled button, no discount and total 300 THB.
- ST-03 step 7: the message must name the coupon and say `has already been applied`, with exactly one coupon chip and the discount still 50 THB.
- Add to cart waits for the shop's "added to your cart" notice before opening the cart.
- **Publish** and **Update** are scrolled to the middle of the window before clicking, because on a smaller window the fixed wp-admin bar covered them.

### How to run

From the repository root, in PowerShell:

```powershell
Set-Location -LiteralPath '.\project phase 2\UI testing'
python -m pip install -r requirements.txt
```

Set the staff login in the same terminal. Use the group's **wp-admin password**, not the Shop API password:

```powershell
$env:SHOP_USER = 'itcs386-g08'
$staffSecret = Read-Host 'wp-admin password' -AsSecureString
$env:SHOP_STAFF_PASSWORD = [System.Net.NetworkCredential]::new('', $staffSecret).Password
```

Run all three tests, or one test, into a new results folder each time:

```powershell
robot -d results/all-final-run1 tests
robot -d results/ui03-new-run tests/ui_03_fixed_coupon_order_status.robot
```

Each results folder holds `report.html` (summary), `log.html` (every step with its screenshot) and `output.xml`. Chrome must be installed. Tested with Robot Framework 7.5.1 and SeleniumLibrary 6.9.0.

### Results

All three tests were run together, then repeated in a new folder to check that the results repeat (25 November 2026):

| Run | Started | UI-01 | UI-02 | UI-03 | Total | Evidence |
|---|---|---|---|---|---|---|
| `all-final-run1` | 15:57 | PASS, 58.8 s, order #1892 | PASS, 44.3 s, order #1894 | PASS, 61.9 s, order #1897 | 3/3 PASS | [report](UI%20testing/results/all-final-run1/report.html), [log](UI%20testing/results/all-final-run1/log.html) |
| `all-final-run2` | 16:00 | PASS, 53.1 s, order #1900 | PASS, 45.2 s, order #1902 | PASS, 62.1 s, order #1905 | 3/3 PASS | [report](UI%20testing/results/all-final-run2/report.html), [log](UI%20testing/results/all-final-run2/log.html) |

Earlier single-test runs on the same day also passed: UI-01 order #1834, UI-02 order #1836, UI-03 order #1854 ([UI-01 log](UI%20testing/results/ui01-run1/log.html), [UI-02 log](UI%20testing/results/ui02-run1/log.html), [UI-03 log](UI%20testing/results/ui03-run1/log.html)).

**What the results show**

- **UI-01:** the 10 % coupon gave −40 THB and a total of 360 THB; the cart and coupon were kept after Back; the staff order matched; stock went 10 → 8 once and stayed 8 after Completed ([empty cart after quantity 0](UI%20testing/results/all-final-run1/ui01-step05b-cart-empty.png), [stock still 8](UI%20testing/results/all-final-run1/ui01-step14-stock-still-8.png)).
- **UI-02:** regular 500 / sale 350; quantity 4 refused against stock 3; no-result search; remove and re-add gave quantity 2 and 700 THB; Processing; stock 1 ([order received](UI%20testing/results/all-final-run1/ui02-step09-order-received.png)).
- **UI-03:** our cap found in Accessories at 150 THB; empty code refused; −50 THB and 250 THB; duplicate coupon refused; remove and re-apply correct; Processing → On hold → Cancelled saved ([order received](UI%20testing/results/all-final-run1/ui03-step09-order-received.png), [cancelled](UI%20testing/results/all-final-run1/ui03-step12-cancelled.png)).
- The automated runs gave the same results as the manual system tests, with no new defects.

Every step screenshot (`ui0N-stepNN-*.png`) is saved next to its log. Four automatic captures from handled checks (for example "is the coupon panel already open?") are not included, so those thumbnails in `log.html` are empty.

---

## 4. Performance Testing

k6, Store API only. **No orders.** Each virtual user (VU) gets its own Cart-Token at the start and reuses it. Each loop:

1. browse a page of products → 2. open a category → 3. search for a random term → 4. open a random demo simple product → 5. add it to the cart → 6. remove it using the item key the cart returned.

Each step pauses 1–3 s (think time) and checks the response (status, and that the item was really added and removed).

| Test | Stages | Total | Thresholds |
|---|---|---|---|
| Average load | 0 → 20 VUs in 2 min · hold 20 for 10 min · 20 → 0 in 1 min | 13 min | p95 < 1 s, errors < 1 % |
| Stress | 10, 20, 40, 60, 80, 100 VUs, each level ramped in 1 min and held 3 min · 100 → 0 in 2 min | 26 min | p95 < 2 s, errors < 5 % |
| Soak | 0 → 15 VUs in 2 min · hold 15 for 60 min · 15 → 0 in 2 min | 64 min | p95 < 1 s, errors < 1 % |
| Spike | 5 VUs for 2 min · 5 → 80 in 10 s · hold 80 for 1 min · 80 → 5 in 10 s · hold 5 for 5 min (recovery watch) | ~8.5 min | p95 < 3 s, errors < 10 % |

p95 is the 95th percentile of `http_req_duration` (HTTP request time, not full page load time); errors is `http_req_failed`.

**Why these numbers:**

- **1 s:** the assignment asks at how many users the response time goes above 1 second, so the normal-load tests (average, soak) use p95 < 1 s.
- **Looser stress and spike limits:** these tests push the shop above normal load on purpose. 2 s / 5 % and 3 s / 10 % mark where the slowdown becomes serious; failing them is a finding about the shop, not a broken test.
- **User counts:** all groups share one server, so loads stay small.
- **Stress levels:** each level is held 3 minutes so p95 and errors can be read per level, to see at which level problems start.
- **Back to normal after the spike:** the first time, after dropping back to 5 VUs, that p95 < 1 s and errors < 1 % hold for two consecutive 30-second windows.

### How to run

1. Open a terminal in the `Performance testing` folder:
```
2026-ITCS386-Sec1-Perth\project phase 2\Performance testing>
```

2. Run a test with this command. It runs the script and saves an HTML report with the time-series graphs to the `results` folder:
```
k6 run --out web-dashboard=export=results/LOADNAME-YEAR-MONTH-DAY_HOUR.MIN.html LOADNAME.js
```

Replace `LOADNAME` with `average-load`, `stress`, `soak` or `spike`, and put in the date and time. For example:

```
k6 run --out web-dashboard=export=results/stress-2026-11-25_03.59.html stress.js
```

### Answers to the questions

**1. How many virtual users can the system serve before the response time goes above 1 second?**

About 40 VUs comfortably, and about 50 VUs at most. At 40 VUs the median window p95 was 324 to 410 ms, and only 1 of 38 windows across the two runs went above 1 s (1.17 s, in run 1). On the ramp from 40 to 60 VUs the first window above 1 s came at 52 VUs (run 1, 760 s) and 55 VUs (run 2, 770 s). At 60 VUs every window was above 1 s (median p95 1.5 to 1.7 s). Earlier, at 20 VUs, the p95 was 134 ms in both stress runs and 168 ms in the clean average-load run.

**2. In the stress test, at how many virtual users does the system start to show problems?**

Slowdown starts at about 40 VUs, and the clear problem begins above 50 VUs. At 20 VUs the shop scales linearly (9.2 req/s) and the p95 is about 134 ms. At 40 VUs the request rate is 18 req/s, close to the limit, and the median p95 rises to 324 to 410 ms, about 2.5 to 3 times the 20-VU value. The request rate then stays at about 19 to 21 req/s from 60 VUs up to 100 VUs, so adding users only adds waiting time. The p95 grows to about 3.0 to 3.2 s at 80 VUs and 4.6 to 5.0 s at 100 VUs. No errors appeared even at 100 VUs, with `http_req_failed` at 0.00% and 100% of checks passing. The shop gets slower instead of failing. The p95 recovered to about 300 ms or less once the VU count fell back to about 33 VUs during ramp-down, within about 20 seconds of the load dropping through 40 VUs.

**3. In the soak test, do the response time or the error rate get worse as the test goes on?**

No. In soak run 2 (alone, 02:16 to 03:20, 15 VUs, 64 minutes) the error rate was 0.00% and all 25,731 checks passed. Response time stayed flat:

| Window | Avg response time | Median window p95 |
|---|---|---|
| First 10 minutes | 96 ms | 129 ms |
| Last 10 minutes | 96 ms | 129 ms |
| First 30 minutes | 96 ms | 129 ms |
| Last 30 minutes | 95 ms | 130 ms |

The clean part of soak run 1 (23:47:30 to 00:26, about 39 minutes) gave the same result: 92 ms average in the first 10 minutes and 94 ms in the last. A test of 64 minutes at 15 VUs cannot rule out slow problems that appear after hours, such as a memory leak.

**4. In the spike test, how long does the system take to return to normal service after the spike?**

About 10 seconds, measured in 10-second windows, so we report "within 10 to 20 seconds". In spike run 2 the load jumped from 5 to 80 VUs and held for about 70 seconds. The p95 during the hold was 3.1 to 3.6 s, against about 120 ms before the spike. When the load dropped, the window at 28 VUs still had a p95 of 1.8 s, and the next window, at 5 VUs, was already back at 122 ms. Spike run 1 behaved the same (147 ms in the window after the drop), although its hold p95 was 3.9 to 5.2 s because the soak was adding 15 VUs.

**5. What do `http_req_failed`, `http_req_duration` and `vus_max` tell you about the system in each test?**

- **Average load (20 VUs):** `http_req_failed` 0.00%, p95 168 ms, `vus_max` 20. The shop handles normal load without problems.
- **Stress (100 VUs):** `http_req_failed` 0.00% in both runs, but p95 of 4.06 s and 3.72 s with maximums above 9 s, and `vus_max` of 100 confirms the load really reached 100. The shop slows down under heavy load but does not return errors.
- **Spike (80 VUs):** `http_req_failed` 0.00%, whole-run p95 of 3.34 s (spike run 2) and a maximum of 7.5 s. `vus_max` of 80 confirms the spike was reached. It recovers within about 10 to 20 seconds.
- **Soak (15 VUs):** `http_req_failed` 0.00%, p95 135 ms, maximum 472 ms, `vus_max` 15. Nothing gets worse over time.

Taken together, 0% failures at every level means the system queues requests instead of rejecting them, and `http_req_duration` shows the cost of that queueing. Throughput levels off at about 20 req/s.
