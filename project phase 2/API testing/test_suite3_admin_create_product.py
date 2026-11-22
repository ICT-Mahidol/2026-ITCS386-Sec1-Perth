"""Suite 3: POST {Admin API}/products — staff create a product (creates data).

Input space partitioning (see README, Suite 3), base choice coverage:
    C1 login          : *group user + Shop API password* | none | wrong password
    C2 regular_price  : negative | zero | *positive* | not a number
    C3 stock_quantity : negative | zero | *positive*
    C4 type           : *valid* | invalid
Base = (login, "199", 50, "simple"): 1 + 2 + 3 + 2 + 1 = 9 tests.
Every product that gets created, even by a request we expected to be refused, is deleted afterwards.
"""
import pytest
import requests

from conftest import ADMIN_API, BASE_PRODUCT, TIMEOUT, admin_credentials


def payload(run_id, label, **overrides):
    return {**BASE_PRODUCT, "name": f"G08 API S3 {label} {run_id}", **overrides}


def post_product(body, auth):
    return requests.post(f"{ADMIN_API}/products", json=body, auth=auth, timeout=TIMEOUT)


def keep_for_cleanup(res, created_products):
    if res.status_code in (200, 201):
        created_products.append(res.json()["id"])


def products_named(admin, name):
    res = admin.get("/products", params={"search": name, "status": "any", "per_page": 100})
    assert res.status_code == 200, res.text
    return [p for p in res.json() if p["name"] == name]


# Goal (T1, base choice): a valid login and valid fields create the product with the values we sent.
def test_t1_base_choice_creates_product(run_id, created_products):
    body = payload(run_id, "Base")
    res = post_product(body, admin_credentials())
    keep_for_cleanup(res, created_products)
    assert res.status_code == 201, res.text
    product = res.json()
    assert product["name"] == body["name"]
    assert product["regular_price"] == "199"
    assert product["stock_quantity"] == 50
    assert product["stock_status"] == "instock"


# Goal (T2, T3): without a valid login the request is refused with 401 and no product is created.
@pytest.mark.parametrize(
    "auth_kind",
    [pytest.param("none", id="T2-no-login"), pytest.param("wrong", id="T3-wrong-password")],
)
def test_bad_login_is_refused(admin, run_id, created_products, auth_kind):
    body = payload(run_id, f"Login-{auth_kind}")
    auth = None if auth_kind == "none" else (admin_credentials()[0], "wrong-password")
    res = post_product(body, auth)
    keep_for_cleanup(res, created_products)
    assert res.status_code == 401, res.text
    error = res.json()
    assert isinstance(error["code"], str) and error["code"]
    assert error["data"]["status"] == 401
    leftovers = products_named(admin, body["name"])
    created_products.extend(p["id"] for p in leftovers)
    assert leftovers == []


# Goal (T9): an unsupported product type is refused with 400 and no product is created.
def test_t9_invalid_product_type_is_refused(admin, run_id, created_products):
    body = payload(run_id, "Invalid", type="banana")
    res = post_product(body, admin_credentials())
    keep_for_cleanup(res, created_products)
    assert res.status_code == 400, f"expected 400, got {res.status_code}: {res.text}"
    assert res.json()["code"] == "rest_invalid_param"
    leftovers = products_named(admin, body["name"])
    created_products.extend(p["id"] for p in leftovers)
    assert leftovers == []


# Goal (T4-T8): check the stored price or stock fields after WooCommerce creates the product.
# WooCommerce formats the price string, preserving a minus sign and removing letters.
@pytest.mark.parametrize(
    "overrides, expected",
    [
        # T4 checks that the create response preserves the negative sign.
        pytest.param({"regular_price": "-100"}, {"regular_price": "-100"}, id="T4-price-negative"),
        pytest.param({"regular_price": "0"}, {"regular_price": "0"}, id="T5-price-zero"),
        pytest.param(
            {"regular_price": "abc"},
            {"regular_price": "", "purchasable": False},
            id="T6-price-not-a-number",
        ),
        pytest.param(
            {"stock_quantity": -5},
            {"stock_quantity": -5, "stock_status": "outofstock"},
            id="T7-stock-negative",
        ),
        pytest.param(
            {"stock_quantity": 0},
            {"stock_quantity": 0, "stock_status": "outofstock"},
            id="T8-stock-zero",
        ),
    ],
)
def test_accepted_edge_values(run_id, created_products, overrides, expected):
    body = payload(run_id, "Edge", **overrides)
    res = post_product(body, admin_credentials())
    keep_for_cleanup(res, created_products)
    assert res.status_code == 201, res.text
    product = res.json()
    assert product["name"] == body["name"]
    for field, value in expected.items():
        assert product[field] == value, f"{field}: expected {value!r}, got {product[field]!r}"
