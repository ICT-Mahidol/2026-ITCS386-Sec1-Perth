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
    Input Text    ${PRODUCT_TITLE}    ${name}
    Input Text    ${PRODUCT_REGULAR_PRICE}    ${price}
    IF    $sale_price    Input Text    ${PRODUCT_SALE_PRICE}    ${sale_price}
    Click Element    ${INVENTORY_TAB}
    Wait Until Element Is Visible    ${MANAGE_STOCK}
    Select Checkbox    ${MANAGE_STOCK}
    Wait Until Element Is Visible    ${STOCK_QUANTITY}
    Input Text    ${STOCK_QUANTITY}    ${stock}
    IF    $category
        Select Checkbox    xpath://ul[@id="product_catchecklist"]//label[normalize-space()="${category}"]/input
    END
    Scroll Element Into View    ${PUBLISH}
    Click Element    ${PUBLISH}
    Wait Until Element Is Visible    ${ADMIN_NOTICE}
    Element Should Contain    ${ADMIN_NOTICE}    published
    ${post_id}=    Current Post Id
    Remember For Clean Up    ${post_id}
    RETURN    ${post_id}

Staff Creates Coupon
    [Documentation]    Create a coupon (discount type: percent or fixed_cart). Returns its post id.
    [Arguments]    ${code}    ${discount_type}    ${amount}
    Switch Browser    staff
    Go To    ${SHOP}/wp-admin/post-new.php?post_type=shop_coupon
    Wait Until Element Is Visible    ${COUPON_CODE_FIELD}
    Input Text    ${COUPON_CODE_FIELD}    ${code}
    Select From List By Value    ${COUPON_TYPE}    ${discount_type}
    Input Text    ${COUPON_AMOUNT}    ${amount}
    Scroll Element Into View    ${PUBLISH}
    Click Element    ${PUBLISH}
    Wait Until Element Is Visible    ${ADMIN_NOTICE}
    ${post_id}=    Current Post Id
    Remember For Clean Up    ${post_id}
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
    [Arguments]    ${status}
    Switch Browser    staff
    Set Select By Script    order_status    ${status}
    Click Element    ${ORDER_SAVE}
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
