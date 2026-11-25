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
    Product Name Should Be    ${name}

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
    Product Name Should Be    ${name}

Product Name Should Be
    [Documentation]    Check the exact product heading without depending on theme-specific CSS classes.
    [Arguments]    ${name}
    ${heading}=    Catenate    SEPARATOR=    ${PRODUCT_NAME_H1}    [normalize-space()="${name}"]
    Wait Until Element Is Visible    ${heading}
    Element Text Should Be    ${heading}    ${name}

Product Page Should Show
    [Arguments]    ${price_text}
    Wait Until Element Is Visible    ${PRODUCT_PRICE}
    Element Should Contain    ${PRODUCT_PRICE}    ${price_text}
    Wait Until Element Is Visible    ${PRODUCT_IN_STOCK}

Product Sale And Stock Should Be
    [Arguments]    ${regular}    ${sale}    ${stock}
    ${old_price}=    Catenate    SEPARATOR=    ${PRODUCT_PRICE}    //del//span[contains(@class,"amount")]
    ${sale_price}=    Catenate    SEPARATOR=    ${PRODUCT_PRICE}    //ins//span[contains(@class,"amount")]
    Amount Should Be    ${old_price}    ${regular}
    Amount Should Be    ${sale_price}    ${sale}
    Element Text Should Be    ${PRODUCT_IN_STOCK}    ${stock} in stock

Quantity Above Stock Should Be Blocked
    [Documentation]    ST-02: record Chrome's native validation message and prove the range overflow caused the rejection.
    [Arguments]    ${stock}
    ${maximum}=    Get Element Attribute    ${QUANTITY_INPUT}    max
    Should Be Equal As Integers    ${maximum}    ${stock}
    ${validation}=    Execute Javascript
    ...    const q = document.querySelector('form.cart input.qty');
    ...    return {overflow: q.validity.rangeOverflow, message: q.validationMessage};
    Should Be True    ${validation}[overflow]
    Should Not Be Empty    ${validation}[message]
    Log    Browser blocked the quantity: ${validation}[message]

Search Should Find Nothing
    [Documentation]    The results page says "No products were found matching your selection."
    Wait Until Page Contains    No products were found matching your selection.

Customer Adds To Cart
    [Documentation]    Submit a valid quantity once and wait for the shop's success response before navigating away.
    ...    Invalid quantities remain on the product page for the case's validation/cart-empty assertions.
    [Arguments]    ${quantity}
    Switch Browser    customer
    Wait Until Element Is Visible    ${QUANTITY_INPUT}
    Clear Element Text    ${QUANTITY_INPUT}
    Input Text    ${QUANTITY_INPUT}    ${quantity}
    Textfield Value Should Be    ${QUANTITY_INPUT}    ${quantity}
    ${valid_quantity}=    Execute Javascript    return document.querySelector('form.cart input.qty').checkValidity();
    ${product_name}=    Get Text    ${PRODUCT_NAME_H1}
    Click Button    ${ADD_TO_CART}
    IF    ${valid_quantity}
        Wait Until Element Is Visible    ${ADD_TO_CART_SUCCESS}
        Wait Until Element Contains    ${ADD_TO_CART_SUCCESS}    ${product_name}
        Element Should Contain    ${ADD_TO_CART_SUCCESS}    added to your cart
        Wait For Condition    return document.readyState === 'complete';
    END

Customer Opens Cart
    Switch Browser    customer
    Go To    ${SHOP}/cart/
    Location Should Contain    ${SHOP}/cart/
    Wait For Shop

Cart Should Be Empty
    Customer Opens Cart
    Wait Until Element Is Visible    ${CART_EMPTY}

Cart Should Have
    [Documentation]    The block cart holds our product with this quantity and line total.
    [Arguments]    ${name}    ${quantity}    ${line_total_text}
    Customer Opens Cart
    Wait Until Element Is Visible    ${CART_FORM}
    Wait Until Element Contains    ${CART_FORM}    ${name}
    Wait Until Element Is Visible    ${CART_QUANTITY}
    Textfield Value Should Be    ${CART_QUANTITY}    ${quantity}
    Wait Until Element Contains    ${CART_SUBTOTAL}    ${subtotal_text}

Customer Increases Cart Quantity To
    [Documentation]    Click the + button once in the block cart and wait until the quantity and totals update.
    [Arguments]    ${quantity}    ${line_total}
    Switch Browser    customer
    Wait Until Element Is Enabled    ${CART_PLUS}
    Click Button    ${CART_PLUS}
    Wait Until Keyword Succeeds    15s    1s    Textfield Value Should Be    ${CART_QUANTITY}    ${quantity}
    Wait Until Keyword Succeeds    20s    500ms    Amount Should Be    ${CART_LINE_TOTAL}    ${line_total}
    Wait For Shop

Customer Removes Item
    Switch Browser    customer
    Click Button    ${REMOVE_ITEM}
    Wait Until Element Is Visible    ${CART_EMPTY}

