*** Settings ***
Library           Selenium2Library
Library           Collections
Library           StringFormat
Resource          tra_hang_nhap_list_page.robot
Resource          nhap_hang_list_page.robot
Resource          ../share/computation.robot
Resource          ../share/constants.robot
Resource          ../share/javascript.robot
Resource          ../share/discount.robot
Resource          ../API/api_danhmuc_hanghoa.robot

*** Keywords ***
Add new Tra Hang Nhap
    Click Element    ${button_tra_hang_nhap}
    Wait Until Element Is Enabled    ${textbox_search_trahangnhap}        1 min

Click Purchase Return button from Import Product Form
    [Arguments]        ${purchase_code}
    ${cell_purchase_code_by}       StringFormat.Format String       ${cell_purchase_code}       ${purchase_code}
    Wait Until Page Contains Element    ${cell_purchase_code_by}
    Click Element    ${cell_purchase_code_by}
    Wait Until Element Is Enabled    ${button_trahangnhap_in_importform}
    Click Element     ${button_trahangnhap_in_importform}

Input products and nums to Tra Hang Nhap
    [Arguments]    ${product_code}    ${num}       ${lastest_number}
    [Documentation]    Nhập mã sản phẩm, số lượng
    Wait Until Page Contains Element    ${textbox_search_trahangnhap}    2 mins
    ${target_display_by_product_code}      StringFormat.Format String        ${cell_product_code_display_thn}         ${product_code}
    Wait Until Keyword Succeeds    3 times    10 s    Input data in textbox and wait until it is visible    ${textbox_search_trahangnhap}    ${product_code}    ${dropdown_product_code_display}
    ...    ${target_display_by_product_code}
    ${textbox_quantity_thn}       StringFormat.Format String       ${textbox_quantity_thn}       ${product_code}
    Wait Until Page Contains Element    ${textbox_quantity_thn}    2 mins
    ${lastest_num}    Input number and validate data    ${textbox_quantity_thn}    ${num}    ${lastest_number}    ${cell_lastest_number_thn}
    Return From Keyword    ${lastest_num}

Input products - IMEIs and validate lastest number in Tra Hang Nhap form
    [Arguments]    ${input_product}    ${input_imei_quantity}     ${input_list_imei}      ${lastest_num}
    ${target_display_by_product_code}      StringFormat.Format String        ${cell_product_code_display_thn}         ${input_product}
    ${lastest_num}      Input product and its imei to any form and return lastest number    ${textbox_search_trahangnhap}    ${input_product}     ${input_imei_quantity}       ${dropdown_product_code_display}    ${textbox_input_serial_num_thn}    ${dropdown_item_imei_display_thn}    ${target_display_by_product_code}
        ...    ${tag_imei_thn}    ${lastest_num}     @{input_list_imei}
    Return From Keyword    ${lastest_num}

Input VND discount for return purchase product
        [Arguments]    ${input_giamgia_vnd}    ${result_new_price}
        [Timeout]    5 minutes
        Click Element JS    ${button_changeprice_thn}
        Wait Until Element Is Visible     ${textbox_discount_thn}    3s
        Wait Until Keyword Succeeds    3 times    20 s    Input data     ${textbox_discount_thn}    ${input_giamgia_vnd}
        #Press Key    ${textbox_discount_percentage_thn}    ${ESC_KEY}
        ${newprice_ui}    Get New price from UI    ${button_changeprice_thn}
        Should Be Equal As Numbers    ${newprice_ui}    ${result_new_price}

Input VND discount by product code for return purchase product
        [Arguments]    ${input_product_code}     ${input_giamgia_vnd}    ${result_new_price}
        [Timeout]    5 minutes
        ${button_changeprice_by_productcode_thn}       StringFormat.Format String       ${button_changeprice_by_productcode_thn}      ${input_product_code}
        Click Element JS    ${button_changeprice_by_productcode_thn}
        Wait Until Element Is Visible     ${textbox_discount_thn}    3s
        Wait Until Keyword Succeeds    3 times    20 s    Input data     ${textbox_discount_thn}    ${input_giamgia_vnd}
        ${button_changeprice_by_productcode_thn}       StringFormat.Format String       ${button_changeprice_by_productcode_thn}        ${input_product_code}
        ${newprice_ui}    Get New price from UI    ${button_changeprice_by_productcode_thn}
        Should Be Equal As Numbers    ${newprice_ui}    ${result_new_price}

