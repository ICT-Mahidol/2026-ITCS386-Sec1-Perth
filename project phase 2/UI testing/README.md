# Automated UI testing — Robot Framework + SeleniumLibrary

Automated cases follow the current files in `../System testing/`. At the tester's latest request, ST-03 now uses **Default sorting** (`menu_order`) in Accessories. The original Low to high manual execution is preserved in the history folder, and its later mismatch remains in DEF-01.

| Automated file | Manual source | What it checks |
|---|---|---|
| `tests/ui_01_coupon_purchase.robot` | ST-01, 14 steps | Percentage coupon, checkout/back, Processing → Completed, stock reduced once |
| `tests/ui_02_sale_and_stock.robot` | ST-02, 11 steps; manual run 24 November 2026 | Regular 500 / sale 350, Tshirts, no-result search, quantity 4 rejected against stock 3, remove/re-add 2 items, total 700, Processing, stock 1 |
| `tests/ui_03_fixed_coupon_order_status.robot` | ST-03, Default sorting scope revised 25 November 2026; 12 steps | Default sorting selected in Accessories, exact staff-created product name and price 150, stock 4, cart + from 1 to 2, fixed coupon 50, total 250, duplicate/removal/re-apply, Processing → On hold → Cancelled |

Each case opens separate staff and guest browser sessions. Product/coupon names and fake customer emails contain a unique run ID. The order number from checkout is passed to the staff checks. Helpers in `resources/*.resource` are shared keywords, not extra test cases.

## Setup with the repository's main `.venv`

Use the single environment at `2026-ITCS386-Sec1-Perth/.venv`. Install the UI dependencies there. Run these commands in PowerShell (the VS Code terminal also works):

```powershell
Set-Location -LiteralPath "D:\Y_4_Software_VertificationAndValidation\2026-ITCS386-Sec1-Perth"
if (Get-Command deactivate -ErrorAction SilentlyContinue) { deactivate }
if (-not (Test-Path -LiteralPath ".\.venv\Scripts\python.exe")) {
    py -3.13 -m venv .venv
}
& ".\.venv\Scripts\python.exe" -m pip install -r ".\project phase 2\UI testing\requirements.txt"
& ".\.venv\Scripts\python.exe" -m pip check
```

The creation step only runs if the root environment is missing, including after a fresh clone. On this machine the dependencies are already installed. `.venv` itself is local to each computer and is excluded from Git.

## Guide: commands for execution (PowerShell)

### 1. Activate the main environment and enter UI testing

Use this when opening a new terminal:

```powershell
Set-Location -LiteralPath "D:\Y_4_Software_VertificationAndValidation\2026-ITCS386-Sec1-Perth"
if (Get-Command deactivate -ErrorAction SilentlyContinue) { deactivate }
& ".\.venv\Scripts\Activate.ps1"
Set-Location -LiteralPath ".\project phase 2\UI testing"
python -c "import sys; print(sys.executable)"
robot --version
```

The interpreter path should end with `2026-ITCS386-Sec1-Perth\.venv\Scripts\python.exe`. Changing folders with `cd` does not change the active environment. If activation is blocked, use the direct Python commands in step 4 below.

### 2. Set the staff credentials

Set credentials in the same PowerShell window used for the run. Use the **shop/hotel password for wp-admin**, not the Shop API password. Do not put a real password in test files or commit it.

```powershell
$env:SHOP_USER = "itcs386-g08"
$shopPassword = Read-Host "รหัสผ่าน wp-admin" -AsSecureString
$env:SHOP_STAFF_PASSWORD = [System.Net.NetworkCredential]::new("", $shopPassword).Password
```

### 3. Execute a test or all three tests

All commands below run from `project phase 2/UI testing` after steps 1–2. Each command opens Chrome and creates its own timestamped test data.

```powershell
# ST-01 / UI-01
robot -d results/ui01-run2 tests/ui_01_coupon_purchase.robot

# ST-02 / UI-02
robot -d results/ui02-run2 tests/ui_02_sale_and_stock.robot

# ST-03 / UI-03
robot -d results/ui03-run2 tests/ui_03_fixed_coupon_order_status.robot

# Execute all three in one run (use this instead of the individual commands when wanted)
robot -d results/all-final-run1 tests

# All three with headless Chrome
robot -d results/all-headless-run1 -v BROWSER:headlesschrome tests
```

Choose the command for the case you want to run. Use a new output folder for each repeat (for example `ui02-run2`), so the previous report and images remain available. A bare filename such as `robot ui_02_sale_and_stock.robot` will not work from this folder because the files are inside `tests/`.

### 4. Execute directly with the main Python (activation optional)

These commands use the root `.venv` explicitly. Set the credentials from step 2 in the same terminal first:

