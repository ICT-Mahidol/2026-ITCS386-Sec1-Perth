*** Settings ***
Documentation     UI-01, automated from system test case ST-01.
...               Staff and customer use two separate browsers (aliases "staff" and "customer").
Resource          ../resources/common.resource
Resource          ../resources/staff.resource
Resource          ../resources/customer.resource
Test Setup        Start Test
Test Teardown     End Test

*** Test Cases ***
UI-01 Coupon Purchase
    [Documentation]    Goal: a product and a 10 % coupon made by staff can be bought by a guest,
    ...    the discount is shown to both sides, and stock is reduced once (ST-01).
    ${product}=    Set Variable    G08 UI01 Mug ${RUN_ID}
    ${coupon}=    Set Variable    G08UI01${RUN_ID_COMPACT}

    # Step 1: staff creates the product (200 THB, stock 10, stock management on)
    ${product_id}=    Staff Creates Product    ${product}    200    10
    Step Screenshot    ui01-step01-product-created

    # Step 2: staff creates the 10 % coupon
    Staff Creates Coupon    ${coupon}    percent    10
    Step Screenshot    ui01-step02-coupon-created

    # Step 3: customer opens Shop and finds the product in the list at 200.00
    Customer Finds Product In Shop    ${product}    200.00
    Step Screenshot    ui01-step03-product-listed

    # Step 4: customer clicks the product; the page shows the price and that it is in stock
    Customer Opens Product From Shop    ${product}
    Product Page Should Show    200.00
    Step Screenshot    ui01-step04-product-page

    # Step 5 (unusual): quantity 0 is not added
    Customer Adds To Cart    0
    Step Screenshot    ui01-step05-quantity-zero
    Cart Should Be Empty
    Step Screenshot    ui01-step05b-cart-empty

    # Step 6: add quantity 2 -> 2 x 200 = 400 THB
    Customer Opens Product    ${product}
    Customer Adds To Cart    2
    Cart Should Have    ${product}    2    400.00
    Step Screenshot    ui01-step06-cart-400

    # Step 7 (unusual): a wrong coupon gives an error and no discount
    Customer Applies Coupon    G08WRONG
    Coupon Error Should Be Shown
    Cart Should Have No Discount
    Step Screenshot    ui01-step07-wrong-coupon

    # Step 8: the real coupon gives 10 % x 400 = 40 THB off, 400 - 40 = 360 THB
    Customer Applies Coupon    ${coupon}
    Cart Discount And Total Should Be    40.00    360.00
    Cart Should Keep Coupon    ${coupon}
    Step Screenshot    ui01-step08-discount-360

    # Step 9 (outside normal flow): go to checkout, press Back, the cart and coupon are kept
    Customer Opens Checkout
    Go Back
    Wait Until Element Is Visible    ${CART_FORM}
    Wait Until Element Is Visible    ${CART_QUANTITY}
    Textfield Value Should Be    ${CART_QUANTITY}    2
    Cart Discount And Total Should Be    40.00    360.00
    Cart Should Keep Coupon    ${coupon}
    Step Screenshot    ui01-step09-after-back

    # Step 10: place the order (fake address, Cash on delivery)
    ${order}=    Customer Places Order    g08.ui01.${RUN_ID}@example.com
    Order Received Page Should Show    ${product}    40.00    360.00
    Order Received Line Should Be    ${product}    2    400.00
    Order Received Totals Should Be    400.00    40.00    360.00
    Step Screenshot    ui01-step10-order-received

    # Step 11: staff opens that order: Processing, our product, the coupon
    Staff Opens Order    ${order}
    Order Status Should Be    wc-processing
    Order Should Show    ${product}    ${coupon}
    Order Line Should Be    ${product}    2    200.00    360.00
    Order Totals Should Be    400.00    40.00    360.00
    Step Screenshot    ui01-step11-staff-order

    # Step 12: stock went from 10 to 8 when the order was placed
    Product Stock Should Be    ${product_id}    8
    Step Screenshot    ui01-step12-stock-8

    # Step 13: staff marks the order Completed
    Staff Opens Order    ${order}
    Staff Sets Order Status    wc-completed
    Step Screenshot    ui01-step13-completed

    # Step 14: stock is still 8 (not reduced twice)
    Product Stock Should Be    ${product_id}    8
    Step Screenshot    ui01-step14-stock-still-8