Input % discount for return purchase product
        [Arguments]    ${input_discount_percentage}    ${input_result_newprice_by_vnd}
        [Timeout]    5 minutes
        Click Element JS    ${button_changeprice_thn}
        Wait Until Page Contains Element    ${button_discount_percentage_thn}
        Click Element JS    ${button_discount_percentage_thn}
        Wait Until Page Contains Element    ${textbox_discount_percentage_thn}    3s
        Wait Until Keyword Succeeds    3 times    20 s    Input data    ${textbox_discount_percentage_thn}    ${input_discount_percentage}
        #Press Key    ${textbox_discount_percentage_thn}    ${ESC_KEY}
        ${newprice_ui}    Get New price from UI    ${button_changeprice_thn}
        Should Be Equal As Numbers    ${newprice_ui}    ${input_result_newprice_by_vnd}

Input % discount by product code for return purchase product
        [Arguments]    ${input_product_code}       ${input_discount_percentage}    ${input_result_newprice_by_vnd}
        [Timeout]    5 minutes
        ${button_changeprice_by_productcode_thn}       StringFormat.Format String       ${button_changeprice_by_productcode_thn}      ${input_product_code}
        Click Element JS    ${button_changeprice_by_productcode_thn}
        Wait Until Page Contains Element    ${button_discount_percentage_thn}
        Click Element JS    ${button_discount_percentage_thn}
        Wait Until Page Contains Element    ${textbox_discount_percentage_thn}    3s
        Wait Until Keyword Succeeds    3 times    20 s    Input data    ${textbox_discount_percentage_thn}    ${input_discount_percentage}
        #Press Key    ${textbox_discount_percentage_thn}    ${ESC_KEY}
        ${button_changeprice_by_productcode_thn}       StringFormat.Format String       ${button_changeprice_by_productcode_thn}        ${input_product_code}
        ${newprice_ui}    Get New price from UI    ${button_changeprice_by_productcode_thn}
        Should Be Equal As Numbers    ${newprice_ui}    ${input_result_newprice_by_vnd}

Input new price of return purchase product
        [Arguments]    ${input_giamoi}
        [Timeout]    5 minutes
        Click Element JS    ${button_changeprice_thn}
        Wait Until Page Contains Element    ${textbox_newprice_thn}    3s
        Wait Until Keyword Succeeds    3 times    20 s    Input data    ${textbox_newprice_thn}    ${input_giamoi}
        #Press Key    ${textbox_discount_percentage_thn}    ${ESC_KEY}
        ${newprice_ui}    Get New price from UI    ${button_changeprice_thn}
        Should Be Equal As Numbers    ${newprice_ui}    ${input_giamoi}

Input new price by product code of return purchase product
        [Arguments]    ${input_product_code}      ${input_giamoi}
        [Timeout]    5 minutes
        ${button_changeprice_by_productcode_thn}       StringFormat.Format String       ${button_changeprice_by_productcode_thn}      ${input_product_code}
        Click Element JS    ${button_changeprice_by_productcode_thn}
        Wait Until Page Contains Element    ${textbox_newprice_thn}    3s
        Wait Until Keyword Succeeds    3 times    20 s    Input data    ${textbox_newprice_thn}    ${input_giamoi}
        ${button_changeprice_by_productcode_thn}       StringFormat.Format String       ${button_changeprice_by_productcode_thn}        ${input_product_code}
        ${newprice_ui}    Get New price from UI    ${button_changeprice_by_productcode_thn}
        Should Be Equal As Numbers    ${newprice_ui}    ${input_giamoi}

