*** Settings ***
Documentation     Staff (Shop manager) keywords in wp-admin. Every keyword switches to the staff browser.
Resource          common.resource

*** Keywords ***
Staff Creates Product
    [Documentation]    Create and publish a simple product with stock management on. Returns its post id.
    [Arguments]    ${name}    ${price}    ${stock}    ${sale_price}=${EMPTY}    ${category}=${EMPTY}
    Switch Browser    staff
    Go To    ${SHOP}/wp-admin/post-new.php?post_type=product
    Wait Until Element Is Visible    ${PRODUCT_TITLE}
    ${draft_id}=    Get Value    id:post_ID
    Remember For Clean Up    ${draft_id}
    Input Text    ${PRODUCT_TITLE}    ${name}
    Input Text    ${PRODUCT_REGULAR_PRICE}    ${price}
    IF    $sale_price    Input Text    ${PRODUCT_SALE_PRICE}    ${sale_price}
    Click Element    ${INVENTORY_TAB}
    Wait Until Element Is Visible    ${MANAGE_STOCK}
    Select Checkbox    ${MANAGE_STOCK}
    Wait Until Element Is Visible    ${STOCK_QUANTITY}
    Input Text    ${STOCK_QUANTITY}    ${stock}
    Select Radio Button    ${BACKORDERS_GROUP}    no
    Radio Button Should Be Set To    ${BACKORDERS_GROUP}    no
    IF    $category
        Select Checkbox    xpath://ul[@id="product_catchecklist"]//label[normalize-space()="${category}"]/input
    END
    Press Keys    ${STOCK_QUANTITY}    TAB
    Scroll Element Into View    ${PUBLISH}
    Wait Until Element Is Enabled    ${PUBLISH}
    Click Button    ${PUBLISH}
    Wait Until Element Is Visible    ${ADMIN_NOTICE}
    Element Should Contain    ${ADMIN_NOTICE}    published
    ${post_id}=    Current Post Id
    Should Be Equal    ${post_id}    ${draft_id}
    Reload Page
    Wait Until Element Is Visible    ${PRODUCT_TITLE}
    ${status}=    Get Value    id:post_status
    Should Be Equal    ${status}    publish
    Textfield Value Should Be    ${PRODUCT_TITLE}    ${name}
    ${saved_price}=    Get Value    ${PRODUCT_REGULAR_PRICE}
    Should Be Equal As Numbers    ${saved_price}    ${price}
    ${saved_sale}=    Get Value    ${PRODUCT_SALE_PRICE}
    IF    $sale_price
        Should Be Equal As Numbers    ${saved_sale}    ${sale_price}
    ELSE
        Should Be Empty    ${saved_sale}
    END
    IF    $category
        Checkbox Should Be Selected    xpath://ul[@id="product_catchecklist"]//label[normalize-space()="${category}"]/input
    END
    Click Element    ${INVENTORY_TAB}
    Wait Until Element Is Visible    ${STOCK_QUANTITY}
    Checkbox Should Be Selected    ${MANAGE_STOCK}
    Textfield Value Should Be    ${STOCK_QUANTITY}    ${stock}
    Radio Button Should Be Set To    ${BACKORDERS_GROUP}    no
    Checkbox Should Not Be Selected    ${SOLD_INDIVIDUALLY}
    RETURN    ${post_id}

Staff Creates Coupon
    [Documentation]    Create a coupon (discount type: percent or fixed_cart). Returns its post id.
    [Arguments]    ${code}    ${discount_type}    ${amount}
    Switch Browser    staff
    Go To    ${SHOP}/wp-admin/post-new.php?post_type=shop_coupon
    Wait Until Element Is Visible    ${COUPON_CODE_FIELD}
    ${draft_id}=    Get Value    id:post_ID
    Remember For Clean Up    ${draft_id}
    Input Text    ${COUPON_CODE_FIELD}    ${code}
    Select From List By Value    ${COUPON_TYPE}    ${discount_type}
    Input Text    ${COUPON_AMOUNT}    ${amount}
    Press Keys    ${COUPON_AMOUNT}    TAB
    Scroll Element Into View    ${PUBLISH}
    Wait Until Element Is Enabled    ${PUBLISH}
    Click Button    ${PUBLISH}
    TRY
        Wait Until Element Is Visible    ${ADMIN_NOTICE}
    EXCEPT    AS    ${publish_error}
        ${diagnostics}=    Execute Javascript
        ...    return JSON.stringify({url:location.href,status:document.querySelector('#post_status')?.value,publishDisabled:document.querySelector('#publish')?.disabled,invalidFields:[...document.querySelectorAll('#post :invalid')].map(e=>({id:e.id,name:e.name,message:e.validationMessage})),notices:[...document.querySelectorAll('#message,.notice-error,.notice-success')].map(e=>({text:e.innerText,display:getComputedStyle(e).display}))});
        Log    Coupon publish diagnostics: ${diagnostics}    WARN
        Fail    ${publish_error}
    END
    ${post_id}=    Current Post Id
    Remember For Clean Up    ${post_id}
    # Reopen saved data: a success notice alone does not verify the coupon's published state.
    Reload Page
    Wait Until Element Is Visible    ${COUPON_CODE_FIELD}
    ${saved_status}=    Get Value    id:post_status
    Should Be Equal    ${saved_status}    publish
    Textfield Value Should Be    ${COUPON_CODE_FIELD}    ${code}
    ${saved_type}=    Get Selected List Value    ${COUPON_TYPE}
    Should Be Equal    ${saved_type}    ${discount_type}
    ${saved_amount}=    Get Value    ${COUPON_AMOUNT}
    Should Be Equal As Numbers    ${saved_amount}    ${amount}
    RETURN    ${post_id}

