*** Settings ***
Library           Selenium2Library
Resource          ../share/print_preview.robot

*** Variables ***
${menu_doitac}    //li[a[text()='Đối tác']]
${subdomain_doitac}    //li[a[text()='Đối tác']]//ul[contains(@class, 'sub')]//li//a[text()='Nhà cung cấp']
${subdomain_khachhang}    //li[a[text()='Đối tác']]//ul[contains(@class, 'sub')]//li//a[text()='Khách hàng']
${subdomain_dt_giaohang}    //li[a[text()='Đối tác']]//ul[contains(@class, 'sub')]//li//a[text()='Đối tác giao hàng']
${domain_khachhang}    //li[a[text()='Đối tác']]//ul[contains(@class, 'sub')]//li//a[text()='Khách hàng']

*** Keywords ***
Go to Nha cung cap
    Go to Doi Tac
    Wait Until Element Is Enabled    ${subdomain_doitac}      2 mins
    Click Element    ${subdomain_doitac}

Go to Khach Hang
    Go to Doi Tac
    Wait Until Element Is Enabled    ${subdomain_khachhang}       2 mins
    Click Element    ${subdomain_khachhang}

Go to Doi Tac Giao hang
    Go to Doi Tac
    Wait Until Element Is Enabled    ${subdomain_dt_giaohang}       2 mins
    Click Element    ${subdomain_dt_giaohang}
    Sleep    5s
    Wait Until Element Is Enabled    ${tab_khac}       1 min
    Wait Until Keyword Succeeds    5x    5x    Click Element    ${tab_khac}

Go to Doi Tac
    Wait Until Page Contains Element    ${menu_doitac}    2 mins
    Click Element    ${menu_doitac}
