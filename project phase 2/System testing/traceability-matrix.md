# Requirement traceability matrix

Features from the shop's API guide (§3 "What the application can do"), with the steps of each system test case that cover them.

| Feature (guide) | Side | ST-01 | ST-02 | ST-03 |
|---|---|---|---|---|
| Browse catalog (shop listing, sorting) | Customer | step 3 | | step 3 |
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

## Automated UI tests

| System test case | Automated UI test |
|---|---|
| ST-01 | UI-01 Coupon Purchase |
| ST-02 | UI-02 Sale Price And Stock Limit |
| ST-03 | UI-03 Fixed Coupon And Order Status |
