"""Suite 2: POST {Store API}/cart/add-item — add to cart (changes data).

Input space partitioning (see README, Suite 2), base choice coverage:
    C1 product   : *purchasable simple* | does not exist | variable, no variation | out of stock
    C2 quantity  : negative | zero | *1 to stock* | above stock
    C3 cart auth : *own Cart-Token* | no Cart-Token and no Nonce
Base = (purchasable, 1, own token): 1 + 3 + 3 + 1 = 8 tests, plus the boundary quantity = stock (T9).
Expected codes come from the guide's status table (section 6).
"""
import pytest

MISSING_PRODUCT_ID = 999999999


def product_id_for(request, store, kind):
    if kind == "base":
        return request.getfixturevalue("base_product")["id"]
    if kind == "variable":
        return request.getfixturevalue("variable_product")["id"]
    if kind == "out_of_stock":
        return request.getfixturevalue("out_of_stock_product")["id"]
    if kind == "missing":
        check = store.get(f"/products/{MISSING_PRODUCT_ID}")
        assert check.status_code == 404, "the 'missing' product id exists on the server; pick another"
        return MISSING_PRODUCT_ID
    raise ValueError(kind)


# Goal (T1, base choice): a purchasable product, quantity 1 and our own cart token puts exactly 1 item in the cart.
def test_t1_base_choice_is_added(cart, base_product):
    res = cart.add(base_product["id"], 1)
    assert res.status_code in (200, 201), res.text
    body = res.json()
    assert body["items_count"] == 1
    assert len(body["items"]) == 1
    item = body["items"][0]
    assert item["id"] == base_product["id"]
    assert item["quantity"] == 1
    assert body["totals"]["total_items"] == "19900"
    assert body["totals"]["currency_code"] == "THB"


# Goal (T2-T7): a request with one invalid block is refused with 400 and leaves the cart empty.
@pytest.mark.parametrize(
    "kind, quantity",
    [
        pytest.param("missing", 1, id="T2-product-does-not-exist"),
        pytest.param("variable", 1, id="T3-variable-no-variation"),
        pytest.param("out_of_stock", 1, id="T4-out-of-stock"),
        pytest.param("base", -1, id="T5-quantity-negative"),
        pytest.param("base", 0, id="T6-quantity-zero"),
        pytest.param("base", 51, id="T7-quantity-above-stock"),
    ],
)
def test_refused_request_leaves_cart_empty(request, store, cart, kind, quantity):
    product_id = product_id_for(request, store, kind)
    res = cart.add(product_id, quantity)
    assert res.status_code == 400, res.text
    error = res.json()
    assert isinstance(error["code"], str) and error["code"]
    assert error["data"]["status"] == 400
    assert cart.items_count() == 0


# Goal (T8): without a Cart-Token and without a Nonce the shop refuses to change any cart.
def test_t8_no_cart_token_is_refused(store, base_product):
    res = store.post("/cart/add-item", json={"id": base_product["id"], "quantity": 1})
    assert res.status_code == 401, res.text
    assert res.json()["code"] == "woocommerce_rest_missing_nonce"


# Goal (T9, boundary): a quantity exactly equal to the stock (50) is still accepted.
def test_t9_quantity_equal_to_stock_is_added(cart, base_product):
    res = cart.add(base_product["id"], 50)
    assert res.status_code in (200, 201), res.text
    body = res.json()
    assert body["items"][0]["id"] == base_product["id"]
    assert body["items"][0]["quantity"] == 50