Input VND Purchase Return Discount
    [Arguments]    ${input_purchase_return_discount}
    [Timeout]    5 minutes
    Wait Until Page Contains Element    ${button_purchase_return_discount}    3s
    Click Element JS    ${button_purchase_return_discount}
    Wait Until Keyword Succeeds    3 times    20 s    Press Key    ${textbox_purchase_return_discount}    ${input_purchase_return_discount}
    ${discount_ui}    Get New price from UI    ${button_purchase_return_discount}
    Should Be Equal As Numbers    ${discount_ui}    ${input_purchase_return_discount}

Input % Purchase Return Discount
     [Arguments]    ${input_purchase_return_discount}    ${result_discount_by_vnd}
     [Timeout]    5 minutes
     Wait Until Page Contains Element    ${button_purchase_return_discount}    3s
     Click Element JS    ${button_purchase_return_discount}
     Wait Until Page Contains Element    ${button_purchase_return_discount_ratio}    10s
     Click Element    ${button_purchase_return_discount_ratio}
     Wait Until Page Contains Element    ${textbox_purchase_return_ratio_discount}    10s
     Wait Until Keyword Succeeds    3 times    5s    Input text     ${textbox_purchase_return_ratio_discount}    ${input_purchase_return_discount}
     ${discount_ui}    Get New price from UI    ${button_purchase_return_discount}
     Should Be Equal As Numbers    ${discount_ui}    ${result_discount_by_vnd}

Input Supplier in THN form
    [Arguments]    ${input_supplier}        ${supplier_name}
    Wait Until Page Contains Element    ${textbox_input_supplier}    1 min
    Wait Until Keyword Succeeds    3 times    10 s    Input data and click item in dropdownlist     ${textbox_input_supplier}      ${input_supplier}      ${item_supplier_name_in_dropdown}       ${supplier_name}       ${cell_supplier_name_finished}

Input Suppplier code and paid for supplier
    [Arguments]    ${input_supplier}    ${input_paid_for_supplier}      ${result_must_paid}      ${supplier_name}
    Input Supplier in THN form      ${input_supplier}    ${supplier_name}
    Wait Until Keyword Succeeds    3 times    20 s    Input paid for supplier and validate   ${input_paid_for_supplier}    ${result_must_paid}

Input paid for supplier and validate
    [Arguments]    ${input_paid_for_supplier}    ${result_must_paid}
    Wait Until Keyword Succeeds    3 times    2 s    Input data    ${textbox_paid_for_supplier}    ${input_paid_for_supplier}
    ${cell_change_to_customer}    Get Change to customer from UI    ${cell_add_to_debt}
    ${result_add_to_debt}    Minus    ${result_must_paid}    ${input_paid_for_supplier}
    Should Be Equal As Numbers    ${result_add_to_debt}    ${cell_change_to_customer}

Input purchase return Code
    [Arguments]        ${input_purchase_return_code}
    Input text      ${textbox_purchase_return_code}           ${input_purchase_return_code}

Input quantity in Purchase Return Form
     [Arguments]       ${input_product_code}      ${input_quantity}       ${lastest_num}
     ${textbox_quantity_thn}       StringFormat.Format String       ${textbox_quantity_thn}       ${input_product_code}
     Wait Until Page Contains Element    ${textbox_quantity_thn}    2 mins
     ${lastest_num}    Input number and validate data    ${textbox_quantity_thn}    ${input_quantity}    ${lastest_num}    ${cell_lastest_number_thn}
     Return From Keyword    ${lastest_num}

Input imeis to Purchase Return form and return lastest number
      [Arguments]    ${input_ma_sp}     ${input_number_imei}     ${lastest_num}     @{list_imei}
      ${textbox_imei_by_productcode}       StringFormat.Format String      ${textbox_input_imei_by_productcode}       ${input_ma_sp}
      ${list_imei}       Convert String to List      @{list_imei}
      ${index_imei}    Set Variable    -1
      FOR    ${imei}    IN    @{list_imei}
          ${index_imei}    Evaluate    ${index_imei} + 1
          ${item_imei}    Get From List    ${list_imei}    ${index_imei}
          Wait Until Keyword Succeeds    3 times    3 s      Input every single imei and validate data    ${textbox_imei_by_productcode}    ${item_imei}     ${dropdown_item_imei_display_thn}       ${tag_imei_thn}
      END
      ${result_lastest_number}    sum    ${input_number_imei}    ${lastest_num}
      Return From Keyword    ${result_lastest_number}

