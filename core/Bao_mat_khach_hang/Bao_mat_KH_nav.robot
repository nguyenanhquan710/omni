*** Settings ***
Library           Selenium2Library
Resource          ../share/print_preview.robot
Resource          dat_hang_page.robot
Resource          ../share/javascript.robot

*** Variables ***
${menu_user}    //section[contains(@class,'user')]//span[text()='{0}']   #ten user
${domain_taikhoan}    //section[contains(@class,'user')]//ul//li[a[text()=' Tài khoản']]
${domain_dangxuat}    //section[contains(@class,'user')]//ul//li[a[text()=' Đăng xuất']]

*** Keywords ***
Go to Tai khoan popup
    [Arguments]     ${input_ten_user}
    ${menu}   StringFormat.Format String     ${menu_user}     ${input_ten_user}
    Click Element    ${menu}
    Wait Until Element Is Visible    ${domain_taikhoan}
    Click Element    ${domain_taikhoan}

Delete device
    Wait Until Element Is Visible    ${button_delete_device}    1 min
    Click Element JS    ${button_delete_device}
    Wait Until Element Is Visible    ${button_confirm_popup_ngungtruycap}    1 min
    Click Element JS    ${button_confirm_popup_ngungtruycap}