```powershell
& "..\..\.venv\Scripts\python.exe" -m robot -d results/ui01-run3 tests/ui_01_coupon_purchase.robot
& "..\..\.venv\Scripts\python.exe" -m robot -d results/ui02-run3 tests/ui_02_sale_and_stock.robot
& "..\..\.venv\Scripts\python.exe" -m robot -d results/ui03-run3 tests/ui_03_fixed_coupon_order_status.robot
& "..\..\.venv\Scripts\python.exe" -m robot -d results/all-final-run2 tests
```

To check structure without opening a browser or writing result files:

```powershell
& "..\..\.venv\Scripts\python.exe" -m robot --dryrun --output NONE --log NONE --report NONE tests
```

### 5. Open logs and reports

Open the report for the corresponding output directory:

```powershell
Start-Process ".\results\ui02-run2\log.html"
Start-Process ".\results\ui03-run2\report.html"
Start-Process ".\results\all-final-run1\log.html"
Start-Process ".\results\all-final-run1\report.html"
```

`output.xml` holds machine-readable results, `log.html` shows executed keywords and screenshots, and `report.html` shows the summary. `Step Screenshot` saves images into the chosen output folder. Keep images beside the log so its links work.

## Changes aligned with the latest manual cases

- ST-03 step 5 follows the **corrected expected result**: the empty coupon code is refused. The current block cart disables Apply; the test verifies an empty input, disabled Apply, no discount, and total 300. It does not force-click the disabled button.
- ST-03 step 4 clicks the cart's `+` button and waits for quantity 2 and line total 300 before navigating away.
- ST-03 step 7 requires the actual message to name this coupon and say `has already been applied`; exactly one coupon chip and the unchanged 50 discount / 250 total are checked.
- ST-03 step 3 opens Accessories and uses Default sorting (`menu_order`). It checks that selection on each visited page, follows pagination and finds the exact staff-created product at 150 THB. Step 4 clicks its category card. It does not check ascending prices. UI-02 still selects latest first for its Tshirts listing.
- Valid Add to cart submissions wait for the shop's success notice naming the product before navigating to the cart. Invalid quantities still remain available for the case's validation/cart-empty assertions. This addresses the timing failure seen in UI-03 revision 2 run 1.
- ST-02 records the browser's quantity validation message, checks `rangeOverflow` against max 3, and verifies the main cart is empty.
- Product/coupon creation verifies the saved values after reload. Stock management is on, backorders are not allowed, and products are not sold individually.
- Staff order checks verify quantity, unit price, line total, subtotal, discount, and total. Status changes click **Update** and reopen the order to verify the saved status.
- Shared storefront locators support the shop's block markup; they are also used by UI-01. UI-01 now checks the coupon code after Back and the exact receipt/staff quantities and monetary totals, using the same expectations as ST-01. A full regression run is still required after these changes.

Teardown moves only the products/coupons created by that test to Trash and closes both browsers. Created orders remain as test records. A cleanup failure is logged as a warning with its own post ID.

## Verified browser execution results - 25 November 2026

These results were read from the tester's saved `output.xml` files. They are real browser executions, separate from dry runs and local fixture checks.

| Test | Result | Test elapsed (seconds, from XML) | Order | Log | Report |
|---|---|---|---|---|---|
| UI-01 Coupon Purchase | PASS, 1/1 | 67.533 | #1834 | [log](results/ui01-run1/log.html) | [report](results/ui01-run1/report.html) |
| UI-02 Sale Price And Stock Limit | PASS, 1/1 | 63.614 | #1836 | [log](results/ui02-run1/log.html) | [report](results/ui02-run1/report.html) |
| UI-03 Fixed Coupon And Order Status - Default sorting | PASS, 1/1 | 75.969 | #1854 | [log](results/ui03-run1/log.html) | [report](results/ui03-run1/report.html) |

**What the results show:**

- UI-01 verified the percentage coupon, total 360 THB, cart preservation after Back, staff order and stock checks, and Completed status.
- UI-02 verified regular 500 / sale 350, stock-limit rejection, no-result search, removal/re-addition, quantity 2 / total 700 THB, Processing status and remaining stock 1.
- UI-03 verified Default sorting and the exact product at 150 THB, cart + from 1 to 2, empty coupon refusal, discount 50 / total 250, duplicate coupon rejection, coupon removal/re-application, order #1854, and saved Processing / On hold / Cancelled statuses. [Order received](results/ui03-run1/ui03-step09-order-received.png), [Cancelled](results/ui03-run1/ui03-step12-cancelled.png).

The tester renamed `ui03-default-run1` to **`ui03-run1`**. This folder holds the successful Default sorting run; it must not be cited as the earlier Low to high failure. Keep each run's `output.xml`, `log.html`, `report.html` and screenshots together so the log's image links continue working.

Step screenshots are in [UI-01 run 1](results/ui01-run1/), [UI-02 run 1](results/ui02-run1/) and [UI-03 run 1](results/ui03-run1/). UI-01's existing run did not capture a separate step-12 stock image; its stock assertion executed and passed. The script now also captures that stock view and the empty cart after quantity 0 for the next run. The existing UI-01 PASS predates the additional exact receipt/staff totals and coupon-code assertions added during final review; it does not establish their browser-run result.