Input VND Discount for Purchase Return and validate value from Purchase form
      [Arguments]    ${input_purchase_return_discount}
      [Timeout]    5 minutes
      Wait Until Page Contains Element    ${button_purchase_return_discount}    3s
      Click Element JS    ${button_purchase_return_discount}
      Wait Until Keyword Succeeds    3 times    20 s    Input data    ${textbox_purchase_return_discount_from_purchase_form}    ${input_purchase_return_discount}
      ${discount_ui}    Get New price from UI    ${textbox_purchase_return_discount_from_purchase_form}
      Should Be Equal As Numbers    ${discount_ui}    ${input_purchase_return_discount}

Open popup Chi phi nhap hoan lai and select returned expenses
      [Arguments]     ${list_cpnh}      ${total_returned_expense}
      [Timeout]   5 minutes
      Wait Until Page Contains Element    ${button_chiphi_nhap_hoanlai}   15s
      Click Element    ${button_chiphi_nhap_hoanlai}
      Sleep    3s
      FOR    ${item_cpnh}      IN ZIP      ${list_cpnh}
           ${chk_cpnh}     StringFormat.Format String    ${checkbox_ma_chihphi_hoanlai}    ${item_cpnh}
           Click Element    ${chk_cpnh}
      END
      ${total_expense_ui}   Get New price from UI    ${cell_chiphi_nhap_hoanlai}
      Should Be Equal As Numbers    ${total_returned_expense}    ${total_expense_ui}
      Click Element    ${button_close_popup_chiphi_nhap_hoanlai}

Input new purchase return discount
      [Arguments]    ${input_purchase_return_discount}
      [Timeout]    5 minutes
      Wait Until Page Contains Element    ${button_purchase_return_discount}    3s
      Click Element JS    ${button_purchase_return_discount}
      Wait Until Keyword Succeeds    3 times    5s   Input data       ${textbox_thn_giamgia_moi}    ${input_purchase_return_discount}
      ${discount_ui}    Get New price from UI    ${button_purchase_return_discount}
      Should Be Equal As Numbers    ${discount_ui}    ${input_purchase_return_discount}

Input new price for multi row product in THN form
      [Arguments]    ${location_giatralai}      ${input_giamoi}
      [Timeout]    5 minutes
      Click Element    ${location_giatralai}
      Wait Until Page Contains Element    ${textbox_newprice_thn}    3s
      Wait Until Keyword Succeeds    3 times    2s    Input Text    ${textbox_newprice_thn}    ${input_giamoi}
      ${newprice_ui}    Get New price from UI    ${location_giatralai}
      Should Be Equal As Numbers    ${newprice_ui}    ${input_giamoi}

Input % discount for multi row product in THN form
    [Arguments]     ${location_giatralai}     ${input_discount_percentage}    ${input_result_newprice_by_vnd}
    [Timeout]    5 minutes
    Click Element    ${location_giatralai}
    Wait Until Page Contains Element    ${button_discount_percentage_thn}
    Click Element JS    ${button_discount_percentage_thn}
    Wait Until Page Contains Element    ${textbox_discount_percentage_thn}    3s
    Wait Until Keyword Succeeds    3 times    20 s    Input data    ${textbox_discount_percentage_thn}    ${input_discount_percentage}
    ${newprice_ui}    Get New price from UI    ${location_giatralai}
    Should Be Equal As Numbers    ${newprice_ui}    ${input_result_newprice_by_vnd}

Input VND discount for multi row product in THN form
    [Arguments]      ${location_giatralai}   ${input_giamgia_vnd}    ${result_new_price}
    [Timeout]    5 minutes
    Click Element    ${location_giatralai}
    Wait Until Page Contains Element    ${button_discount_vnd_thn}
    Click Element JS    ${button_discount_vnd_thn}
    Wait Until Element Is Visible     ${textbox_discount_thn}    3s
    Wait Until Keyword Succeeds    3 times    20 s    Input data     ${textbox_discount_thn}    ${input_giamgia_vnd}
    ${newprice_ui}    Get New price from UI    ${location_giatralai}
    Should Be Equal As Numbers    ${newprice_ui}    ${result_new_price}