Customer Applies Coupon
    [Documentation]    Open the block cart's "Add coupons" panel if it is closed, type the code and click Apply.
    [Arguments]    ${code}
    Switch Browser    customer
    ${collapsed}=    Get Element Count    ${COUPON_EXPAND}
    IF    ${collapsed}    Click Element    ${COUPON_EXPAND}
    Wait Until Element Is Visible    ${COUPON_INPUT}
    # This is a React-controlled field: WebElement.clear() can leave the old value in React state.
    Press Keys    ${COUPON_INPUT}    CTRL+a    BACKSPACE
    Textfield Value Should Be    ${COUPON_INPUT}    ${EMPTY}
    IF    $code    Input Text    ${COUPON_INPUT}    ${code}    clear=${FALSE}
    Textfield Value Should Be    ${COUPON_INPUT}    ${code}
    Wait Until Element Is Enabled    ${APPLY_COUPON}
    Click Button    ${APPLY_COUPON}
    Wait For Shop

Apply Should Be Disabled For An Empty Code
    [Documentation]    ST-03 step 5 showed that the block cart greys out Apply while the code box is empty.
    Switch Browser    customer
    ${open}=    Run Keyword And Return Status    Element Should Be Visible    ${COUPON_INPUT}
    IF    not ${open}    Click Element    ${COUPON_PANEL_TOGGLE}
    Wait Until Element Is Visible    ${COUPON_INPUT}
    Press Keys    ${COUPON_INPUT}    CTRL+a    BACKSPACE
    Textfield Value Should Be    ${COUPON_INPUT}    ${EMPTY}
    Wait Until Keyword Succeeds    10s    500ms    Element Should Be Disabled    ${APPLY_COUPON}

Coupon Error Should Be Shown
    [Documentation]    The guide gives no exact wording, so we check that an error is shown and log its text.
    Wait Until Element Is Visible    ${COUPON_ERROR}
    ${message}=    Get Text    ${COUPON_ERROR}
    Log    Coupon error shown: ${message}

Coupon Should Already Be Applied
    [Arguments]    ${code}
    Coupon Error Should Be Shown
    ${lower}=    Convert To Lower Case    ${code}
    ${message}=    Get Text    ${COUPON_ERROR}
    ${message}=    Convert To Lower Case    ${message}
    Should Contain    ${message}    ${lower}
    Should Contain    ${message}    has already been applied
    ${chips}=    Get Element Count    ${CART_COUPON_CHIPS}
    Should Be Equal As Integers    ${chips}    1    msg=The same coupon must not be added twice.

Cart Should Have No Discount
    Page Should Not Contain Element    ${CART_DISCOUNT}

Cart Discount And Total Should Be
    [Arguments]    ${discount_text}    ${total_text}
    Wait Until Element Is Visible    ${CART_DISCOUNT}
    Wait Until Element Contains    ${CART_DISCOUNT}    ${discount_text}
    Wait Until Element Contains    ${CART_TOTAL}    ${total_text}
    Amount Should Be    ${CART_DISCOUNT}    ${discount_text}
    Amount Should Be    ${CART_TOTAL}    ${total_text}

Cart Should Keep Coupon
    [Documentation]    Verify the expected coupon code is still displayed in the cart, including after browser Back.
    [Arguments]    ${code}
    Wait Until Element Is Visible    ${CART_COUPON_CHIPS}
    ${text}=    Get Text    ${CART_COUPON_CHIPS}
    ${text}=    Convert To Lower Case    ${text}
    ${lower_code}=    Convert To Lower Case    ${code}
    Should Contain    ${text}    ${lower_code}

Cart Should Keep Coupon
    [Arguments]    ${code}
    ${lower}=    Convert To Lower Case    ${code}
    Wait Until Element Contains    ${APPLIED_COUPONS}    ${lower}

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
    Input Text    ${BILLING_EMAIL}    ${email}
    Input Text    ${BILLING_FIRST_NAME}    ${CUSTOMER_FIRST_NAME}
    Input Text    ${BILLING_LAST_NAME}    ${CUSTOMER_LAST_NAME}
    Select From List By Value    ${BILLING_COUNTRY}    TH
    Wait For Shop
    Input Text    ${BILLING_ADDRESS}    ${CUSTOMER_ADDRESS}
    Input Text    ${BILLING_CITY}    ${CUSTOMER_CITY}
    Select From List By Value    ${BILLING_STATE}    ${CUSTOMER_STATE}
    Input Text    ${BILLING_POSTCODE}    ${CUSTOMER_POSTCODE}
    Input Text    ${BILLING_PHONE}    ${CUSTOMER_PHONE}
    Wait For Shop
    Wait Until Element Is Visible    ${PAY_CASH_ON_DELIVERY}
    Click Element    ${PAY_CASH_ON_DELIVERY}
    Scroll Element Into View    ${PLACE_ORDER}
    Wait For Shop
    Wait Until Element Is Enabled    ${PLACE_ORDER}
    Click Button    ${PLACE_ORDER}
    Wait Until Location Contains    /checkout/order-received/    timeout=40s
    Wait Until Element Is Visible    ${ORDER_RECEIVED_HEADING}
    Wait Until Element Is Visible    ${ORDER_DETAILS}
    ${url}=    Get Location
    ${numbers}=    Get Regexp Matches    ${url}    /order-received/(\\d+)/    1
    Length Should Be    ${numbers}    1
    ${number}=    Set Variable    ${numbers}[0]
    # Check the returned order id is also displayed, independently of theme-specific summary classes.
    Wait Until Element Is Visible    xpath://main//*[normalize-space()="${number}"]
    RETURN    ${number}

