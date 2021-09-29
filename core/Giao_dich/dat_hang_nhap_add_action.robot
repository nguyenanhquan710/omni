*** Settings ***
Library           Selenium2Library
Library           StringFormat
Library           String
Resource          ../share/computation.robot
Resource          ../share/javascript.robot
Resource          nhap_hang_add_action.robot

*** Keywords ***
Input purchase order infor
    [Arguments]    ${input_ma_ncc}    ${input_cantra_ncc}    ${input_tientra_ncc}
    Wait Until Page Contains Element    ${textbox_nh_ncc}    1 min
    Wait Until Keyword Succeeds    3 times    10 s    Input Supplier to Supplier textbox    ${input_ma_ncc}
    Click Element JS    ${cell_nhacungcap}
    Wait Until Page Contains Element    ${textbox_nh_ncc}    1 min
    Wait Until Keyword Succeeds    3 times    20s    Input pay for supplier and validate in DHN form    ${input_tientra_ncc}    ${input_cantra_ncc}

Input pay for supplier and validate in DHN form
    [Arguments]    ${input_tientra_ncc}    ${input_cantra_ncc}
    Wait Until Keyword Succeeds    3 times    20 s    Input data    ${textbox_nh_tien_tra_ncc}    ${input_tientra_ncc}
    ${cell_tinhvaocongno}    Get Change to customer from UI    ${cell_dhn_tinh_vao_cong_no}
    ${result_tinhvaocongno}    Minus    ${input_cantra_ncc}    ${input_tientra_ncc}
    Should Be Equal As Numbers    ${cell_tinhvaocongno}    ${result_tinhvaocongno}

Remove product frm DHN form and validate data
    [Arguments]    ${ma_sp}    ${lastest_num}    ${num}    ${total}    ${gt_del}
    ${xpath_xoa_sp}    StringFormat.Format String    ${button_dhn_xoa_sp}    ${ma_sp}
    Wait Until Page Contains Element    ${xpath_xoa_sp}    1 min
    Click Element    ${xpath_xoa_sp}
    ${lastest_num}    ${total}    Validate data in case remove product frm DHN form    ${lastest_num}    ${num}    ${total}    ${gt_del}
    Return From Keyword    ${lastest_num}    ${total}

Edit product infor in DHN form
    [Arguments]    ${code}    ${num}    ${newprice}    ${discount}
    ${xpath_soluong}    StringFormat.Format String    ${textbox_dhn_so_luong}    ${code}
    ${xpath_giamoi}    StringFormat.Format String    ${textbox_dhn_don_gia}    ${code}
    ${xpath_giamgia}    StringFormat.Format String    ${textbox_dhn_giam_gia_sp}
    Input data    ${xpath_soluong}    ${num}
    Input data    ${xpath_giamoi}    ${newprice}
    Click Element    ${xpath_giamgia}
    Run Keyword If    ${discount} > 100    Input VND discount for product    ${discount}    ${newprice}    Input % discount for product    ${discount}
    ...    ${newprice}

Input discount product VND in DHN form
    ${xpath_dongia}    StringFormat.Format String    ${textbox_dhn_giam_gia_sp}    ${code}
    Wait Until Page Contains Element    ${xpath_dongia}    1 min
    Run Keyword If    '${input_newprice}'=='none'    Log    Ignore newprice
    ...    ELSE    Wait Until Keyword Succeeds    3 times    20 s    Input new price of product in NH form    ${input_newprice}
    ${result_newprice}    Set Variable If    '${input_newprice}'=='none'    ${lastest_price}    ${input_newprice}
    Run Keyword If    ${input_giamgia_sp}!=0    Wait Until Keyword Succeeds    3 times    20s    Input % discount for product in NH form    ${input_giamgia_sp}
    ...    ${result_newprice}
    ...    ELSE    Log    Ignore input discount

Validate data in case remove product frm DHN form
    [Arguments]    ${lastest_num}    ${num}    ${total}    ${gt_del}
    ${lastest_num}    Minus    ${lastest_num}    ${num}
    ${lastest_num_ui}    Get New price from UI    ${cell_nh_lastest_number}
    Should Be Equal As Numbers    ${lastest_num}    ${lastest_num_ui}
    ${total}    Minus    ${total}    ${gt_del}
    ${total_ui}    Get New price from UI    ${cell_dhn_tong_tien_hang}
    Should Be Equal As Numbers    ${total}    ${total_ui}
    Return From Keyword    ${lastest_num}    ${total}