Add row and input data for proudct in THN form
    [Arguments]     ${input_product}     ${input_product_id}     ${list_num}      ${list_change}      ${list_change_type}     ${list_newprice}    ${lastest_num}
    Wait Until Page Contains Element    ${textbox_nh_search_hh}    2 mins
    ${target_display_by_product_code}      StringFormat.Format String        ${cell_product_code_display_thn}         ${input_product}
    Wait Until Keyword Succeeds    3 times    10 s    Input data in textbox and wait until it is visible    ${textbox_search_trahangnhap}    ${input_product}    ${dropdown_product_code_display}
    ...    ${target_display_by_product_code}
    ${list_num}     Convert string to list      ${list_num}
    ${list_change}      Convert string to list      ${list_change}
    ${list_change_type}      Convert string to list      ${list_change_type}
    ${index}      Set Variable    -1
    FOR        ${item_change}    ${item_num}      ${item_change_type}    ${item_newprice}        IN ZIP       ${list_change}     ${list_num}      ${list_change_type}    ${list_newprice}
         ${index}      Sum    ${index}    1
         ${index}      Set Variable If    ${index}>0    1      0
         ${index}      Replace floating point    ${index}
         ${button_thn_them_dong}     StringFormat.Format String    ${button_thn_them_dong}    ${input_product_id}
         ${textbox_soluong_row}     StringFormat.Format String    ${textbox_thn_soluong_in_row}      ${input_product_id}    ${index}
         ${button_giatralai}    StringFormat.Format String    ${button_thn_giatralai_in_row}     ${input_product_id}     ${index}
         Run Keyword If    ${index}==0     Log    Ingore add row       ELSE      Click Element     ${button_thn_them_dong}
         Wait Until Page Contains Element    ${textbox_soluong_row}    2 mins
         ${lastest_num}    Input number and validate data    ${textbox_soluong_row}    ${item_num}    ${lastest_num}    ${cell_lastest_number_thn}
         Run keyword if    0<${item_change}<100 and '${item_change_type}'=='dis'    Wait Until Keyword Succeeds    3 times    2s    Input % discount for multi row product in THN form
         ...      ${button_giatralai}   ${item_change}    ${item_newprice}    ELSE IF    ${item_change}>100 and '${item_change_type}'=='dis'    Wait Until Keyword Succeeds    3 times    2s
         ...    Input VND discount for multi row product in THN form       ${button_giatralai}    ${item_change}    ${item_newprice}    ELSE IF     '${item_change_type}'=='change'    Wait Until Keyword Succeeds    3 times    2s      Input new price for multi row product in THN form    ${button_giatralai}   ${item_change}     ELSE      Log    ignore
    END
    Return From Keyword    ${lastest_num}

