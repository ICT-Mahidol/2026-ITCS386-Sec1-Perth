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

The tests use unique `G08` product names, open separate carts as needed, and check the response from each product cleanup request. On 22 November 2026, all **30 API cases passed in 13.68 seconds**. Suite 1 T2 verified descending order for its two test product IDs. The earlier price-order mismatch in the shared catalog remains documented. [Full pytest output](API%20testing/api-test-results.txt), [API run analysis](API%20testing/RESULTS.md).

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

T2 uses `include` to fix the set of products under test while leaving the search term unset. The Store Products API documents both `include` and ID sorting. The original catalog price-order check exposed a defect. T10 checks ascending price order with products created by the test. [Store Products API](https://developer.woocommerce.com/docs/apis/store-api/resources-endpoints/products/), [failure report](API%20testing/RESULTS.md#suite-1-original-t2-incorrect-price-order).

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

T4 covers the negative-price partition and checks that the create response preserves the minus sign. T6 checks that alphabetic input becomes an empty price. WooCommerce's product setter uses a decimal formatter that preserves a minus sign and strips letters, consistent with the course shop's responses. The supplied shop API guide does not specify a nonnegative price rule for this endpoint. [Product setter](https://github.com/woocommerce/woocommerce/blob/trunk/plugins/woocommerce/includes/abstracts/abstract-wc-product.php), [decimal formatter](https://github.com/woocommerce/woocommerce/blob/trunk/plugins/woocommerce/includes/wc-formatting-functions.php).

---

## 2. System Testing

The test cases below are the current designs. Execution records and screenshots are in [`System testing`](System%20testing); results are summarised at the end of this section. At the tester's latest request, ST-03 uses Default sorting in Accessories. A new manual execution and a full automated run of this scope are pending. Original Low to high records remain in history.

Staff use one browser (wp-admin) and the customer uses a separate browser as a guest, so the two never share a login. `<run-id>` is the date and time of the run. Totals are item totals after discount and **before shipping**. Where the guide does not give an exact message, the expected result says "an error message" and the actual text is recorded.

### ST-01

| | |
|---|---|
| **Test case ID** | ST-01 |
| **Title** | Staff creates product + coupon → guest buys with coupon → staff completes the order |
| **Objective** | Check that a product and percentage coupon made by staff can be bought by a guest, the discount is shown to both sides, and stock is reduced once |
| **Preconditions** | Staff logged in to wp-admin (normal window); customer is a guest (private window) |
| **Test data** | Product `G08 ST01 Mug <run-id>`, 200 THB, stock 10; coupon `G08ST01<run-id>`, 10 %; unusual: quantity `0`, coupon `G08WRONG` |
| **Tested by and date** | |

| Step | Action | Input data | Expected result | Actual result | Pass or fail |
|---|---|---|---|---|---|
| 1 | Staff creates the product with stock management on | `G08 ST01 Mug <run-id>`, price 200, stock 10 | Product is published, stock 10 | | |
| 2 | Staff creates the coupon | `G08ST01<run-id>`, percentage discount, 10 | Coupon is saved | | |
| 3 | Customer opens Shop and finds the product in the list | Shop page (menu → Shop) | Our product is listed with ฿200.00 | | |
| 4 | Customer opens the product page | Click the product in the list | Name, price 200 THB, in stock | | |
| 5 | Set quantity 0 and click Add to cart (unusual) | Quantity `0` | Not added (record whether the browser or the shop blocks it) | | |
| 6 | Add to cart | Quantity `2` | Cart: our product, quantity 2, 2 × 200 = 400 THB | | |
| 7 | Apply a wrong coupon (unusual) | `G08WRONG` | An error message, no discount | | |
| 8 | Apply the real coupon | `G08ST01<run-id>` | Discount 10 % × 400 = 40 THB; 400 − 40 = 360 THB | | |
| 9 | Go to checkout, press browser **Back**, then go to checkout again (outside normal flow) | — | Cart still has our product, quantity 2, the coupon and 360 THB | | |
| 10 | Place the order | Fake address, Cash on delivery | Order received page: order number, discount 40 THB, 360 THB (record the order number) | | |
| 11 | Staff opens that order number | — | Status Processing, 2 × our product, coupon and 40 THB discount | | |
| 12 | Staff opens the product | — | Stock 8 | | |
| 13 | Staff sets the order status | `Completed` | Status Completed | | |
| 14 | Staff opens the product again | — | Stock still 8 (not reduced twice) | | |

### ST-02

| | |
|---|---|
| **Test case ID** | ST-02 |
| **Title** | Staff sets sale price and stock → customer hits the stock limit → staff sees the order and stock change |
| **Objective** | Check that a sale price and stock limit set by staff are shown and enforced, and that the order reduces the stock |
| **Preconditions** | Staff logged in to wp-admin (normal window); customer is a guest (private window) |
| **Test data** | Product `G08 ST02 Tee <run-id>`, category Tshirts, regular 500, sale 350, stock 3, backorders not allowed; unusual: quantity `4`, search `G08nothing<run-id>` |
| **Tested by and date** | |

| Step | Action | Input data | Expected result | Actual result | Pass or fail |
|---|---|---|---|---|---|
| 1 | Staff creates the product with stock management on | `G08 ST02 Tee <run-id>`, Tshirts, regular 500, sale 350, stock 3, no backorders | Product is published | | |
| 2 | Customer opens the category | Tshirts | Our product is listed with ~~500~~ 350 THB | | |
| 3 | Search for a product that does not exist (unusual) | `G08nothing<run-id>` | "No products were found" | | |
| 4 | Search for our product and open its page | `G08 ST02 Tee <run-id>` | Sale price 350 THB, in stock | | |
| 5 | Add more than the stock (unusual) | Quantity `4` | Not added; a stock message (record whether the browser or the shop blocks it) | | |
| 6 | Add to cart | Quantity `2` | Cart: quantity 2, 2 × 350 = 700 THB | | |
| 7 | Remove the item from the cart (outside normal flow) | — | Cart is empty | | |
| 8 | Add to cart again | Quantity `2` | Cart: quantity 2 (not 4), 700 THB | | |
| 9 | Place the order | Fake address, Cash on delivery | Order received page: order number, 700 THB (record the order number) | | |
| 10 | Staff opens that order number | — | Status Processing, 2 × our product at 350 THB | | |
| 11 | Staff opens the product | — | Stock 1 | | |

### ST-03

| | |
|---|---|
| **Test case ID** | ST-03 |
| **Title** | Staff creates product + fixed coupon → customer finds it by category and buys with the coupon → staff puts the order on hold and cancels it |
| **Objective** | Check category browsing using Default sorting, find the staff-created product at 150 THB, apply/re-apply/remove a fixed-amount coupon, and change the order status as staff |
| **Preconditions** | Staff logged in to wp-admin (normal window); customer is a guest (private window) |
| **Test data** | Product `G08 ST03 Cap <run-id>`, 150 THB, category Accessories, stock 4; coupon `G08FIX<run-id>`, fixed cart discount 50 THB; unusual: empty coupon code, the same coupon applied twice |
| **Tested by and date** | |

| Step | Action | Input data | Expected result | Actual result | Pass or fail |
|---|---|---|---|---|---|
| 1 | Staff creates the product with stock management on | `G08 ST03 Cap <run-id>`, Accessories, price 150, stock 4 | Product is published | | |
| 2 | Staff creates the coupon | `G08FIX<run-id>`, fixed cart discount, 50 | Coupon is saved | | |
| 3 | Customer opens Accessories, selects Default sorting and finds our product; follow category pagination if needed | Accessories; Default sorting (`menu_order`); exact product name from step 1 | Default sorting is selected on each visited page; our product is listed with the exact name and price 150 THB | | |
| 4 | Open our product from its category card, add 1 to the cart, then click **+** once in the cart | Quantity `1`, then `2` | Product page shows 150 THB and 4 in stock; cart quantity 2, 2 × 150 = 300 THB | | |
| 5 | Click Apply with an empty coupon box (unusual) | (empty) | The empty code is refused: either Apply cannot be used or an error message is shown; no discount | | |
| 6 | Apply the coupon | `G08FIX<run-id>` | Discount 50 THB; 300 − 50 = 250 THB | | |
| 7 | Apply the same coupon again (unusual) | `G08FIX<run-id>` | A message that it is already applied; discount still 50 THB | | |
| 8 | Remove the coupon, then apply it again (outside normal flow) | `G08FIX<run-id>` | 300 THB after removing, 250 THB after re-applying | | |
| 9 | Place the order | Fake address, Cash on delivery | Order received page: order number, discount 50 THB, 250 THB (record the order number) | | |
| 10 | Staff opens that order number | — | Status Processing, 2 × our product, coupon and 50 THB discount | | |
| 11 | Staff sets the order status, clicks Update and reopens the order | `On hold` | Saved status On hold; coupon and total 250 THB retained | | |
| 12 | Staff sets the order status, clicks Update and reopens the order | `Cancelled` | Saved status Cancelled | | |

ST-03 now uses **Default sorting**. Manual and automated step 3 verify `menu_order` and find the staff-created product at 150 THB, without asserting ascending prices. The current manual case is [ST-03](System%20testing/ST-03.md), pending execution. Original Low to high results are kept in history; the mismatch remains open as [DEF-01](System%20testing/defects/DEF-01-catalog-price-order.md).

### Traceability matrix

Features from the guide (§3 "What the application can do"), with the steps that cover each one.

| Feature (guide) | Side | ST-01 | ST-02 | ST-03 |
|---|---|---|---|---|
| Browse catalog — shop listing | Customer | step 3 | | |
| Browse catalog — price sorting | Customer | Not covered | Not covered | Outside current scope |
| Search | Customer | | steps 3–4 | |
| Categories | Customer | | step 2 | step 3 |
| Product detail | Customer | step 4 | step 4 | |
| Cart (add, change quantity, remove, coupons) | Customer | steps 5–9 | steps 5–8 | steps 4–8 |
| Checkout (Cash on delivery) | Customer | step 10 | step 9 | step 9 |
| Customer account (register, log in, own orders) | Customer | **Not tested** | | |
| Manage products | Staff | steps 1, 12, 14 | steps 1, 11 | step 1 |
| Manage orders (list, change status) | Staff | steps 11, 13 | step 10 | steps 10–12 |
| Coupons | Staff | step 2 | | step 2 |
| Customers (list registered customers) | Staff | **Not tested** | | |

**Not tested, and why:** the guide lists customer accounts as "Web UI" only and does not say how registration or passwords work. We must use fake e-mail addresses, so we cannot rely on any e-mail from the shop. Without registered customers, the staff Customers list has nothing of ours to check. We test only behaviour that is documented.

**Price sorting coverage:** at the tester's request, current ST-03 uses Default sorting and checks the exact product name and price. Ascending-price sorting is outside the current manual/UI case scope. Its earlier mismatch is retained as DEF-01; the separate API tests do not establish manual/UI sorting coverage.

### Results

ST-01 and ST-02 have completed manual runs. The current ST-03 Default sorting case is pending a new manual run; its historical Low to high execution is kept separately.

| Current manual case | Run on (Bangkok time) | Steps | Passed | Failed | Not run | Order | Record |
|---|---|---|---|---|---|---|---|
| ST-01 Coupon purchase | 18 Nov 2026, 22:07 | 14 | 14 | 0 | 0 | #1067 (฿360.00) | [ST-01.md](System%20testing/ST-01.md) |
| ST-02 Sale price and stock limits | 24 Nov 2026, 23:40 | 11 | 11 | 0 | 0 | #1802 (฿700.00) | [ST-02.md](System%20testing/ST-02.md) |
| ST-03 Default sorting — Fixed coupon and order status | Pending | 12 | 0 | 0 | 12 | Pending | [ST-03.md](System%20testing/ST-03.md) |
| **Total, current scopes** | | **37** | **25** | **0** | **12** | | [Traceability matrix](System%20testing/traceability-matrix.md) |

The [historical ST-03 revision 1 record](System%20testing/history/ST-03-v1-20261125.md) reported 12 passing steps at 00:15 on 25 November 2026, order #1831 (฿250.00). Its screenshots show portions of the listing and do not prove every product was in ascending order. Later automated runs failed the sorting check and the tester confirmed the problem manually; see DEF-01. These earlier results are not a run of the new Default sorting case.

**What the results show**

The findings below describe the completed ST-01/ST-02 runs and the original recorded ST-03 run. They are not a PASS for the new Default sorting case.

- **Staff and customer sides work together.** Every product, sale price and coupon that staff created appeared correctly to the customer, and every order the customer placed reached staff with the same items, discount and total.
- **Prices and discounts are calculated correctly:**
  - ST-01: a 10 % coupon on 2 × ฿200 gave −฿40, a total of ฿360.
  - ST-02: a sale price of ฿350 instead of ฿500 gave ฿700 for 2.
  - ST-03: a fixed ฿50 coupon on ฿300 gave ฿250.
- **Stock is kept correctly.** It is reduced once, when the order is placed: 10 → 8 in ST-01 and 3 → 1 in ST-02. Completing the order did not reduce it again (ST-01 step 14).
- **Bad input is refused, and refusing it does not change the cart:**
  - Quantity 0 and a quantity above the stock are blocked by the browser before submitting. The page's own quantity limits produced the bubbles "Value must be greater than or equal to 1" and "… less than or equal to 3".
  - A coupon that does not exist gave "Coupon "g08wrong" cannot be applied because it does not exist."
  - Applying the same coupon twice gave "Coupon code … has already been applied." and the discount was not doubled.
  - With an empty code, the Apply button cannot be used.
  - A search with no match gave "No products were found matching your selection."
- **Actions outside the normal flow are handled:**
  - Pressing Back during checkout kept the cart and coupon.
  - Removing an item and adding it again gave quantity 2, not 4.
  - Removing and re-applying a coupon gave the right totals.
- **Order statuses can be changed by staff.** Processing → Completed (ST-01) and Processing → On hold → Cancelled (ST-03).
- **Products appear in categories.** The sale tee appeared in Tshirts with its sale price. The original ST-03 record also showed its cap in Accessories. Current step 3 will verify Default sorting and find the product at 150 THB. Earlier sorting mismatches do not support a general claim that Low to high works.

**Open issue:** [DEF-01 — Accessories Low to high price-order mismatch](System%20testing/defects/DEF-01-catalog-price-order.md). Using Default sorting in ST-03 does not fix or close the issue; earlier failure evidence remains available.

**Test mistake found and corrected (ST-03 step 5):** we expected an error message for an empty coupon code, as the classic WooCommerce cart gives. This shop's block cart instead disables the Apply button while the box is empty. The goal (no discount for an empty code) was met, so we corrected our expected result and kept the original comparison in [ST-03 revision 1](System%20testing/history/ST-03-v1-20261125.md). The corrected expected result is retained in the current case.

**Observations (not defects):**
- The theme's header has no search box. ST-01 finds the product in the shop listing instead, and ST-02 uses the shop's search URL; the search results page itself shows a search box.
- The cart, checkout and order confirmation are WooCommerce's block pages, not the classic ones. This changed some expected messages and the locators used by the UI tests.

---

## 3. Automated UI Testing

Robot Framework + SeleniumLibrary (Chrome). Each automated test follows the **full step table** of its system test case, including the staff steps, all in the browser. Staff and customer use two separate browser sessions, and every run uses a new `<run-id>`.

| Test | From | Checks on the page |
|---|---|---|
| UI-01 Coupon Purchase | ST-01 | quantity 0 not added; wrong-coupon error; discount 40 and 360 THB; cart and coupon kept after Back; order number on the order received page; staff order shows coupon and Processing; stock 8; Completed; stock still 8 |
| UI-02 Sale Price And Stock Limit | ST-02 | sale price 350 in the category; "No products were found"; quantity 4 refused; cart empty after removal; quantity 2 (not 4) and 700 THB; order number; staff order at 350; stock 1 |
| UI-03 Fixed Coupon And Order Status | ST-03, Default sorting | Default sorting selected in Accessories; exact product name and price 150 THB (pagination if needed); click its category card; empty coupon refused; 300 THB; discount 50 and 250 THB; already-applied message; 300 then 250 after remove and re-apply; order number; staff order shows the coupon; saved On hold and Cancelled statuses |

Commands for installation into the root `.venv`, credentials, individual/full execution and reports are in the [UI execution guide](UI%20testing/README.md#guide-commands-for-execution-powershell).

The following real browser results were verified from the tester's saved `output.xml` files on 25 November 2026:

| Test | Result | Test elapsed (seconds, from XML) | Order | Evidence |
|---|---|---|---|---|
| UI-01 Coupon Purchase | PASS, 1/1 | 67.533 | #1834 | [log](UI%20testing/results/ui01-run1/log.html) |
| UI-02 Sale Price And Stock Limit | PASS, 1/1 | 63.614 | #1836 | [log](UI%20testing/results/ui02-run1/log.html) |
| UI-03 Fixed Coupon And Order Status - Default sorting | PASS, 1/1 | 75.969 | #1854 | [log](UI%20testing/results/ui03-run1/log.html) |

The tester renamed the successful Default sorting folder from `ui03-default-run1` to `ui03-run1`. Its screenshots show the category/product, cart, coupons, order received, staff order and saved On hold/Cancelled states. It is not the old Low to high failure. The Low to high issue remains recorded in DEF-01, but its old failing output folders are no longer present.

**Remaining work:** run the final files as one complete suite and repeat with new output directories (`results/all-final-run1` and `results/all-final-run2`) to establish repeatability after the shared-keyword fixes. Final review added explicit coupon-code persistence and exact receipt/staff quantity and amount checks to UI-01, matching ST-01; the saved earlier PASS predates those checks. UI-01 also captures an explicit step-12 stock screenshot and the empty cart after quantity 0; collect them in that next run. The current manual ST-03 Default sorting revision still needs its own hand execution, actual results and screenshots under System testing. The automated PASS does not replace a manual execution. Include the final source, reports and screenshots/recording in the group repository.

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
- **User counts:** proposed starting values. All groups share one server, so loads stay small; they may be adjusted after a short baseline run.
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
