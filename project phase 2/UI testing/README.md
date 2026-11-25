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
