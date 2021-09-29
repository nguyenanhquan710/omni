*** Settings ***
Library           Selenium2Library
Library           StringFormat
Library           String
Resource          ../share/computation.robot
Resource          ../share/javascript.robot
Resource          ../Hang_Hoa/sanxuat_list_action.robot
Resource          ../API/api_xuathuy.robot
Resource          xuat_huy_add_page.robot
Resource          ../share/discount.robot

*** Keywords ***
Input product - num in XH form
    [Arguments]    ${input_ma_cp}    ${input_soluong}    ${lastest_num}
    Set Selenium Speed    0.5
    Wait Until Page Contains Element    ${textbox_xh_search_sp}    30s
    Wait Until Keyword Succeeds    3 times    3s    Input data in textbox and wait until it is visible    ${textbox_xh_search_sp}    ${input_ma_cp}    ${xh_item_indropdown_search}
    ...    ${xh_cell_first_product_code}
    Wait Until Page Contains Element    ${textbox_xh_nhap_soluong}    30s
    ${lastest_num}    Input number and validate data    ${textbox_xh_nhap_soluong}    ${input_soluong}    ${lastest_num}    ${cell_xh_lastest_num}
    Return From Keyword    ${lastest_num}

Input product - unit - num in XH form
    [Arguments]    ${input_ma_cp}    ${input_soluong}    ${input_unit}    ${lastest_num}
    Set Selenium Speed    0.5
    Wait Until Page Contains Element    ${textbox_xh_search_sp}    30s
    Wait Until Keyword Succeeds    3 times    3s    Input data in textbox and wait until it is visible    ${textbox_xh_search_sp}    ${input_ma_cp}    ${xh_item_indropdown_search}
    ...    ${xh_cell_first_product_code}
    Press Key    ${textbox_xh_search_sp}    ${ESC_KEY}
    Wait Until Keyword Succeeds    3 times    3s    Select unit to XH form    ${input_unit}
    Wait Until Page Contains Element    ${textbox_xh_nhap_soluong}    30s
    ${lastest_num}    Input number and validate data    ${textbox_xh_nhap_soluong}    ${input_soluong}    ${lastest_num}    ${cell_xh_lastest_num}
    Return From Keyword    ${lastest_num}

Select unit to XH form
    [Arguments]    ${item_unit}
    Wait Until Page Contains Element    ${cell_xh_unit}     30s
    Click Element     ${cell_xh_unit}
    ${item_unit}    StringFormat.Format String    ${item_unit_xh_inlist}    ${item_unit}
    Log    ${item_unit}
    Wait Until Page Contains Element    ${item_unit}    1 min
    Click Element    ${item_unit}
    Sleep    10s

Get list of damage value - result onhand - result cost after excute
    [Arguments]    ${list_pr}    ${list_num}
    ${list_result_total}    Create List
    ${list_result_onhand}    Create List
    ${list_result_cost}    Create List
    ${get_list_onhand_bf_ex}    ${get_lastprice_bf}    ${get_list_cost_bf_ex}    Get list of Onhand, LatestPurchasePrice and Cost frm API    ${list_pr}
    FOR    ${item_cost}    ${item_onhand}    ${item_num}    IN ZIP    ${get_list_cost_bf_ex}    ${get_list_onhand_bf_ex}
    ...    ${list_num}
        ${result_total}    Multiplication and round    ${item_cost}    ${item_num}
        ${result_onhand}    Minus and round 2    ${item_onhand}    ${item_num}
        ${result_cost}    Set Variable    ${item_cost}
        Append To List    ${list_result_total}    ${result_total}
        Append To List    ${list_result_onhand}    ${result_onhand}
        Append To List    ${list_result_cost}    ${result_cost}
    END
    Return From Keyword    ${list_result_total}    ${list_result_onhand}    ${list_result_cost}

Get list of damage value - result onhand - result cost Actual product and Product unit - actual number unit
    [Arguments]    ${list_pr}    ${list_actual_pr}    ${list_num}
    ${list_result_total}    Create List
    ${list_result_onhand_actual}    Create List
    ${list_result_onhand_cb}    Create List
    ${list_actual_num_cb}    Create List
    ${list_actual_cost}    Create List
    ${list_cost_cb}     Create List
    ${get_list_cost_cb_bf}    ${get_list_onhand_cb_bf}    Get list cost - onhand frm API    ${list_pr}
    ${get_list_onhand_actual_bf}    ${get_list_latestprice_actual}    ${get_list_cost_actual_bf}    ${list_dvqd_unit}    Get list of Onhand, LastestPurchasePrice and Cost - Conversation values by searching product API    ${list_actual_pr}
    FOR    ${item_onhand_actual}    ${item_cost_actual}    ${item_dvqd}    ${item_num}    ${item_onhand_cb}    ${item_cost_cb}
    ...    IN ZIP    ${get_list_onhand_actual_bf}    ${get_list_cost_actual_bf}    ${list_dvqd_unit}    ${list_num}    ${get_list_onhand_cb_bf}
    ...    ${get_list_cost_cb_bf}
        ${actual_pr_num_cb}    Multiplication    ${item_dvqd}    ${item_num}
        ${actual_pr_num_cb}=    Evaluate    round(${actual_pr_num_cb}, 3)
        ${result_onhand_cb}    Minus    ${item_onhand_cb}    ${actual_pr_num_cb}
        ${result_onhand_actual}    Minus    ${item_onhand_actual}    ${item_num}
        ${result_cost_actual}    Multiplication with price round 2    ${item_cost_cb}    ${item_dvqd}
        ${total}    Multiplication and round    ${item_num}    ${result_cost_actual}
        Append To List    ${list_result_total}    ${total}
        Append To List    ${list_result_onhand_actual}    ${result_onhand_actual}
        Append To List    ${list_result_onhand_cb}    ${result_onhand_cb}
        Append To List    ${list_actual_num_cb}    ${actual_pr_num_cb}
        Append To List    ${list_actual_cost}    ${result_cost_actual}
        Append To List    ${list_cost_cb}    ${item_cost_cb}
    END
    Return From Keyword    ${list_result_total}    ${list_result_onhand_actual}    ${list_result_onhand_cb}    ${list_actual_num_cb}    ${list_actual_cost}     ${list_cost_cb}

