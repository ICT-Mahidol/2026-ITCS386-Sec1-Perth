# DEF-01: Accessories Low to high does not display prices in ascending order

| | |
|---|---|
| **Reported on** | 25 November 2026 |
| **Status** | Open — observed in automated runs and confirmed by the tester when trying manually |
| **Feature** | Customer catalog price sorting |
| **Environment** | Course WooCommerce shop, Chrome; customer is a guest |
| **Found in** | Original UI-03/ST-03 revision 1, step 3 |

## Steps to reproduce

1. Open `http://157.85.102.236/shop/product-category/accessories/` as a customer.
2. Select **Sort by price: low to high**.
3. Read the current sale price where a card shows both an original and a sale price. Compare the displayed prices in listing order.

**Expected:** current product prices are displayed in ascending order.

**Actual:** `ui03-run2` selected `price` successfully, but the prices read from the category cards began `18.00, 55.00, 90.00, 16.00, 18.00, 150.00, ...`. A price of 16 follows 90. The earlier `ui03-run1` also failed this check, beginning `55.00, 90.00, 18.00, 16.00, 18.00, ...`. The tester subsequently confirmed it manually and supplied the screenshots below on 25 November 2026. They show Low to high selected, with a first row of 55, 90, 18 THB and a next row of 16, 18, 150 THB. The decrease from 90 to 18 already disproves ascending order.

## Evidence and limits

- The price sequences above were transcribed during review of the original failing `ui03-run1` and `ui03-run2` outputs. Those failing output folders are no longer retained in the current working tree.
- The current `UI testing/results/ui03-run1/` is a different, successful **Default sorting** run (order #1854). It is not evidence of a Low to high failure.
- These runs stopped at step 3. They do not establish whether the later cart, coupon or order steps would pass in those runs.
- The run 2 `selenium-screenshot-1.png` was captured during a retried URL wait, before the final price assertion. It is not a screenshot of the final failed comparison.

### Manual reproduction screenshots

These are the two screenshots supplied by the tester, copied without image changes. They demonstrate the Low to high defect, not the successful Default sorting case.

![Low to high selected, but Belt 55, Sunglasses 90 and Beanie with Logo 18 appear in that order](screenshots/DEF-01/low-to-high-row1.png)

![Next row: Cap 16, Beanie 18 and a test product 150](screenshots/DEF-01/low-to-high-row2.png)

These Low to high images were initially supplied for the step-3 filenames by mistake, then retained here when the tester supplied the corrected Default sorting images. The current `screenshots/ST-03/step-03.png` and `step-03b.png` are the corrected Default sorting images. The original historical images remain under `history/screenshots/ST-03-v1/`.

## Case revision

After briefly restoring the original Low to high check, the tester confirmed the sorting problem again and chose **Default sorting** for [current ST-03](../ST-03.md) and UI-03. Step 3 now verifies `menu_order` and the exact product name and price 150 THB. It does not check ascending prices. DEF-01 remains open. The Default sorting automated run passed (order #1854); this does not fix or retest Low to high. The newly supplied manual screenshots above provide direct visual evidence of the Low to high mismatch.
