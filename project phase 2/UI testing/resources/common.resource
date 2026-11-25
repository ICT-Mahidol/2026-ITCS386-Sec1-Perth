*** Settings ***
Documentation     Shared setup for the UI tests: two separate browsers (staff and customer),
...               a unique run id, waits and screenshots.
...               The staff login is read from environment variables, never from a file:
...               SHOP_USER (group username) and SHOP_STAFF_PASSWORD (wp-admin password).
Library           SeleniumLibrary    timeout=20s    run_on_failure=Capture Page Screenshot
Library           Collections
Library           DateTime
Library           String
Resource          locators.resource

*** Variables ***
${BROWSER}        chrome

*** Keywords ***
Start Test
    [Documentation]    Make a run id, open the staff browser (logged in) and a separate customer browser.
    Make Run Id
    ${ids}=    Create List
    Set Test Variable    ${CLEANUP_IDS}    ${ids}
    Open Staff Browser
    Open Customer Browser

End Test
    [Documentation]    Move this test's own products and coupons to the trash, then close both browsers.
    Run Keyword If Test Failed    Run Keyword And Ignore Error    Log Last Page
    Run Keyword And Ignore Error    Run Keyword If Test Failed    Log Page Structure
    FOR    ${post_id}    IN    @{CLEANUP_IDS}
        ${status}    ${message}=    Run Keyword And Ignore Error    Staff Trashes Post    ${post_id}
        IF    $status == 'FAIL'    Log    Cleanup did not finish for post ${post_id}: ${message}    WARN
    END
    Close All Browsers

Log Last Page
    [Documentation]    Log the page path/title without query strings or form values when a browser step fails.
    ${page}=    Execute Javascript    return JSON.stringify({path:location.protocol+'//'+location.host+location.pathname,title:document.title});
    Log    Last browser page: ${page}    WARN
Log Page Structure
    [Documentation]    Record DOM structure for debugging without reading form values or URL query parameters.
    ${structure}=    Execute Javascript
    ...    return JSON.stringify({page:location.protocol+'//'+location.host+location.pathname,path:location.pathname,headings:[...document.querySelectorAll('h1,h2')].map(e=>({tag:e.tagName,id:e.id,classes:e.className,text:e.innerText})),controls:[...document.querySelectorAll('input:not([type="password"]):not([type="hidden"]),button,select,form')].slice(0,100).map(e=>({tag:e.tagName,id:e.id,classes:e.className,name:e.getAttribute('name'),type:e.getAttribute('type'),role:e.getAttribute('role')})),prices:[...document.querySelectorAll('[class*="price"],[class*="total"],[class*="stock"]')].slice(0,80).map(e=>({tag:e.tagName,id:e.id,classes:e.className}))});
    Log    Page structure diagnostics: ${structure}    WARN

Make Run Id
    [Documentation]    Date-time plus a short random suffix, so every run creates new data.
    ${now}=    Get Current Date    result_format=%Y%m%d-%H%M%S
    ${suffix}=    Generate Random String    4    [LOWER][NUMBERS]
    Set Test Variable    ${RUN_ID}    ${now}-${suffix}
    ${compact}=    Remove String    ${RUN_ID}    -
    Set Test Variable    ${RUN_ID_COMPACT}    ${compact}

Remember For Clean Up
    [Arguments]    ${post_id}
    Append To List    ${CLEANUP_IDS}    ${post_id}

Open Staff Browser
    Open Browser    ${SHOP}/wp-login.php    ${BROWSER}    alias=staff
    Set Window Size    1400    1000
    Wait Until Element Is Visible    ${LOGIN_USER}
    Input Text    ${LOGIN_USER}    %{SHOP_USER}
    Input Password    ${LOGIN_PASSWORD}    %{SHOP_STAFF_PASSWORD}
    Click Button    ${LOGIN_SUBMIT}
    Wait Until Page Contains Element    ${ADMIN_BAR}

Open Customer Browser
    Open Browser    ${SHOP}/    ${BROWSER}    alias=customer    options=add_argument("--incognito")
    Set Window Size    1400    1000

Wait For Shop
    [Documentation]    Wait until the grey loading layer that WooCommerce puts over the page is gone.
    ${selector}=    Remove String    ${LOADING_LAYER}    css:
    Wait For Condition    return [...document.querySelectorAll('${selector}')].every(e => !e.getClientRects().length);

Amount Should Be
    [Documentation]    Compare one displayed monetary amount exactly with Decimal (currency/sign excluded).
    [Arguments]    ${locator}    ${expected}
    ${text}=    Get Text    ${locator}
    ${matches}=    Get Regexp Matches    ${text}    [0-9]+(?:,[0-9]{3})*(?:\\.[0-9]+)?
    Length Should Be    ${matches}    1    msg=Expected one amount at ${locator}, got: ${text}
    ${actual}=    Evaluate    decimal.Decimal($matches[0].replace(',', ''))    modules=decimal
    ${wanted}=    Evaluate    decimal.Decimal(str($expected))    modules=decimal
    Should Be Equal    ${actual}    ${wanted}    msg=Wrong amount at ${locator}: ${text}

Step Screenshot
    [Arguments]    ${name}
    Capture Page Screenshot    ${name}.png

Set Select By Script
    [Documentation]    Set a (possibly select2-enhanced) select element by id, if the page has it.
    [Arguments]    ${element_id}    ${value}
    Execute Javascript
    ...    var s = document.getElementById('${element_id}');
    ...    if (s) { if (window.jQuery) { jQuery(s).val('${value}').trigger('change'); } else { s.value = '${value}'; s.dispatchEvent(new Event('change')); } }
