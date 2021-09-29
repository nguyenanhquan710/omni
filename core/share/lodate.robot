*** Settings ***
Library           Selenium2Library
Library           Collections
Library           StringFormat
Resource          discount.robot

*** Variables ***
${button_dong_lo}    //span[text()="{0}"]//..//button[@title="Đóng"] | //span[text()="{0}"]//..//a[@title="Đóng"]
${txt_lo}         //span[@ng-bind="$getDisplayText()"]
${button_dong_lo_any_product}     //div[div[div[text()='{0}']]]//..//div//button[@class="remove-button"]

*** Keywords ***
Input products and lot name to any form auto fill lot
    [Arguments]    ${textbox_search_ma_sp}    ${input_ma_sp}    ${item_product_indropdown}    ${textbox_input_lo}    ${item_lo_indropdown}    ${cell_product_target}
    ...    ${cell_item_lo}    ${list_lo}
    Wait Until Keyword Succeeds    3 times    8s    Input data in textbox and wait until it is visible    ${textbox_search_ma_sp}    ${input_ma_sp}    ${item_product_indropdown}
    ...    ${cell_product_target}
    ${index_lo}    Set Variable    -1
    FOR    ${item}    IN    ${list_lo}
        ${index_lo}    Evaluate    ${index_lo}+1
        ${item_lo}    Get From List    ${list_lo}    ${index_lo}
        Wait Until Keyword Succeeds    3 times    3s    Close button lot and input lot name    ${textbox_input_lo}    ${item_lo}
        ...    ${item_lo_indropdown}    ${cell_item_lo}
    END

Close button lot and input lot name
    [Arguments]    ${textbox_location}    ${input_text}    ${xpath_item_dropdown}    ${target_locator}
    Wait Until Page Contains Element    ${textbox_location}    1 min
    ${get_ten_lo}    Get lot name frm UI    ${txt_lo}
    ${btn_dong_lo_sp}    StringFormat.Format String    ${button_dong_lo}    ${get_ten_lo}
    Click Element    ${btn_dong_lo_sp}
    Input Text    ${textbox_location}    ${input_text}
    ${item_dropdownlist}    StringFormat.Format String    ${xpath_item_dropdown}    ${input_text}
    Wait Until Element Is Visible    ${item_dropdownlist}    30 s
    Press Key    ${textbox_location}    ${ENTER_KEY}
    Element Should Contain    ${target_locator}    ${input_text}

Close button lot and input lot name for any product
    [Arguments]    ${input_product}    ${input_lo}
    ${button_dong_lo_any_product}     StringFormat.Format String    ${button_dong_lo_any_product}    ${input_product}
    Wait Until Page Contains Element    ${button_dong_lo_any_product}    1 min
    Click Element     ${button_dong_lo_any_product}
    ${textbox_lo}     StringFormat.Format String    ${textbox_nhap_lo_any_pr}    ${input_product}
    Input Text    ${textbox_lo}     ${input_lo}
    ${item_dropdownlist}    StringFormat.Format String    ${item_lo_in_dropdown}     ${input_lo}
    Wait Until Element Is Visible    ${item_dropdownlist}    30 s
    Press Key     ${textbox_lo}    ${ENTER_KEY}

Get lot name frm UI
    [Arguments]    ${locator}
    Wait Until Page Contains Element    ${locator}    2 mins
    ${get_text_ten lo}    Get text    ${locator}
    ${tenlo}    Convert To String    ${get_text_ten lo}
    Return From Keyword    ${tenlo}

Generate randomly list lots by num
    [Arguments]     ${list_num}
    ${list_num}     Convert string to list      ${list_num}
    ${list_tenlo}     Create List
    FOR        ${item_num}       IN ZIP       ${list_num}
         ${tenlo}    Generate Random String    5    [UPPER][NUMBERS]
         Append To List    ${list_tenlo}    ${tenlo}
    END
    Return From Keyword    ${list_tenlo}