## Remaining submission checks

1. **Repeatability and the final source:** the table above contains three individual passing runs. UI-01/UI-02 were run before the later shared-keyword fixes, and UI-01 has additional assertions from final review. Run all three together using the final files, then repeat with a new folder. This also verifies the added assertions and collects the additional UI-01 screenshots. Run from this directory with the root environment active and credentials set:

   ```powershell
   robot -d results/all-final-run1 tests
   robot -d results/all-final-run2 tests
   ```

   Keep both runs and update the result summary with their actual outcomes. A dry-run PASS does not establish repeatability.

2. **Manual ST-03 after the scope change:** [current ST-03](../System%20testing/ST-03.md) still has Pending manual results for its Default sorting revision. The System testing owner must execute it by hand, record the tester/date, actual data and results for all 12 steps, and save screenshots under `System testing/screenshots/ST-03-default/`. The automated PASS above is not evidence of a manual execution. The original Low to high manual record remains in history.

3. **Known issue:** [DEF-01](../System%20testing/defects/DEF-01-catalog-price-order.md) remains open. Default sorting does not verify or fix Low to high; the [traceability matrix](../System%20testing/traceability-matrix.md) states this coverage limit. Earlier failing output folders are no longer present, so the report records the values transcribed during their review rather than linking to the successful current `ui03-run1` as defect evidence. The tester has now supplied two manual reproduction screenshots, linked in DEF-01, showing 55, 90, 18 THB with Low to high selected, followed by 16, 18, 150 THB.

4. **Repository contents:** include the `.robot` tests, shared resources, `requirements.txt`, this execution guide, the phase README, and full-run reports/screenshots (or a recording/link) under the group's `project phase 2` folders. The root `.venv` is local and excluded from Git. Commit and push the final source and evidence to the group repository.

The root environment used for the checks has Robot Framework 7.5.1, SeleniumLibrary 6.9.0 and Selenium 4.53.0. Goal comments, stable locators, condition-based waits, independent timestamped data and a one-command full run are already implemented.
# Automated UI tests

Robot Framework + SeleniumLibrary scenarios based on the manual cases in `../System testing/`. Staff and guest customers use separate Chrome sessions. Every run generates unique product and coupon names. Teardown moves the run's own products and coupons to the trash and closes both browsers; created orders remain in the lab shop.

## Setup (Windows PowerShell)

From the repository root:

```powershell
cd "project phase 2/UI testing"
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

Verified with Python 3.13.12, Robot Framework 7.5.1, SeleniumLibrary 6.9.0 and Selenium 4.53.0. Chrome must be installed. The default shop URL and page locators are in `resources/locators.resource`.

Set credentials in the same PowerShell session. Use the group's **wp-admin password**, not its Shop API password:

```powershell
$env:SHOP_USER = Read-Host "Shop username"
$shopPassword = Read-Host "wp-admin password" -AsSecureString
$env:SHOP_STAFF_PASSWORD = [System.Net.NetworkCredential]::new("", $shopPassword).Password
Remove-Variable shopPassword
```

## Run one scenario

```powershell
robot -d results/ui01-new-run tests/ui_01_coupon_purchase.robot
robot -d results/ui02-new-run tests/ui_02_sale_and_stock.robot
robot -d results/ui03-new-run tests/ui_03_fixed_coupon_order_status.robot
```

Choose the command for the desired case. Use a new output directory for each run to preserve earlier evidence. Each directory contains `output.xml`, `log.html`, `report.html` and screenshots. Open the HTML files locally in a browser.

For a syntax and keyword check without opening a browser or creating shop data:

```powershell
robot --dryrun --output NONE --log NONE --report NONE tests/ui_01_coupon_purchase.robot
```

A passing dry run does not establish that a browser scenario passes.

## Current verification status (19 November 2026)

| Case | Actual browser result | Evidence / remaining work |
| --- | --- | --- |
| UI-01 / ST-01: coupon purchase | PASS in two user-run browser executions; checked against `output.xml` | [First passing report](results/ui01-pass-1173/report.html), [second passing report](results/ui01-run2/report.html). Coupon discount 40 THB, total 360 THB, Processing then Completed, stock 8 before and after completion. |
| UI-02 / ST-02: sale price and stock | FAIL in the latest user-run execution | Product creation passed; category listing wait for `css:ul.products li.product` timed out. Remaining steps are unverified. Debug reports are kept locally. |
| UI-03 / ST-03: fixed coupon and order status | Not run | Browser execution and evidence still required. |

## Files

- `tests/`: the three automated scenarios.
- `resources/common.resource`: browser setup, run IDs, screenshots and teardown.
- `resources/staff.resource`: product, coupon, order and inventory actions in wp-admin.
- `resources/customer.resource`: storefront, cart and checkout actions and checks.
- `resources/locators.resource`: shared page locators and shop URL.
- `results/`: preserved browser-run evidence. The `.venv` directory is ignored by Git.
