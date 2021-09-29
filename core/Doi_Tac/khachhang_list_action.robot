*** Settings ***
Library           Selenium2Library
Library           String
Library           StringFormat
Resource          doitac_navigation.robot
Resource          ../share/constants.robot
Resource          khachhang_list_page.robot
Resource          ../share/computation.robot
Resource          ../share/Javascript.robot

*** Keywords ***
Go to Khach Hang and get cong no
    [Arguments]    ${input_ma_kh}
    [Timeout]    15 seconds
    Click Element    ${menu_doitac}
    Click Element    ${domain_khachhang}
    Wait Until Element Is Enabled    ${textbox_search_matensdt}
    Input Text    ${textbox_search_matensdt}    ${input_ma_kh}
    Press Key    ${textbox_search_matensdt}    ${ENTER_KEY}
    Wait Until Element Is Enabled    ${cell_no_hientai}
    ${get_no_hientai}    Get Text    ${cell_no_hientai}
    ${get_tong_ban}    Get Text    ${cell_tong_ban}
    ${get_tongban_tru_trahang}    Get Text    ${cell_tong_ban_tru_trahang}
    ${get_no_hientai}    Convert Any To Number    ${get_no_hientai}
    ${get_tong_ban}    Convert Any To Number    ${get_tong_ban}
    ${get_tongban_tru_trahang}    Convert Any To Number    ${get_tongban_tru_trahang}
    Return From Keyword    ${get_no_hientai}    ${get_tong_ban}    ${get_tongban_tru_trahang}

Get ma HD
    [Arguments]    ${input_ma_kh}
    Click Element    ${tab_lichsu_ban_tra}
    ${get_ma_hd}    Get Text    ${cell_tab_lsban_maHD}
    Return From Keyword    ${get_ma_hd}

Get ma Dat Hang
    [Arguments]    ${input_ma_kh}
    Click Element    ${tab_lichsu_dathang}
    ${get_ma_dh}    Get Text    ${cell_tab_lsdat_maDH}
    Return From Keyword    ${get_ma_dh}

Go to Add new Customer
    Wait Until Page Contains Element    ${button_add_new_customer}    2 mins
    Click Element     ${button_add_new_customer}
    Wait Until Page Contains Element    ${textbox_customercode}    2 mins

Select Customer Type
    [Arguments]    ${customer_type}
    ${xpath_radiobutton_bycus}    StringFormat.Format String    ${radiobutton_custumer_type}    ${customer_type}
    Click Element    ${xpath_radiobutton_bycus}

Select location
    [Arguments]    ${cus_location}
    Input data    ${textbox_customer_khuvuc}    ${cus_location}
    ${xpath_dropdown_location}    StringFormat.Format String    ${dropdown_customer_khuvuc}    ${cus_location}
    Wait Until Element Is Enabled    ${xpath_dropdown_location}
    Click Element JS    ${xpath_dropdown_location}
    Press Key    ${textbox_customer_khuvuc}    ${ESC_KEY}

Select ward
    [Arguments]    ${cus_ward}
    Input text    ${textbox_customer_phuongxa}    ${cus_ward}
    ${xpath_dropdown_ward}    StringFormat.Format String    ${dropdown_customer_phuongxa}    ${cus_ward}
    Wait Until Element Is Enabled    ${xpath_dropdown_ward}
    Click Element JS    ${xpath_dropdown_ward}
    Press Key    ${textbox_customer_phuongxa}    ${ESC_KEY}

Select Gender
    [Arguments]    ${customer_gender}
    ${xpath_radiobutton_gender}    StringFormat.Format String    ${radiobutton_customer_gender}    ${customer_gender}
    Click Element JS    ${xpath_radiobutton_gender}

Search customer
    [Arguments]    ${input_ma_kh}
    Wait Until Element Is Enabled    ${textbox_search_matensdt}
    Input Text    ${textbox_search_matensdt}    ${input_ma_kh}
    Press Key    ${textbox_search_matensdt}    ${ENTER_KEY}
    #Wait Until Element Is Enabled    ${tab_nocan_thu}

Search customer and go to tab No can thu tu khach
    [Arguments]    ${input_kh}
    Wait Until Keyword Succeeds    3 times    3s    Search customer    ${input_kh}
    Wait Until Page Contains Element    ${tab_nocan_thu}        50s
    Click Element    ${tab_nocan_thu}

Input data in popup Dieu chinh
    [Arguments]    ${input_giatri}    ${mo_ta}
    Wait Until Page Contains Element    ${textbox_giatri_no_dieuchinh}
    Input Text    ${textbox_giatri_no_dieuchinh}    ${input_giatri}
    Run Keyword If    '${mo_ta}'=='none'    Log    Ingnore input mota    ELSE     Input Text    ${textbox_mota}    ${mo_ta}
    Click Element    ${button_capnhat_dieuchinh}

Select payment method and bank account in popup Thanh toan
    [Arguments]     ${phuong_thuc}     ${tk_ngan_hang}
    ${xp_phuongthuc}      StringFormat.Format String    ${phuong_thuc_in_dropdownlist}    ${phuong_thuc}
    ${xp_taikhoan}      StringFormat.Format String    ${tai_khoan_in_dropdownlist}    ${tk_ngan_hang}
    Click Element    ${cell_chon_phuong_thuc}
    Wait Until Page Contains Element    ${xp_phuongthuc}    15s
    Click Element    ${xp_phuongthuc}
    Sleep    3s
    Click Element    ${textbox_thu_tu_khach_in_customer}
    Wait Until Page Contains Element    ${cell_chon_tai_khoan_nh}   15s
    Click Element    ${cell_chon_tai_khoan_nh}
    Wait Until Page Contains Element    ${xp_taikhoan}    15s
    Click Element    ${xp_taikhoan}