Assert cost and damage value from UI
    [Arguments]    ${input_giavon}    ${num}
    ${giavon_ui}    Get New price from UI    ${xh_cell_first_gia_von}
    Should Be Equal As Numbers    ${input_giavon}    ${giavon_ui}
    ${result_total}    Multiplication and round    ${input_giavon}    ${num}
    ${total_ui}    Get New price from UI    ${xh_cell_first_giatri_huy}
    Should Be Equal As Numbers    ${total_ui}    ${result_total}

Input products and IMEIs to XH form
    [Arguments]    ${input_product}    ${input_list_imei}
    Input product and its imei to any form    ${textbox_xh_search_sp}    ${input_product}    ${xh_item_indropdown_search}    ${textbox_nhap_serial}    ${item_serial_in_dropdown}    ${xh_cell_first_product_code}
    ...    ${cell_item_input_imei}    @{input_list_imei}

Input products and lot name to XH form
    [Arguments]    ${input_ma_cp}    ${input_tenlo}
    Wait Until Keyword Succeeds    3 times    3s    Input data in textbox and wait until it is visible    ${textbox_xh_search_sp}    ${input_ma_cp}    ${xh_item_indropdown_search}
    ...    ${xh_cell_first_product_code}
    ${input_tenlo}    Convert To String    ${input_tenlo}
    ${input_tenlo}    Replace sq blackets    ${input_tenlo}
    Wait Until Keyword Succeeds    3 times    3s    Input data in textbox and wait until it is visible    ${textbox_xh_nhaplo}    ${input_tenlo}    ${xh_cell_first_lo}
    ...    ${xh_cell_ten_lo}

Input num for product in XH form
    [Arguments]    ${input_soluong}    ${lastest_num}
    Wait Until Page Contains Element    ${textbox_xh_nhap_soluong}    15s
    ${lastest_num}    Input number and validate data    ${textbox_xh_nhap_soluong}    ${input_soluong}    ${lastest_num}    ${cell_xh_lastest_num}
    Return From Keyword    ${lastest_num}

Input unit - num in XH form
    [Arguments]    ${input_unit}    ${input_number}    ${lastest_num}
    Wait Until Keyword Succeeds    3 times    3s    Select unit to XH form    ${input_unit}
    Wait Until Page Contains Element    ${textbox_xh_nhap_soluong}    30s
    ${lastest_num}    Input number and validate data    ${textbox_xh_nhap_soluong}    ${input_number}    ${lastest_num}    ${cell_xh_lastest_num}
    Return From Keyword    ${lastest_num}

Remove product from damage doc and validate data
    [Arguments]    ${ma_sp}    ${num}    ${lastest_num}    ${total}    ${gt_huy}
    ${button_xoa}    StringFormat.Format String    ${button_xh_xoa_sp}    ${ma_sp}
    Wait Until Page Contains Element    ${button_xoa}    15s
    Click Element    ${button_xoa}
    ${lastest_num}    Minus    ${lastest_num}    ${num}
    ${lastest_num_ui}    Get New price from UI    ${cell_xh_lastest_num}
    Should Be Equal As Numbers    ${lastest_num}    ${lastest_num_ui}
    ${total}    Minus    ${total}    ${gt_huy}
    ${total_ui}    Get New price from UI    ${cell_xh_tong_gt_huy}
    Should Be Equal As Numbers    ${total}    ${total_ui}
    Return From Keyword    ${lastest_num}    ${total}

Input num by product code to XH form
    [Arguments]    ${ma_sp}    ${input_soluong}    ${lastest_num}
    Wait Until Page Contains Element    ${textbox_xh_nhap_soluong}    15s
    ${textbox_xh_nhap_soluong_theo_sp}    StringFormat.Format String    ${textbox_xh_nhap_soluong_theo_sp}    ${ma_sp}
    ${lastest_num}    Input number and validate data    ${textbox_xh_nhap_soluong_theo_sp}    ${input_soluong}    ${lastest_num}    ${cell_xh_lastest_num}
    Return From Keyword    ${lastest_num}
