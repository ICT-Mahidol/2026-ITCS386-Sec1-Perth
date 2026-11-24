*** Settings ***
Documentation     Every locator the UI tests use, kept in one place.
...               Classic WordPress admin and the shop's block storefront/cart/checkout.
...               Based on the current System testing cases and the shop HTML checked on 25 November 2026.

*** Variables ***
${SHOP}                    http://157.85.102.236/shop

# --- wp-admin: login ---
${LOGIN_USER}              id:user_login
${LOGIN_PASSWORD}          id:user_pass
${LOGIN_SUBMIT}            id:wp-submit
${ADMIN_BAR}               id:wpadminbar
${ADMIN_NOTICE}            css:#message.updated, div.notice-success

# --- wp-admin: product editor ---
${PRODUCT_TITLE}           id:title
${PRODUCT_REGULAR_PRICE}   id:_regular_price
${PRODUCT_SALE_PRICE}      id:_sale_price
${INVENTORY_TAB}           css:li.inventory_options > a
${MANAGE_STOCK}            id:_manage_stock
${STOCK_QUANTITY}          id:_stock
${BACKORDERS_GROUP}        _backorders
${SOLD_INDIVIDUALLY}       id:_sold_individually
${PUBLISH}                 id:publish
${MOVE_TO_TRASH}           css:#delete-action a.submitdelete

# --- wp-admin: coupon editor ---
${COUPON_CODE_FIELD}       id:title
${COUPON_TYPE}             id:discount_type
${COUPON_AMOUNT}           id:coupon_amount

# --- wp-admin: order editor ---
# Confirmed in ST-02 step 10: orders open at admin.php?page=wc-orders&action=edit&id=<id> (HPOS).
${ORDER_EDIT_URL}          ${SHOP}/wp-admin/admin.php?page=wc-orders&action=edit&id=
${ORDER_STATUS}            id:order_status
${ORDER_SAVE}              css:button[name="save"]
${ORDER_ITEMS}             id:order_line_items
${ORDER_COUPONS}           css:.wc-used-coupons

# --- storefront ---
${LOADING_LAYER}           css:.blockUI.blockOverlay, .wc-block-components-loading-mask, .wc-block-components-skeleton__element
${PRODUCT_NAME_H1}         css:main h1.wp-block-post-title, h1.product_title
${PRODUCT_PRICE}           xpath:(//main//div[contains(@class,"wp-block-woocommerce-product-price")][not(ancestor::li)] | //div[contains(@class,"summary")]//p[contains(@class,"price")])[1]
${PRODUCT_IN_STOCK}        css:main p.stock.in-stock
${QUANTITY_INPUT}          css:form.cart input.qty
${ADD_TO_CART}             css:form.cart button[name="add-to-cart"]
${ADD_TO_CART_SUCCESS}     css:.woocommerce-message, .wc-block-components-notice-banner.is-success
${NO_PRODUCTS_FOUND}       css:.woocommerce-info, .woocommerce-no-products-found
# Listing cards are block markup on this shop: li.wc-block-product.product > h2.wp-block-post-title > a
${PRODUCT_CARDS}           css:main li.product
${CATALOG_ORDER}           css:select[name="orderby"]
${CATALOG_NEXT}            css:main a.wp-block-query-pagination-next

# --- cart (block cart; confirmed on the shop's cart page in ST-02 step 6) ---
${CART_EMPTY_TEXT}         Your cart is currently empty!
${CART_EMPTY}              xpath://main//*[self::h1 or self::h2 or self::p][normalize-space()="Your cart is currently empty!"]
${CART_PRODUCT_NAME}       css:.wc-block-cart-items a.wc-block-components-product-name
${CART_QUANTITY}           css:.wc-block-cart-items input.wc-block-components-quantity-selector__input
${CART_PLUS}               css:.wc-block-cart-items button.wc-block-components-quantity-selector__button--plus
${REMOVE_ITEM}             css:.wc-block-cart-items button.wc-block-cart-item__remove-link
${CART_LINE_TOTAL}         css:.wc-block-cart-items td.wc-block-cart-item__total .wc-block-formatted-money-amount
${CART_TOTAL}              css:.wc-block-components-totals-footer-item .wc-block-components-totals-item__value
${CART_COUPON_CHIPS}       css:.wc-block-components-totals-discount__coupon-list .wc-block-components-chip
# Coupon panel (block cart; confirmed in ST-03 step 5). Apply is disabled while the code box is empty.
${COUPON_PANEL_TOGGLE}     css:.wc-block-components-totals-coupon .wc-block-components-panel__button
${COUPON_INPUT}            id:wc-block-components-totals-coupon__input-coupon
${APPLY_COUPON}            css:.wc-block-components-totals-coupon__button
${REMOVE_COUPON}           css:.wc-block-components-chip__remove
${COUPON_ERROR}            css:.wc-block-components-totals-coupon .wc-block-components-validation-error, .wc-block-components-notice-banner.is-error
${CART_DISCOUNT}           css:.wc-block-components-totals-discount .wc-block-components-totals-item__value

# --- checkout (block checkout; confirmed on the shop's checkout page in ST-02 step 9) ---
${BILLING_EMAIL}           id:email
${BILLING_FIRST_NAME}      id:billing-first_name
${BILLING_LAST_NAME}       id:billing-last_name
${BILLING_COUNTRY}         id:billing-country
${BILLING_ADDRESS}         id:billing-address_1
${BILLING_CITY}            id:billing-city
${BILLING_STATE}           id:billing-state
${BILLING_POSTCODE}        id:billing-postcode
${BILLING_PHONE}           id:billing-phone
${PAY_CASH_ON_DELIVERY}    id:radio-control-wc-payment-method-options-cod
${PLACE_ORDER}             css:button.wc-block-components-checkout-place-order-button
# Order received page (block order confirmation; confirmed in ST-02 step 9): <li> with text "Order #: 1802"
${ORDER_NUMBER}            xpath://li[contains(@class,"wc-block-order-confirmation-summary-list-item")][contains(normalize-space(),"Order #")]
${ORDER_RECEIVED_DETAILS}  css:table.wc-block-order-confirmation-totals__table, .woocommerce-order-details
