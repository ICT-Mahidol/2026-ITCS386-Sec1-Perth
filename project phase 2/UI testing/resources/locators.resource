*** Settings ***
Documentation     Every locator the UI tests use, kept in one place.
...               WordPress uses the classic admin editor; the storefront uses WooCommerce Blocks.
...               Cart and checkout locators were checked against the rendered shop DOM.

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
${INVENTORY_TAB}           css:a[href="#inventory_product_data"]
${MANAGE_STOCK}            id:_manage_stock
${STOCK_QUANTITY}          id:_stock
${BACKORDERS_GROUP}        _backorders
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
${LOADING_LAYER}           css:.blockUI.blockOverlay
${PRODUCT_NAME_H1}         xpath://h1
${PRODUCT_PRICE}           xpath:(//div[contains(concat(' ',normalize-space(@class),' '),' wp-block-woocommerce-product-price ')][not(ancestor::li)] | //div[contains(concat(' ',normalize-space(@class),' '),' summary ')]//*[contains(concat(' ',normalize-space(@class),' '),' price ')])[1]
${PRODUCT_IN_STOCK}        css:p.stock.in-stock
${QUANTITY_INPUT}          css:form.cart input.qty
${ADD_TO_CART}             css:form.cart button[name="add-to-cart"]
${ADD_TO_CART_SUCCESS}     css:.woocommerce-message, .wc-block-components-notice-banner.is-success
${NO_PRODUCTS_FOUND}       css:.woocommerce-info, .woocommerce-no-products-found
# Listing cards are block markup on this shop: li.wc-block-product.product > h2.wp-block-post-title > a
${PRODUCT_CARDS}           css:main li.product
${CATALOG_ORDER}           css:select[name="orderby"]
${CATALOG_NEXT}            css:main a.wp-block-query-pagination-next

# --- cart ---
${CART_FORM}               css:.wc-block-cart-items, form.woocommerce-cart-form
${CART_QUANTITY}           css:.wc-block-cart-items .wc-block-components-quantity-selector__input, form.woocommerce-cart-form input.qty
${UPDATE_CART}             css:button[name="update_cart"]
${REMOVE_ITEM}             css:.wc-block-cart-item__remove-link, form.woocommerce-cart-form a.remove
${CART_EMPTY}              css:.wc-block-cart__empty-cart__title, .cart-empty, .wc-empty-cart-message
${COUPON_EXPAND}           css:.wc-block-components-totals-coupon [role="button"][aria-expanded="false"]
${COUPON_INPUT}            css:#wc-block-components-totals-coupon__input-coupon, #coupon_code
${APPLY_COUPON}            css:button.wc-block-components-totals-coupon__button, button[name="apply_coupon"]
${REMOVE_COUPON}           css:.wc-block-components-totals-discount .wc-block-components-chip__remove, a.woocommerce-remove-coupon
${COUPON_ERROR}            css:#validate-error-coupon, .woocommerce-error, .coupon-error-notice
${CART_SUBTOTAL}           css:.wc-block-cart-item__total .wc-block-formatted-money-amount, .cart_totals .cart-subtotal .amount
${CART_DISCOUNT}           css:.wc-block-components-totals-discount > .wc-block-components-totals-item__value, .cart_totals .cart-discount .amount
${CART_TOTAL}              css:.wc-block-components-totals-footer-item .wc-block-components-totals-item__value, .cart_totals .order-total .amount
${APPLIED_COUPONS}         css:.wc-block-components-totals-discount__coupon-list, .cart-discount

# --- checkout ---
${BILLING_FIRST_NAME}      id:billing-first_name
${BILLING_LAST_NAME}       id:billing-last_name
${BILLING_COUNTRY}         id:billing-country
${BILLING_ADDRESS}         id:billing-address_1
${BILLING_CITY}            id:billing-city
${BILLING_STATE}           id:billing-state
${BILLING_POSTCODE}        id:billing-postcode
${BILLING_PHONE}           id:billing-phone
${BILLING_EMAIL}           id:email
${PAY_CASH_ON_DELIVERY}    id:radio-control-wc-payment-method-options-cod
${PLACE_ORDER}             css:button.wc-block-components-checkout-place-order-button, #place_order
${ORDER_RECEIVED_HEADING}  xpath://h1[normalize-space()="Order received"]
${ORDER_DETAILS}           css:table.wc-block-order-confirmation-totals__table, .woocommerce-order-details