Add row and input data for imei proudct in THN form
    [Arguments]     ${input_product}     ${input_product_id}    ${list_imei}     ${list_num}      ${list_change}      ${list_change_type}     ${list_newprice}    ${lastest_num}
    Wait Until Page Contains Element    ${textbox_nh_search_hh}    2 mins
    ${target_display_by_product_code}      StringFormat.Format String        ${cell_product_code_display_thn}         ${input_product}
    Wait Until Keyword Succeeds    3 times    2s    Input data in textbox and wait until it is visible    ${textbox_search_trahangnhap}    ${input_product}    ${dropdown_product_code_display}
    ...    ${target_display_by_product_code}
    ${list_num}     Convert string to list      ${list_num}
    ${list_change}      Convert string to list      ${list_change}
    ${list_change_type}      Convert string to list      ${list_change_type}
    ${index}      Set Variable    -1
    FOR        ${item_change}    ${item_num}      ${item_change_type}    ${item_newprice}      ${item_imei}    IN ZIP       ${list_change}     ${list_num}      ${list_change_type}    ${list_newprice}    ${list_imei}
         ${index}      Sum    ${index}    1
         ${index}      Set Variable If    ${index}>0    1      0
         ${index}      Replace floating point    ${index}
         ${lastest_num}    Sum    ${lastest_num}    ${item_num}
         ${button_thn_them_dong}     StringFormat.Format String    ${button_thn_them_dong}    ${input_product_id}
         ${textbox_soluong_row}     StringFormat.Format String    ${textbox_thn_soluong_in_row}      ${input_product_id}    ${index}
         ${textbox_imei}     StringFormat.Format String    ${textbox_thn_imei_in_row}    ${input_product_id}      ${index}
         ${textbox_imei}     Set Variable If    ${index}==0      ${textbox_input_serial_num_thn}     ${textbox_imei}
         ${button_giatralai}    StringFormat.Format String    ${button_thn_giatralai_in_row}     ${input_product_id}     ${index}
         Run Keyword If    ${index}==0     Log    Ingore add row       ELSE      Click Element     ${button_thn_them_dong}
         Wait Until Keyword Succeeds    3 times    8 s    Input imei incase multi row to THN form   ${input_product_id}    ${textbox_imei}
         ...    //em[contains(text(),'{0}')]      ${item_imei}
         Run keyword if    0<${item_change}<100 and '${item_change_type}'=='dis'    Wait Until Keyword Succeeds    3 times    2s    Input % discount for multi row product in THN form
         ...      ${button_giatralai}   ${item_change}    ${item_newprice}    ELSE IF    ${item_change}>100 and '${item_change_type}'=='dis'    Wait Until Keyword Succeeds    3 times    2s
         ...    Input VND discount for multi row product in THN form       ${button_giatralai}    ${item_change}    ${item_newprice}    ELSE IF     '${item_change_type}'=='change'    Wait Until Keyword Succeeds    3 times    2s      Input new price for multi row product in THN form    ${button_giatralai}   ${item_change}     ELSE      Log    ignore
    END
    Return From Keyword    ${lastest_num}

Input imei incase multi row to THN form
    [Arguments]    ${input_pr_id}    ${textbox_input_imei}    ${item_imei_indropdown}     ${list_imei}
    ${index_imei}    Set Variable    -1
    FOR    ${imei}    IN    @{list_imei}
        ${textbox_input_imei}    StringFormat.Format String    ${textbox_input_imei}    ${input_pr_id}
        ${index_imei}    Evaluate    ${index_imei} + 1
        ${item_imei}    Get From List    ${list_imei}    ${index_imei}
        Wait Until Keyword Succeeds    3 times    2s    Input data in textbox and click item in dropdown      ${textbox_input_imei}    ${item_imei}
        ...    ${item_imei_indropdown}
    END

Input num for multi row product in THN form
    [Arguments]     ${input_product_id}     ${list_num}     ${index}
    ${list_num}     Convert string to list      ${list_num}
    FOR        ${item_num}         IN ZIP         ${list_num}
         ${index}      Sum    ${index}    1
         ${index}      Replace floating point    ${index}
         ${textbox_soluong_row}     StringFormat.Format String    ${textbox_thn_soluong_in_row}      ${input_product_id}    ${index}
         Input data    ${textbox_soluong_row}    ${item_num}
    END
    Return From Keyword    ${index}

Input líst imeis for multi row product in THN form
    [Arguments]     ${input_product_id}    ${list_imei}     ${index}
    ${index1}     Set Variable    -1
    FOR        ${item_imei}    IN ZIP      ${list_imei}
         ${index}      Sum    ${index}    1
         ${index1}      Sum    ${index1}    1
         ${index}      Replace floating point    ${index}
         ${index1}      Replace floating point    ${index1}
         ${textbox_imei}     StringFormat.Format String    ${textbox_thn_imei_in_row}    ${input_product_id}      ${index}
         ${textbox_imei}     Set Variable If    ${index1}==0      ${textbox_input_serial_num_thn}     ${textbox_imei}
         Wait Until Keyword Succeeds    3 times    2s    Input imei incase multi row to THN form   ${input_product_id}    ${textbox_imei}
         ...    //em[contains(text(),'{0}')]      ${item_imei}
    END
    Return From Keyword    ${index}