Order Received Page Should Show
    [Documentation]    Each text appears on the Order received page (summary, order details and totals).
    [Arguments]    @{texts}
    Page Should Contain    Thank you. Your order has been received.
    Wait Until Element Is Visible    ${ORDER_RECEIVED_DETAILS}
    FOR    ${text}    IN    @{texts}
        Wait Until Element Contains    ${ORDER_DETAILS}    ${text}
    END
    Receipt Amount Should Be    Total    ${total}

Order Received Line Should Be
    [Arguments]    ${product}    ${quantity}    ${line_total}
    ${row}=    Set Variable    xpath://table[contains(@class,"wc-block-order-confirmation-totals__table")]//tbody/tr[contains(@class,"order_item")][td/a[normalize-space()="${product}"]]
    Wait Until Element Is Visible    ${row}
    ${quantity_text}=    Get Text    ${row}//strong[@class="product-quantity"]
    ${digits}=    Get Regexp Matches    ${quantity_text}    [0-9]+
    Length Should Be    ${digits}    1
    Should Be Equal As Integers    ${digits}[0]    ${quantity}
    Amount Should Be    ${row}/td[@class="wc-block-order-confirmation-totals__total"]    ${line_total}

Receipt Amount Should Be
    [Arguments]    ${label}    ${expected}
    ${amount}=    Set Variable    xpath://table[contains(@class,"wc-block-order-confirmation-totals__table")]//tr[*[self::th or self::td][normalize-space()="${label}:" or normalize-space()="${label}"]]/td[last()]
    Wait Until Element Is Visible    ${amount}
    Amount Should Be    ${amount}    ${expected}

Category Card
    [Documentation]    Locator of the product card with this exact name on a listing page.
    [Arguments]    ${name}
    RETURN    xpath://li[contains(@class,"product")][.//h2[normalize-space()="${name}"]]

Customer Opens Category
    [Arguments]    ${slug}    ${orderby}=${EMPTY}
    Switch Browser    customer
    Go To    ${SHOP}/product-category/${slug}/
    Wait Until Element Is Visible    ${PRODUCT_CARDS}
    IF    $orderby
        Wait Until Element Is Visible    ${CATALOG_ORDER}
        ${selected}=    Get Selected List Value    ${CATALOG_ORDER}
        IF    $selected != $orderby
            Select From List By Value    ${CATALOG_ORDER}    ${orderby}
            IF    $orderby == 'menu_order'
                # A return to Default sorting may remove the orderby query parameter.
                Go To    ${SHOP}/product-category/${slug}/?orderby=menu_order
            ELSE
                Wait Until Keyword Succeeds    20s    500ms    Location Should Contain    orderby=${orderby}
                Reload Page
            END
        END
        Wait Until Element Is Visible    ${PRODUCT_CARDS}
        ${selected}=    Get Selected List Value    ${CATALOG_ORDER}
        Should Be Equal    ${selected}    ${orderby}
    END

Customer Finds Product In Category
    [Documentation]    Find the exact product name and price in the category, following pagination if needed.
    [Arguments]    ${product}    ${price}    ${expected_order}=${EMPTY}
    ${visited}=    Create List
    WHILE    True    limit=100    on_limit_message=Too many category pages while looking for our product.
        Wait Until Element Is Visible    ${PRODUCT_CARDS}
        ${url}=    Get Location
        Should Not Contain    ${visited}    ${url}    msg=Category pagination returned to an already checked page.
        Append To List    ${visited}    ${url}
        IF    $expected_order
            ${selected}=    Get Selected List Value    ${CATALOG_ORDER}
            Should Be Equal    ${selected}    ${expected_order}
        END
        ${card}=    Category Card    ${product}
        ${count}=    Get Element Count    ${card}
        IF    ${count} > 0
            Should Be Equal As Integers    ${count}    1    msg=Our product name must identify one category card.
            Element Should Be Visible    ${card}
            ${current_price}=    Catenate    SEPARATOR=    ${card}    //span[contains(concat(' ',normalize-space(@class),' '),' amount ')][not(ancestor::del)]
            ${price_count}=    Get Element Count    ${current_price}
            Should Be Equal As Integers    ${price_count}    1    msg=Our simple product must show one current price.
            Amount Should Be    ${current_price}    ${price}
            Scroll Element Into View    ${card}
            RETURN
        END
        ${next_count}=    Get Element Count    ${CATALOG_NEXT}
        Should Be True    ${next_count} > 0    msg=Our product was not listed anywhere in the category.
        ${next_url}=    Get Element Attribute    ${CATALOG_NEXT}    href
        Go To    ${next_url}
    END

Customer Opens Product From Category
    [Documentation]    Click the product card already found in the category, then verify the product heading.
    [Arguments]    ${name}
    Customer Opens Product From Shop    ${name}