Go to update customer
    [Arguments]     ${input_ma_kh}
    Wait Until Page Contains Element    ${textbox_search_customer}    2 mins
    Input data    ${textbox_search_customer}    ${input_ma_kh}
    Wait Until Page Contains Element    ${button_update_customer}    2 mins
    Click Element JS    ${button_update_customer}

Go to select import or export
    [Arguments]     ${button_import}
    Wait Until Page Contains Element    ${button_file}    2 mins
    Click Element JS    ${button_file}
    Wait Until Page Contains Element    ${button_import}    2 mins
    Click Element JS    ${button_import}

Select checkbox of customer by customer Code
    [Arguments]       ${customer_code}
    ${checkbox_customer_bycode}      StringFormat.Format String    ${checkbox_customercode}    ${customer_code}
    Click Element    ${checkbox_customer_bycode}

Assert info on Merge confirmation popup
    [Arguments]    ${customer1_name}     ${customer1_address}     ${customer2_name}     ${customer2_address}
    ${value_customer1_name_popup}         Get value    ${cell_cus1_name_popup}
    ${value_customer2_name_popup}         Get Value    ${cell_cus2_name_popup}
    ${value_customer1_address_popup}         Get value    ${cell_cus1_address_popup}
    ${value_customer2_address_popup}         Get Value    ${cell_cus2_address_popup}
    Should Be Equal    ${customer1_name}    ${value_customer1_name_popup}
    Should Be Equal    ${customer2_name}    ${value_customer2_name_popup}
    Should Be Equal    ${customer1_address}      ${value_customer1_address_popup}
    Should Be Equal    ${customer2_address}    ${value_customer2_address_popup}

Validate customer info thr API
    [Arguments]    ${customer_code}    ${customer_name}    ${customer_mobile}    ${customer_address}    ${mail_address}
    ${get_ten_kh}    ${get_dienthoai_kh}    ${get_diachi_kh}    ${get_khuvuc_kh}    ${get_phuongxa_kh}    Get info customer frm API    ${customer_code}
    ${get_email_kh}    Get email customer frm API    ${customer_code}
    Should Be Equal As Strings    ${customer_name}    ${get_ten_kh}
    Should Be Equal As Strings    ${customer_mobile}    ${get_dienthoai_kh}
    Should Be Equal As Strings    ${customer_address}    ${get_diachi_kh}
    Should Be Equal As Strings    ${mail_address}    ${get_email_kh}

Generate email for customer
    ${mail}       Generate Random String       5       [LOWER]
    Set Test Variable    \${name_of_gmail}    ${mail}
    ${mail_address}    StringFormat.Format String    ${format_mail}    ${mail}
    Return From Keyword    ${mail_address}

Input data to textbox and press enter key
    [Arguments]    ${locator}   ${search_text}
    Input Type Flex    ${locator}    ${search_text}
    Press Key    ${locator}    ${ENTER_KEY}

Validate customer info search by phone number and email
    [Arguments]    ${input_text}
    ${str_validate}    StringFormat.Format String    ${cell_info_customer_email_and_phonenumber}    ${input_text}
    Wait Until Element Is Visible    ${str_validate}    10s
    Wait Until Element Is Visible    ${button_update_customer}    10s
    Wait Until Element Is Visible    ${button_active_customer}    10s
    Wait Until Element Is Visible    ${button_delete_customer}    10s

Input data and search email customer
    [Arguments]    ${search_text}
    Click Element    ${dropdown_timkiem}
    Wait Until Element Is Visible    ${textbox_search_emailcustomer}
    Clear Element Text    ${textbox_search_emailcustomer}
    Input Type Flex    ${textbox_search_emailcustomer}    ${search_text}
    Press Key    ${textbox_search_emailcustomer}    ${ENTER_KEY}

Input data in popup add customer
    [Arguments]    ${customer_code}    ${customer_name}    ${customer_mobile}    ${customer_address}    ${mail_address}
    Input Text    ${textbox_customercode}    ${customer_code}
    Wait Until Element Is Visible    ${textbox_customername}    30s
    Input Text    ${textbox_customername}    ${customer_name}
    Wait Until Element Is Visible    ${textbox_customermobile}    30s
    Input Text    ${textbox_customermobile}    ${customer_mobile}
    Wait Until Element Is Visible    ${textbox_customer_address}    30s
    Input Text    ${textbox_customer_address}    ${customer_address}
    Wait Until Element Is Visible    ${textbox_customer_email}    30s
    Input Text    ${textbox_customer_email}    ${mail_address}
    Click Element    ${button_customer_luu}

Delete customer using customer code on UI
    [Arguments]    ${customer_code}
    Wait Until Element Is Visible    ${button_delete_customer}    30s
    Click Element    ${button_delete_customer}
    ${button_confirm}    StringFormat.Format String    ${button_confirm_delete_customer}    ${customer_code}
    Wait Until Page Contains Element    ${button_confirm}     30s
    Click Element    ${button_confirm}
