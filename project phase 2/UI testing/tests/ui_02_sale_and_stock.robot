*** Settings ***
Documentation     UI-02, automated from system test case ST-02.
...               Source: ../../System testing/ST-02.md (manual run 24 November 2026, 11 steps).
...               Staff and customer use two separate browsers (aliases "staff" and "customer").
Resource          ../resources/common.resource
Resource          ../resources/staff.resource
Resource          ../resources/customer.resource
Test Setup        Start Test
Test Teardown     End Test

*** Test Cases ***
UI-02 Sale Price And Stock Limit
    [Documentation]    Goal: a sale price and a stock limit set by staff are shown and enforced,
    ...    and the order reduces the stock (ST-02).
    ${product}=    Set Variable    G08 UI02 Tee ${RUN_ID}

    # Step 1: staff creates the product in Tshirts (regular 500, sale 350, stock 3)
    ${product_id}=    Staff Creates Product    ${product}    500    3    sale_price=350    category=Tshirts
    Step Screenshot    ui02-step01-product-created

    # Step 2: customer opens the category; the card shows 500 struck out and 350
    Customer Opens Category    tshirts    date
    ${card}=    Category Card    ${product}
    Wait Until Element Is Visible    ${card}
    Element Should Contain    ${card}//del    500.00
    Element Should Contain    ${card}//ins    350.00
    Scroll Element Into View    ${card}
    Step Screenshot    ui02-step02-category-sale-price

    # Step 3 (unusual): a search that matches nothing
    Customer Searches For    G08nothing${RUN_ID_COMPACT}
    Search Should Find Nothing
    Step Screenshot    ui02-step03-no-products

    # Step 4: search for our product and open its page: sale price 350, in stock
    Customer Opens Product    ${product}
    Product Page Should Show    350.00
    Product Sale And Stock Should Be    500.00    350.00    3
    Step Screenshot    ui02-step04-product-page

    # Step 5 (unusual): quantity 4 is more than the stock of 3 and is not added
    Customer Adds To Cart    4
    Quantity Above Stock Should Be Blocked    3
    Step Screenshot    ui02-step05-quantity-above-stock
    Cart Should Be Empty
    Step Screenshot    ui02-step05b-cart-empty

    # Step 6: add quantity 2 -> 2 x 350 = 700 THB
    Customer Opens Product    ${product}
    Customer Adds To Cart    2
    Cart Should Have    ${product}    2    700.00
    Cart Total Should Be    700.00
    Step Screenshot    ui02-step06-cart-700

    # Step 7 (outside normal flow): remove the item, the cart is empty
    Customer Removes Item
    Step Screenshot    ui02-step07-cart-empty

    # Step 8: add quantity 2 again -> still 2 (not 4), 700 THB
    Customer Opens Product    ${product}
    Customer Adds To Cart    2
    Cart Should Have    ${product}    2    700.00
    Cart Total Should Be    700.00
    Step Screenshot    ui02-step08-cart-700-again

    # Step 9: place the order (fake address, Cash on delivery)
    ${order}=    Customer Places Order    g08.ui02.${RUN_ID}@example.com
    Order Received Page Should Show    ${product}    700.00
    Order Received Line Should Be    ${product}    2    700.00
    Order Received Totals Should Be    700.00    0    700.00
    Step Screenshot    ui02-step09-order-received

    # Step 10: staff opens that order: Processing, our product at 350
    Staff Opens Order    ${order}
    Order Status Should Be    wc-processing
    Order Should Show    ${product}
    Order Line Should Be    ${product}    2    350.00    700.00
    Order Totals Should Be    700.00    0    700.00
    Step Screenshot    ui02-step10-staff-order

    # Step 11: stock went from 3 to 1
    Product Stock Should Be    ${product_id}    1
    Step Screenshot    ui02-step11-stock-1