Current Post Id
    ${url}=    Get Location
    ${matches}=    Get Regexp Matches    ${url}    post=(\\d+)    1
    Should Not Be Empty    ${matches}    msg=No post id in the URL ${url}
    RETURN    ${matches}[0]

Staff Opens Order
    [Arguments]    ${order_number}
    Switch Browser    staff
    Go To    ${ORDER_EDIT_URL}${order_number}
    Wait Until Element Is Visible    ${ORDER_ITEMS}

Order Status Should Be
    [Documentation]    Status values look like wc-processing, wc-completed, wc-on-hold, wc-cancelled.
    [Arguments]    ${status}
    ${value}=    Execute Javascript    return document.getElementById('order_status').value;
    Should Be Equal    ${value}    ${status}

Staff Sets Order Status
    [Documentation]    Save with Update, wait for the success notice, then reopen the order to verify persistence.
    [Arguments]    ${status}
    Switch Browser    staff
    Set Select By Script    order_status    ${status}
    ${url}=    Get Location
    Wait Until Element Is Enabled    ${ORDER_SAVE}
    Click Button    ${ORDER_SAVE}
    Wait Until Element Contains    ${ADMIN_NOTICE}    Order updated.
    Go To    ${url}
    Wait Until Page Contains Element    ${ORDER_STATUS}
    Wait Until Element Is Visible    ${ORDER_ITEMS}
    Order Status Should Be    ${status}

Order Should Show
    [Documentation]    The order lines contain the product, and the order lists the coupon (codes are stored in lower case).
    [Arguments]    ${product_name}    ${coupon_code}=${EMPTY}
    Element Should Contain    ${ORDER_ITEMS}    ${product_name}
    IF    $coupon_code
        ${lower}=    Convert To Lower Case    ${coupon_code}
        Element Should Contain    ${ORDER_COUPONS}    ${lower}
    END

Order Line Should Be
    [Documentation]    Check the visible quantity, unit price and after-discount line total of our own product row.
    [Arguments]    ${product_name}    ${quantity}    ${unit_price}    ${line_total}
    ${row}=    Set Variable    xpath://tbody[@id="order_line_items"]/tr[td[@class="name"][@data-sort-value="${product_name}"]]
    Wait Until Element Is Visible    ${row}
    ${quantity_text}=    Get Text    ${row}/td[@class="quantity"]/div[@class="view"]
    ${digits}=    Get Regexp Matches    ${quantity_text}    [0-9]+
    Length Should Be    ${digits}    1
    Should Be Equal As Integers    ${digits}[0]    ${quantity}
    Amount Should Be    ${row}/td[@class="item_cost"]/div[@class="view"]    ${unit_price}
    Amount Should Be    ${row}/td[@class="line_cost"]/div[@class="view"]/span[contains(@class,"amount")][1]    ${line_total}

Order Totals Should Be
    [Arguments]    ${subtotal}    ${discount}    ${total}
    Amount Should Be    xpath://table[@class="wc-order-totals"]//tr[td[normalize-space()="Items Subtotal:"]]/td[@class="total"]    ${subtotal}
    IF    float($discount) > 0
        Amount Should Be    xpath://table[@class="wc-order-totals"]//tr[td[normalize-space()="Discount:"]]/td[@class="total"]    ${discount}
    ELSE
        Page Should Not Contain Element    xpath://table[@class="wc-order-totals"]//tr[td[normalize-space()="Discount:"]]
    END
    Amount Should Be    xpath://table[@class="wc-order-totals"]//tr[td[normalize-space()="Order Total:"]]/td[@class="total"]    ${total}

Product Stock Should Be
    [Arguments]    ${product_id}    ${expected}
    Switch Browser    staff
    Go To    ${SHOP}/wp-admin/post.php?post=${product_id}&action=edit
    Wait Until Element Is Visible    ${INVENTORY_TAB}
    Click Element    ${INVENTORY_TAB}
    Wait Until Element Is Visible    ${STOCK_QUANTITY}
    Textfield Value Should Be    ${STOCK_QUANTITY}    ${expected}

Staff Trashes Post
    [Documentation]    Clean-up: move one of this test's own products or coupons to the trash.
    [Arguments]    ${post_id}
    Switch Browser    staff
    Go To    ${SHOP}/wp-admin/post.php?post=${post_id}&action=edit
    Wait Until Element Is Visible    ${MOVE_TO_TRASH}
    Click Element    ${MOVE_TO_TRASH}
