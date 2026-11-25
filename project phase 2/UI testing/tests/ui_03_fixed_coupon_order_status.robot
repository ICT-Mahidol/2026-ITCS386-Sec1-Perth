*** Settings ***
Documentation     UI-03, automated from system test case ST-03.
...               Staff and customer use two separate browsers (aliases "staff" and "customer").
Resource          ../resources/common.resource
Resource          ../resources/staff.resource
Resource          ../resources/customer.resource
Test Setup        Start Test
Test Teardown     End Test

*** Test Cases ***
UI-03 Fixed Coupon And Order Status
    [Documentation]    Goal: category browsing with price sorting, a fixed-amount coupon
    ...    (apply, apply again, remove, re-apply), and staff order status changes (ST-03).
    ${product}=    Set Variable    G08 UI03 Cap ${RUN_ID}
    ${coupon}=    Set Variable    G08FIX${RUN_ID_COMPACT}

    # Step 1: staff creates the product in Accessories (150 THB, stock 4)
    Staff Creates Product    ${product}    150    4    category=Accessories
    Step Screenshot    ui03-step01-product-created

    # Step 2: staff creates a fixed cart coupon of 50 THB
    Staff Creates Coupon    ${coupon}    fixed_cart    50
    Step Screenshot    ui03-step02-coupon-created

    # Step 3: customer opens Accessories sorted by price: our product is listed, prices ascend
    Customer Opens Category    accessories    price
    ${card}=    Category Card    ${product}
    Wait Until Element Is Visible    ${card}
    Listed Prices Should Be Ascending
    Step Screenshot    ui03-step03-category-by-price

    # Step 4: add 1 to the cart, then change the quantity to 2 in the cart -> 300 THB
    Customer Opens Product    ${product}
    Customer Adds To Cart    1
    Cart Should Have    ${product}    1    150.00
    Customer Increases Cart Quantity To    2
    Cart Should Have    ${product}    2    300.00
    Step Screenshot    ui03-step04-cart-300

    # Step 5 (unusual): with an empty coupon box, Apply cannot be used and there is no discount
    # (the manual run showed the block cart disables Apply instead of showing an error; see ST-03 step 5)
    Apply Should Be Disabled For An Empty Code
    Cart Should Have No Discount
    Step Screenshot    ui03-step05-empty-coupon

    # Step 6: apply the coupon -> 50 THB off, 300 - 50 = 250 THB
    Customer Applies Coupon    ${coupon}
    Cart Discount And Total Should Be    50.00    250.00
    Step Screenshot    ui03-step06-discount-250

    # Step 7 (unusual): apply the same coupon again -> a message, discount still 50
    Customer Applies Coupon    ${coupon}
    Coupon Error Should Be Shown
    Cart Discount And Total Should Be    50.00    250.00
    Step Screenshot    ui03-step07-already-applied

    # Step 8 (outside normal flow): remove the coupon (300 THB), then apply it again (250 THB)
    Customer Removes Coupon
    Element Should Contain    ${CART_TOTAL}    300.00
    Customer Applies Coupon    ${coupon}
    Cart Discount And Total Should Be    50.00    250.00
    Step Screenshot    ui03-step08-reapplied

    # Step 9: place the order (fake address, Cash on delivery)
    ${order}=    Customer Places Order    g08.ui03.${RUN_ID}@example.com
    Order Received Page Should Show    ${product}    50.00    250.00
    Step Screenshot    ui03-step09-order-received

    # Step 10: staff opens that order: Processing, our product, the coupon
    Staff Opens Order    ${order}
    Order Status Should Be    wc-processing
    Order Should Show    ${product}    ${coupon}
    Step Screenshot    ui03-step10-staff-order

    # Step 11: staff sets the order On hold
    Staff Sets Order Status    wc-on-hold
    Step Screenshot    ui03-step11-on-hold

    # Step 12: staff sets the order Cancelled
    Staff Sets Order Status    wc-cancelled
    Step Screenshot    ui03-step12-cancelled
