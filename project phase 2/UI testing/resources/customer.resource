*** Settings ***
Documentation     Customer (guest) keywords on the storefront. Every keyword switches to the customer browser.
Resource          common.resource

*** Variables ***
${CUSTOMER_FIRST_NAME}    Load
${CUSTOMER_LAST_NAME}     Test
${CUSTOMER_ADDRESS}       1 Test Road
${CUSTOMER_CITY}          Bangkok
${CUSTOMER_STATE}         TH-10
${CUSTOMER_POSTCODE}      10200
${CUSTOMER_PHONE}         0800000000

*** Keywords ***
Customer Searches For
    [Arguments]    ${term}
    Switch Browser    customer
    ${query}=    Evaluate    urllib.parse.quote_plus($term)    modules=urllib.parse
    Go To    ${SHOP}/?s=${query}&post_type=product

Customer Opens Product
    [Documentation]    Search for the exact product name; with one match the shop opens the product page.
    [Arguments]    ${name}
    Customer Searches For    ${name}
    Wait Until Element Is Visible    ${PRODUCT_NAME_H1}
    Element Text Should Be    ${PRODUCT_NAME_H1}    ${name}

Customer Finds Product In Shop
    [Documentation]    Open the shop listing (newest first, so our new product is on the first page)
    ...    and check that our product is listed with this price.
    [Arguments]    ${name}    ${price_text}
    Switch Browser    customer
    Go To    ${SHOP}/?post_type=product&orderby=date
    ${card}=    Category Card    ${name}
    Wait Until Element Is Visible    ${card}
    Element Should Contain    ${card}    ${price_text}

Customer Opens Product From Shop
    [Documentation]    Click our product in the shop listing and wait for its product page.
    [Arguments]    ${name}
    ${card}=    Category Card    ${name}
    # Clicking the product title works whether the link is inside or around the title.
    Click Element    ${card}//h2
    Wait Until Element Is Visible    ${PRODUCT_NAME_H1}
    Element Text Should Be    ${PRODUCT_NAME_H1}    ${name}

Product Page Should Show
    [Arguments]    ${price_text}
    Element Should Contain    ${PRODUCT_PRICE}    ${price_text}
    Element Should Be Visible    ${PRODUCT_IN_STOCK}

Search Should Find Nothing
    Wait Until Element Is Visible    ${NO_PRODUCTS_FOUND}
    Element Should Contain    ${NO_PRODUCTS_FOUND}    No products were found

Customer Adds To Cart
    [Documentation]    Type the quantity on the product page and click Add to cart.
    [Arguments]    ${quantity}
    Switch Browser    customer
    Wait Until Element Is Visible    ${QUANTITY_INPUT}
    Clear Element Text    ${QUANTITY_INPUT}
    Input Text    ${QUANTITY_INPUT}    ${quantity}
    Click Button    ${ADD_TO_CART}

Customer Opens Cart
    Switch Browser    customer
    Go To    ${SHOP}/cart/
    Wait For Shop

Cart Should Be Empty
    Customer Opens Cart
    Wait Until Element Is Visible    ${CART_EMPTY}

Cart Should Have
    [Documentation]    The cart holds our product with this quantity and item subtotal.
    [Arguments]    ${name}    ${quantity}    ${subtotal_text}
    Customer Opens Cart
    Wait Until Element Is Visible    ${CART_FORM}
    Element Should Contain    ${CART_FORM}    ${name}
    Textfield Value Should Be    ${CART_QUANTITY}    ${quantity}
    Element Should Contain    ${CART_SUBTOTAL}    ${subtotal_text}

Customer Changes Cart Quantity
    [Arguments]    ${quantity}
    Switch Browser    customer
    Clear Element Text    ${CART_QUANTITY}
    Input Text    ${CART_QUANTITY}    ${quantity}
    Click Button    ${UPDATE_CART}
    Wait For Shop
    Wait Until Element Is Visible    ${CART_SUBTOTAL}

Customer Removes Item
    Switch Browser    customer
    Click Element    ${REMOVE_ITEM}
    Wait For Shop
    Wait Until Element Is Visible    ${CART_EMPTY}