Input num - newprice - discount in DHN form
    [Arguments]    ${ma_sp}    ${input_newprice}    ${input_soluong}    ${lastest_num}    ${input_giamgia_sp}    ${result_newprice}
    ${xpath_soluong}    StringFormat.Format String    ${textbox_dhn_so_luong}    ${ma_sp}
    Wait Until Page Contains Element    ${xpath_soluong}    1 min
    ${lastest_num}    Input number and validate data    ${xpath_soluong}    ${input_soluong}    ${lastest_num}    ${cell_nh_lastest_number}
    Input newprice product in DHN form    ${ma_sp}    ${input_newprice}
    Run Keyword If    0<${input_giamgia_sp}<=100    Wait Until Keyword Succeeds    3 times    20s    Input % discount product in DHN form    ${ma_sp}
    ...    ${input_giamgia_sp}    ${result_newprice}
    ...    ELSE IF    ${input_giamgia_sp}>100    Input VND discount product in DHN form    ${ma_sp}    ${input_giamgia_sp}
    ...    ELSE    Log    Ignore discount product
    Return From Keyword    ${lastest_num}

Input newprice product in DHN form
    [Arguments]    ${ma_sp}    ${input_giamoi}
    ${xpath_gia_moi}    StringFormat.Format String    ${textbox_dhn_don_gia}    ${ma_sp}
    Wait Until Keyword Succeeds    3 times    20s    Input data    ${xpath_gia_moi}    ${input_giamoi}

Input % discount product in DHN form
    [Arguments]    ${ma_sp}    ${input_giamgia_%}    ${input_result_newprice_by_vnd}
    ${xpath_giamgia}    StringFormat.Format String    ${button_dhn_giam_gia_sp}    ${ma_sp}
    Click Element    ${xpath_giamgia}
    Wait Until Page Contains Element    ${button_nh_giamgiasp_vnd%}    1 min
    Click Element JS    ${button_nh_giamgiasp_vnd%}
    Wait Until Page Contains Element    ${textbox_nh_giamgia_sp}    3s
    Wait Until Keyword Succeeds    3 times    20 s    Input data    ${textbox_nh_giamgia_sp}    ${input_giamgia_%}
    ${discount_vnd}    Get New price from UI    ${xpath_giamgia}
    Should Be Equal As Numbers    ${discount_vnd}    ${input_result_newprice_by_vnd}

Input VND discount product in DHN form
    [Arguments]    ${ma_sp}    ${input_giamgia_vnd}
    ${xpath_giamgia}    StringFormat.Format String    ${button_dhn_giam_gia_sp}    ${ma_sp}
    Click Element    ${xpath_giamgia}
    Wait Until Page Contains Element    ${button_nh_giamgiasp_vnd}    30s
    Click Element    ${button_nh_giamgiasp_vnd}
    Wait Until Keyword Succeeds    3 times    20 s    Input data    ${textbox_nh_giamgia_sp}    ${input_giamgia_vnd}
    ${discount_vnd}    Get New price from UI    ${xpath_giamgia}
    Should Be Equal As Numbers    ${discount_vnd}    ${input_giamgia_vnd}

Input product in DHN form
    [Arguments]    ${input_ma_sp}
    Wait Until Page Contains Element    ${textbox_nh_search_hh}    2 mins
    Wait Until Keyword Succeeds    3 times    10 s    Input data in textbox and wait until it is visible    ${textbox_nh_search_hh}    ${input_ma_sp}    ${nh_item_indropdown_search}
    ...    ${nh_cell_first_product_code}

Input num in DHN form
    [Arguments]    ${ma_sp}    ${input_soluong}
    ${xpath_soluong}    StringFormat.Format String    ${textbox_dhn_so_luong}    ${ma_sp}
    Wait Until Page Contains Element    ${xpath_soluong}    1 min
    Input data    ${xpath_soluong}    ${input_soluong}

Remove product frm DHN from
    [Arguments]    ${ma_sp}
    ${xpath_xoa_sp}    StringFormat.Format String    ${button_dhn_xoa_sp}    ${ma_sp}
    Wait Until Page Contains Element    ${xpath_xoa_sp}    1 min
    Click Element    ${xpath_xoa_sp}

Select status Da xac nhan in DHN form
    Wait Until Page Contains Element    ${cell_dhn_trang_thai}    1 min
    Click Element    ${cell_dhn_trang_thai}
    ${item_dxn}    StringFormat.Format String    ${item_dhn_trang_thai_indropdow}    Đã xác nhận NCC
    Wait Until Page Contains Element    ${item_dxn}    1 min
    Click Element    ${item_dxn}

