*** Settings ***
Documentation     Every locator the UI tests use, kept in one place.
...               They assume the classic WordPress admin screens and the classic (shortcode)
...               cart and checkout pages. Check each one in the browser's DevTools Console
...               while running the system test case by hand, and fix it here only.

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
${PUBLISH}                 id:publish
${MOVE_TO_TRASH}           css:#delete-action a.submitdelete

# --- wp-admin: coupon editor ---
${COUPON_CODE_FIELD}       id:title
${COUPON_TYPE}             id:discount_type
${COUPON_AMOUNT}           id:coupon_amount

# --- wp-admin: order editor ---
# With HPOS orders open at admin.php?page=wc-orders&action=edit&id=<id>.
# Without HPOS use ${SHOP}/wp-admin/post.php?action=edit&post= instead.
${ORDER_EDIT_URL}          ${SHOP}/wp-admin/admin.php?page=wc-orders&action=edit&id=
${ORDER_STATUS}            id:order_status
${ORDER_SAVE}              css:button[name="save"]
${ORDER_ITEMS}             id:order_line_items
${ORDER_COUPONS}           css:.wc-used-coupons

# --- storefront ---
${LOADING_LAYER}           css:.blockUI.blockOverlay
${PRODUCT_NAME_H1}         css:h1.product_title
${PRODUCT_PRICE}           css:.summary .price
${PRODUCT_IN_STOCK}        css:.summary .stock.in-stock
${QUANTITY_INPUT}          css:form.cart input.qty
${ADD_TO_CART}             css:form.cart button[name="add-to-cart"]
${NO_PRODUCTS_FOUND}       css:.woocommerce-info, .woocommerce-no-products-found
${PRODUCT_CARDS}           css:ul.products li.product

# --- cart ---
${CART_FORM}               css:form.woocommerce-cart-form
${CART_QUANTITY}           css:form.woocommerce-cart-form input.qty
${UPDATE_CART}             css:button[name="update_cart"]
${REMOVE_ITEM}             css:form.woocommerce-cart-form a.remove
${CART_EMPTY}              css:.cart-empty, .wc-empty-cart-message
${COUPON_INPUT}            id:coupon_code
${APPLY_COUPON}            css:button[name="apply_coupon"]
${REMOVE_COUPON}           css:a.woocommerce-remove-coupon
${COUPON_ERROR}            css:.woocommerce-error, .coupon-error-notice
${CART_SUBTOTAL}           css:.cart_totals .cart-subtotal .amount
${CART_DISCOUNT}           css:.cart_totals .cart-discount .amount
${CART_TOTAL}              css:.cart_totals .order-total .amount

# --- checkout ---
${BILLING_FIRST_NAME}      id:billing_first_name
${BILLING_LAST_NAME}       id:billing_last_name
${BILLING_ADDRESS}         id:billing_address_1
${BILLING_CITY}            id:billing_city
${BILLING_POSTCODE}        id:billing_postcode
${BILLING_PHONE}           id:billing_phone
${BILLING_EMAIL}           id:billing_email
${PAY_CASH_ON_DELIVERY}    id:payment_method_cod
${PLACE_ORDER}             id:place_order
${ORDER_NUMBER}            css:.woocommerce-order-overview__order strong
${ORDER_DETAILS}           css:.woocommerce-order-details