Customer Applies Coupon
    [Arguments]    ${code}
    Switch Browser    customer
    Wait Until Element Is Visible    ${COUPON_INPUT}
    Clear Element Text    ${COUPON_INPUT}
    IF    $code    Input Text    ${COUPON_INPUT}    ${code}
    Click Button    ${APPLY_COUPON}
    Wait For Shop

Coupon Error Should Be Shown
    [Documentation]    The guide gives no exact wording, so we check that an error is shown and log its text.
    Wait Until Element Is Visible    ${COUPON_ERROR}
    ${message}=    Get Text    ${COUPON_ERROR}
    Log    Coupon error shown: ${message}

Cart Should Have No Discount
    Page Should Not Contain Element    ${CART_DISCOUNT}

Cart Discount And Total Should Be
    [Arguments]    ${discount_text}    ${total_text}
    Wait Until Element Is Visible    ${CART_DISCOUNT}
    Element Should Contain    ${CART_DISCOUNT}    ${discount_text}
    Element Should Contain    ${CART_TOTAL}    ${total_text}

Customer Removes Coupon
    Switch Browser    customer
    Click Element    ${REMOVE_COUPON}
    Wait For Shop
    Wait Until Page Does Not Contain Element    ${CART_DISCOUNT}

Customer Opens Checkout
    Switch Browser    customer
    Go To    ${SHOP}/checkout/
    Wait Until Element Is Visible    ${BILLING_FIRST_NAME}

Customer Places Order
    [Documentation]    Fill fake billing details, choose Cash on delivery and place the order. Returns the order number.
    [Arguments]    ${email}
    Customer Opens Checkout
    Input Text    ${BILLING_FIRST_NAME}    ${CUSTOMER_FIRST_NAME}
    Input Text    ${BILLING_LAST_NAME}    ${CUSTOMER_LAST_NAME}
    Set Select By Script    billing_country    TH
    Wait For Shop
    Input Text    ${BILLING_ADDRESS}    ${CUSTOMER_ADDRESS}
    Input Text    ${BILLING_CITY}    ${CUSTOMER_CITY}
    Set Select By Script    billing_state    ${CUSTOMER_STATE}
    Input Text    ${BILLING_POSTCODE}    ${CUSTOMER_POSTCODE}
    Input Text    ${BILLING_PHONE}    ${CUSTOMER_PHONE}
    Input Text    ${BILLING_EMAIL}    ${email}
    Wait For Shop
    ${has_cod_choice}=    Run Keyword And Return Status    Element Should Be Visible    ${PAY_CASH_ON_DELIVERY}
    IF    ${has_cod_choice}    Click Element    ${PAY_CASH_ON_DELIVERY}
    Scroll Element Into View    ${PLACE_ORDER}
    Wait For Shop
    Click Button    ${PLACE_ORDER}
    Wait Until Element Is Visible    ${ORDER_NUMBER}    timeout=40s
    ${number}=    Get Text    ${ORDER_NUMBER}
    RETURN    ${number}

Order Received Page Should Show
    [Arguments]    @{texts}
    FOR    ${text}    IN    @{texts}
        Element Should Contain    ${ORDER_DETAILS}    ${text}
    END

Category Card
    [Documentation]    Locator of the product card with this exact name on a listing page.
    [Arguments]    ${name}
    RETURN    xpath://li[contains(@class,"product")][.//h2[normalize-space()="${name}"]]

Customer Opens Category
    [Arguments]    ${slug}    ${orderby}
    Switch Browser    customer
    Go To    ${SHOP}/product-category/${slug}/?orderby=${orderby}
    Wait Until Element Is Visible    ${PRODUCT_CARDS}

Listed Prices Should Be Ascending
    [Documentation]    Read the shown price of every card (the sale price if there is one) and check the order.
    ${ascending}=    Execute Javascript
    ...    var cards = document.querySelectorAll('ul.products li.product .price');
    ...    var values = Array.prototype.map.call(cards, function (p) { var a = p.querySelectorAll('.amount'); return parseFloat(a[a.length - 1].textContent.replace(/[^0-9.]/g, '')); });
    ...    for (var i = 1; i < values.length; i++) { if (values[i - 1] > values[i]) { return false; } }
    ...    return values.length > 0;
    Should Be True    ${ascending}    msg=Prices on the listing are not in ascending order
