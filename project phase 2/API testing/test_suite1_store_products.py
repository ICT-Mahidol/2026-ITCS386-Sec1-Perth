"""Suite 1: GET {Store API}/products — list and search products.

Input space partitioning (see README, Suite 1):
    C1 search   : none | matches our G08 product | matches nothing
    C2 per_page : below 1 (0) | 1 to 100 (5) | above 100 (101)
    C3 sorting  : default | product ID descending
Pair-wise coverage gives T1-T9; T10-T12 test sorting and the page-size boundaries directly.
"""
import pytest

INVALID_PARAM = "rest_invalid_param"


@pytest.fixture
def marker(run_id):
    """A single word that only our products contain, so search results are ours alone."""
    return "g08s1" + run_id.replace("-", "")


@pytest.fixture
def our_product(make_product, marker):
    return make_product(name=f"G08 Search {marker}", regular_price="199")


def build_params(request, marker, search, per_page, sorting):
    params = {"per_page": per_page}
    if search == "ours":
        request.getfixturevalue("our_product")
        params["search"] = marker
    elif search == "nothing":
        params["search"] = f"G08nothing{marker}"
    if sorting == "id_desc":
        params.update(orderby="id", order="desc")
    return params


# Goal: a page size outside 1-100 is refused with 400, whatever the search and sorting (T1, T3, T4, T6, T7, T9).
@pytest.mark.parametrize(
    "search, per_page, sorting",
    [
        pytest.param("none", 0, "default", id="T1-none-0-default"),
        pytest.param("none", 101, "default", id="T3-none-101-default"),
        pytest.param("ours", 0, "id_desc", id="T4-ours-0-id_desc"),
        pytest.param("ours", 101, "id_desc", id="T6-ours-101-id_desc"),
        pytest.param("nothing", 0, "default", id="T7-nothing-0-default"),
        pytest.param("nothing", 101, "id_desc", id="T9-nothing-101-id_desc"),
    ],
)
def test_invalid_page_size_is_refused(store, request, marker, search, per_page, sorting):
    res = store.get("/products", params=build_params(request, marker, search, per_page, sorting))
    assert res.status_code == 400, res.text
    assert res.json()["code"] == INVALID_PARAM


# Goal (T2): without a search term, return exactly our two products in descending ID order.
def test_t2_sorts_own_products_by_id(store, request, marker, make_product):
    product_ids = [make_product(label)["id"] for label in ("Catalog A", "Catalog B")]
    params = build_params(request, marker, "none", 5, "id_desc")
    params["include"] = ",".join(str(product_id) for product_id in product_ids)
    res = store.get("/products", params=params)
    assert res.status_code == 200, res.text
    assert [product["id"] for product in res.json()] == sorted(product_ids, reverse=True)


# Goal (T5): searching our unique marker finds exactly our product, with its price in the smallest unit.
def test_t5_search_finds_our_product(store, request, marker, our_product):
    res = store.get("/products", params=build_params(request, marker, "ours", 5, "default"))
    assert res.status_code == 200, res.text
    products = res.json()
    assert len(products) == 1
    assert products[0]["id"] == our_product["id"]
    assert products[0]["name"] == our_product["name"]
    assert products[0]["prices"]["price"] == "19900"
    assert products[0]["prices"]["currency_code"] == "THB"
    assert products[0]["prices"]["currency_minor_unit"] == 2


# Goal (T8): a search that matches nothing is not an error: 200 with an empty list.
def test_t8_search_without_match_returns_empty_list(store, request, marker):
    res = store.get("/products", params=build_params(request, marker, "nothing", 5, "id_desc"))
    assert res.status_code == 200, res.text
    assert res.json() == []


# Goal (T10): price sorting really orders products: three of ours (300, 100, 200 THB) come back as 100, 200, 300.
def test_t10_price_sorting_orders_our_products(store, make_product, marker):
    for price in ("300", "100", "200"):
        make_product(name=f"G08 Sort {price} {marker}", regular_price=price)
    res = store.get(
        "/products", params={"search": marker, "orderby": "price", "order": "asc", "per_page": 10}
    )
    assert res.status_code == 200, res.text
    products = res.json()
    assert len(products) == 3
    assert [p["prices"]["price"] for p in products] == ["10000", "20000", "30000"]


# Goal (T11, T12): the valid page-size boundaries 1 and 100 are accepted and respected.
@pytest.mark.parametrize(
    "per_page, expected_count",
    [
        pytest.param(1, 1, id="T11-per_page-1"),
        pytest.param(100, 2, id="T12-per_page-100"),
    ],
)
def test_page_size_boundaries_are_accepted(store, make_product, per_page, expected_count):
    product_ids = {make_product(label)["id"] for label in ("Page A", "Page B")}
    include = ",".join(str(product_id) for product_id in sorted(product_ids))
    res = store.get("/products", params={"per_page": per_page, "include": include})
    assert res.status_code == 200, res.text
    products = res.json()
    assert len(products) == expected_count
    returned_ids = {product["id"] for product in products}
    assert len(returned_ids) == expected_count
    assert returned_ids <= product_ids