Computation list on order after Da xac nhan NCC
    [Arguments]    ${list_prs}    ${list_num}
    ${get_list_on_order_bf}    Get list on order frm API    ${list_prs}
    ${result_list_on_order_af}    Create List
    FOR    ${item_on_order}    ${item_num}    IN ZIP    ${get_list_on_order_bf}    ${list_num}
        ${on_order_af}    Sum    ${item_on_order}    ${item_num}
        Append To List    ${result_list_on_order_af}    ${on_order_af}
    END
    Return From Keyword    ${result_list_on_order_af}

Computation list on order after purchase receipt frm draft
    [Arguments]    ${list_prs}    ${list_num_order}    ${list_num}
    ${get_list_on_order_bf}    Get list on order frm API    ${list_prs}
    ${result_list_on_order_af}    Create List
    FOR    ${item_on_order}    ${item_num_order}    ${item_num}    IN ZIP    ${get_list_on_order_bf}    ${list_num_order}
    ...    ${list_num}
        ${on_order_af}    Minus    ${item_num_order}    ${item_num}
        ${on_order_af}    Sum    ${item_on_order}    ${on_order_af}
        Append To List    ${result_list_on_order_af}    ${on_order_af}
    END
    Return From Keyword    ${result_list_on_order_af}

Computation list on order after purchase receipt frm processing
    [Arguments]    ${list_prs}    ${list_num}
    ${get_list_on_order_bf}    Get list on order frm API    ${list_prs}
    ${result_list_on_order_af}    Create List
    FOR    ${item_on_order}    ${item_num}    IN ZIP    ${get_list_on_order_bf}    ${list_num}
        ${on_order_af}    Minus    ${item_on_order}    ${item_num}
        Append To List    ${result_list_on_order_af}    ${on_order_af}
    END
    Return From Keyword    ${result_list_on_order_af}

Open supplier's charge and validate value
    [Arguments]    ${total_supplier_charge_value}
    Wait Until Element Is Enabled    ${cell_supplier_charge_value}
    Press Key    ${cell_supplier_charge_value}    ${ENTER_KEY}
    Wait Until Page Contains Element    ${checkbox_all_expense}     10s
    Press Key    ${checkbox_all_expense}    ${ESC_KEY}
    Sleep    3s
    ${get_expense_value}    Get text and convert to number    ${cell_supplier_charge_value}
    Should Be Equal As Numbers    ${get_expense_value}    ${total_supplier_charge_value}

Open other charge and validate value
    [Arguments]    ${total_other_charge_value}
    Wait Until Element Is Enabled    ${cell_other_charge_value}
    Press Key    ${cell_other_charge_value}    ${ENTER_KEY}
    Wait Until Page Contains Element    ${checkbox_all_expense}     10s
    Press Key    ${checkbox_all_expense}    ${ESC_KEY}
    Sleep    3s
    ${get_expense_value}    Get text and convert to number    ${cell_other_charge_value}
    Should Be Equal As Numbers    ${get_expense_value}    ${total_other_charge_value}

Select supplier in popup De xuat DHN
    [Arguments]     ${ten_ncc}
    Wait Until Element Is Visible    ${input_dx_chon_ncc}
    Input Text    ${input_dx_chon_ncc}    ${ten_ncc}
    ${xp_ncc}     StringFormat.Format String    ${item_dx_ncc_in_drơpdown}    ${ten_ncc}
    Wait Until Page Contains Element    ${xp_ncc}     20s
    Click Element    ${xp_ncc}

Open popup De xuat DHN and select supplier - onhand
    [Arguments]     ${ten_ncc}
    Wait Until Page Contains Element    ${button_dexuat_dhn}    1 min
    Click Element JS    ${button_dexuat_dhn}
    Wait Until Page Contains Element    ${button_dx_chon_ncc}     30s
    Click Element    ${button_dx_chon_ncc}
    Select supplier in popup De xuat DHN    ${ten_ncc}
    Click Element    ${checkbox_dx_ko_xet_tonkho}
    
Open popup De xuat DHN and select list supplier - onhand
    [Arguments]     ${list_ncc}
    Wait Until Page Contains Element    ${button_dexuat_dhn}    1 min
    Click Element JS    ${button_dexuat_dhn}
    Wait Until Page Contains Element    ${button_dx_chon_ncc}     30s
    Click Element    ${button_dx_chon_ncc}
    FOR      ${item_ncc}     IN ZIP      ${list_ncc}
             Select supplier in popup De xuat DHN    ${item_ncc}
    END
    Click Element    ${checkbox_dx_ko_xet_tonkho}
    Click Element    ${button_dx_xong}
