*** Settings ***
Library           Selenium2Library
Library           StringFormat
Resource          tra_hang_list_page.robot
Resource          ../share/javascript.robot

*** Keywords ***
Search return code
    [Arguments]     ${ma_phieu}
    Wait Until Page Contains Element    ${textbox_theo_ma_phieu_tra}       1 min
    Input data    ${textbox_theo_ma_phieu_tra}    ${ma_phieu}

Search return by customer info
    [Arguments]     ${input_text}
    Wait Until Element Is Visible    ${btn_dropdown_search}    30s
    Click Element    ${btn_dropdown_search}
    ${count}    Set Variable    0
    ${count}    Get Element Count    ${button_tim_kiem_mo_rong}
    Run Keyword If    ${count} > 0    Click Element    ${button_tim_kiem_mo_rong}    ELSE    Log    ignore
    Wait Until Element Is Visible    ${textbox_timkiem_theo_khach_hang}
    Clear Element Text    ${textbox_timkiem_theo_khach_hang}
    Input Text    ${textbox_timkiem_theo_khach_hang}    ${input_text}
    Click Element    ${button_search}
    Sleep    5s

Validate return by customer infor
    [Arguments]    ${return_code}    ${cus_code}    ${cus_name}
    ${str_ma_phieu}     StringFormat.Format String    ${ma_phieu}    ${return_code}
    ${str_khach_hang}     StringFormat.Format String    ${khach_hang}    ${cus_code}    ${cus_name}
    Wait Until Element Is Visible    ${str_ma_phieu}     5s
    Wait Until Element Is Visible    ${str_khach_hang}    5s
    Wait Until Element Is Visible    ${button_th_luu}    5s
