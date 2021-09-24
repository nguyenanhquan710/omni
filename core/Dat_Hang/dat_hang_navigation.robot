*** Settings ***
Library           Selenium2Library
Resource          ../share/print_preview.robot
Resource          dat_hang_page.robot

*** Variables ***
${menu_giaodich}    //li[a[text()='Giao dịch']]
${domain_dathang}    //li[a[text()='Giao dịch']]//ul[contains(@class, 'sub')]//li/a[text()='Đặt hàng']
${button_dathang_plus}    //article[contains(@class, 'headerContent')]//a[contains(text(), ' Đặt hàng')]
${button_xuly_dathang_in_mhbh}    //div[contains(@class,'header-right')]//a[@title='Xử lý đặt hàng']

*** Keywords ***
Go To Dat Hang from Menu pane
    Click Element    ${menu_giaodich}
    Click Element    ${domain_dathang}
    Click Element    ${button_dathang_plus}
    Deactivate print preview page
    Focus    ${button_close_hoadon1}
    Click Element JS    ${button_close_hoadon1}
