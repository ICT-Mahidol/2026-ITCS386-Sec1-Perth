// The realistic shopper journey that every Group 8 load test runs.
// Store API only, no login, and never a checkout: orders would stay on the shared server.
import http from 'k6/http';
import { check, group, sleep } from 'k6';

const SHOP = (__ENV.SHOP_BASE_URL || 'http://157.85.102.236/shop').replace(/\/$/, '');
export const STORE_API = `${SHOP}/wp-json/wc/store/v1`;

const JSON_HEADERS = { 'Content-Type': 'application/json' };
const SEARCH_TERMS = ['hoodie', 'beanie', 'cap', 'belt', 'polo', 'album', 'shirt', 'sunglasses'];

// Think time: a real shopper reads the page before the next click.
function think(min = 1, max = 3) {
  sleep(min + Math.random() * (max - min));
}

function pick(list) {
  return list[Math.floor(Math.random() * list.length)];
}

function jsonOrNull(res) {
  try {
    return res.json();
  } catch (e) {
    return null;
  }
}

// Runs once in setup(): the demo simple products and the categories the journey picks from.
// Products made by groups (names starting with G and two digits) are skipped.
export function loadCatalog() {
  let products = [];
  for (let page = 1; page <= 3; page++) {
    const res = http.get(
      `${STORE_API}/products?per_page=100&page=${page}&orderby=date&order=asc&type=simple`,
      { tags: { name: 'setup' } },
    );
    const batch = jsonOrNull(res) || [];
    products = products.concat(batch);
    if (batch.length < 100) break;
  }

  const categoriesRes = http.get(`${STORE_API}/products/categories`, { tags: { name: 'setup' } });
  const categories = jsonOrNull(categoriesRes) || [];

  const productIds = products
    .filter((p) => p.is_purchasable && p.is_in_stock && !/^G\d\d/i.test(p.name))
    .map((p) => p.id);
  const categoryIds = categories
    .filter((c) => c.count > 0 && c.slug !== 'uncategorized')
    .map((c) => c.id);

  if (productIds.length === 0 || categoryIds.length === 0) {
    throw new Error(`setup found ${productIds.length} products and ${categoryIds.length} categories`);
  }
  return { productIds, categoryIds };
}

// Each virtual user keeps its own cart (its own Cart-Token) for the whole test.
let cartToken = null;

function ensureCart() {
  if (cartToken) return;
  const res = http.get(`${STORE_API}/cart`, { tags: { name: 'get_cart' } });
  check(res, { 'cart: new Cart-Token received': (r) => r.status === 200 && !!r.headers['Cart-Token'] });
  cartToken = res.headers['Cart-Token'] || null;
}

function cartParams(name) {
  return { headers: Object.assign({ 'Cart-Token': cartToken }, JSON_HEADERS), tags: { name } };
}

export function shopperJourney(catalog) {
  ensureCart();

  group('browse', () => {
    const page = 1 + Math.floor(Math.random() * 3);
    const res = http.get(`${STORE_API}/products?per_page=12&page=${page}`, { tags: { name: 'browse' } });
    check(res, { 'browse: 200 with a list': (r) => r.status === 200 && Array.isArray(jsonOrNull(r)) });
  });
  think();

  group('category', () => {
    const categoryId = pick(catalog.categoryIds);
    const res = http.get(`${STORE_API}/products?category=${categoryId}&per_page=12`, { tags: { name: 'category' } });
    check(res, { 'category: 200 with a list': (r) => r.status === 200 && Array.isArray(jsonOrNull(r)) });
  });
  think();

  group('search', () => {
    const term = pick(SEARCH_TERMS);
    const res = http.get(`${STORE_API}/products?search=${term}&per_page=12`, { tags: { name: 'search' } });
    check(res, { 'search: 200 with a list': (r) => r.status === 200 && Array.isArray(jsonOrNull(r)) });
  });
  think();

  const productId = pick(catalog.productIds);
  group('product', () => {
    const res = http.get(`${STORE_API}/products/${productId}`, { tags: { name: 'product' } });
    check(res, { 'product: 200, the right product': (r) => r.status === 200 && (jsonOrNull(r) || {}).id === productId });
  });
  think(2, 4);

  if (!cartToken) return;
  group('cart', () => {
    const add = http.post(
      `${STORE_API}/cart/add-item`,
      JSON.stringify({ id: productId, quantity: 1 }),
      cartParams('add_item'),
    );
    const added = jsonOrNull(add) || {};
    const item = (added.items || []).find((i) => i.id === productId);
    check(add, { 'add: item is in the cart': (r) => (r.status === 200 || r.status === 201) && item !== undefined });
    if (!item) return;

    think(1, 2);
    const remove = http.post(
      `${STORE_API}/cart/remove-item`,
      JSON.stringify({ key: item.key }),
      cartParams('remove_item'),
    );
    const after = jsonOrNull(remove) || {};
    check(remove, {
      'remove: item is gone': (r) => r.status === 200 && !(after.items || []).some((i) => i.key === item.key),
    });
  });
  think();
}
