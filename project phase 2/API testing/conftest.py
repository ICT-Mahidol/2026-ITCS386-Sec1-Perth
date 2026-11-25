"""Shared fixtures for the Group 8 API tests of the WooCommerce shop.

The group login is read from environment variables, never from a file:
    SHOP_USER          group username, e.g. itcs386-g08
    SHOP_API_PASSWORD  the Shop API password (WordPress Application Password)
"""
import os
import uuid
from datetime import datetime

import pytest
import requests

SHOP = os.environ.get("SHOP_BASE_URL", "http://157.85.102.236/shop").rstrip("/")
STORE_API = f"{SHOP}/wp-json/wc/store/v1"
ADMIN_API = f"{SHOP}/wp-json/wc/v3"
TIMEOUT = 30

# Settings of the base test product (Admin API prices are plain baht strings).
BASE_PRODUCT = {
    "type": "simple",
    "status": "publish",
    "regular_price": "199",
    "manage_stock": True,
    "stock_quantity": 50,
    "backorders": "no",
    "sold_individually": False,
}


class Api(requests.Session):
    """A session that puts the API base URL in front of each path."""

    def __init__(self, base_url, auth=None):
        super().__init__()
        self.base_url = base_url
        self.auth = auth

    def request(self, method, url, *args, **kwargs):
        kwargs.setdefault("timeout", TIMEOUT)
        return super().request(method, self.base_url + url, *args, **kwargs)


def admin_credentials():
    user = os.environ.get("SHOP_USER")
    password = os.environ.get("SHOP_API_PASSWORD")
    if not user or not password:
        pytest.fail(
            "Set the SHOP_USER and SHOP_API_PASSWORD environment variables first.",
            pytrace=False,
        )
    return user, password


@pytest.fixture(scope="session")
def admin():
    """Admin REST API session, logged in with the group's Shop API password."""
    with Api(ADMIN_API, auth=admin_credentials()) as session:
        yield session


@pytest.fixture
def store():
    """A fresh Store API session for every test, so carts never mix."""
    with Api(STORE_API) as session:
        yield session


@pytest.fixture
def run_id():
    """Date-time plus a short random suffix, unique for every test."""
    return datetime.now().strftime("%Y%m%d-%H%M%S") + "-" + uuid.uuid4().hex[:6]


@pytest.fixture
def created_products(admin):
    """Track this test's products and check that cleanup succeeds."""
    ids = []
    yield ids
    failures = []
    for product_id in dict.fromkeys(ids):
        res = admin.delete(f"/products/{product_id}", params={"force": "true"})
        if res.status_code not in (200, 204):
            failures.append(f"product {product_id}: HTTP {res.status_code}")
    if failures:
        pytest.fail("Could not delete test products: " + ", ".join(failures), pytrace=False)


@pytest.fixture
def make_product(admin, run_id, created_products):
    """Create a G08 product (base settings + overrides) and delete it after the test."""

    def _make(label="Product", **overrides):
        payload = {**BASE_PRODUCT, "name": f"G08 API {label} {run_id}", **overrides}
        res = admin.post("/products", json=payload)
        assert res.status_code == 201, f"could not create test product: {res.status_code} {res.text}"
        product = res.json()
        created_products.append(product["id"])
        return product

    return _make


@pytest.fixture
def base_product(make_product):
    """Simple, published, 199 THB, stock management on, stock 50, no backorders."""
    return make_product("Cart")


@pytest.fixture
def out_of_stock_product(make_product):
    """Same as the base product, but with stock 0."""
    return make_product("OutOfStock", stock_quantity=0)


@pytest.fixture
def variable_product(admin, run_id, created_products):
    """Our own variable product with one variation (size M)."""
    payload = {
        "name": f"G08 API Var {run_id}",
        "type": "variable",
        "status": "publish",
        "attributes": [{"name": "Size", "options": ["M"], "variation": True, "visible": True}],
    }
    res = admin.post("/products", json=payload)
    assert res.status_code == 201, f"could not create variable product: {res.status_code} {res.text}"
    product = res.json()
    created_products.append(product["id"])
    variation = admin.post(
        f"/products/{product['id']}/variations",
        json={"regular_price": "199", "attributes": [{"name": "Size", "option": "M"}]},
    )
    assert variation.status_code == 201, f"could not create variation: {variation.status_code} {variation.text}"
    return product


class Cart:
    """One shopper's cart, identified by its own Cart-Token."""

    def __init__(self, store, token):
        self.store = store
        self.token = token

    @property
    def headers(self):
        return {"Cart-Token": self.token}

    def add(self, product_id, quantity):
        return self.store.post(
            "/cart/add-item", json={"id": product_id, "quantity": quantity}, headers=self.headers
        )

    def get(self):
        return self.store.get("/cart", headers=self.headers)

    def items_count(self):
        res = self.get()
        assert res.status_code == 200, res.text
        return res.json()["items_count"]


@pytest.fixture
def cart(store):
    """A new, empty cart: GET /cart returns a new Cart-Token in the response headers."""
    res = store.get("/cart")
    assert res.status_code == 200, res.text
    token = res.headers.get("Cart-Token")
    assert token, "GET /cart did not return a Cart-Token header"
    return Cart(store, token)
