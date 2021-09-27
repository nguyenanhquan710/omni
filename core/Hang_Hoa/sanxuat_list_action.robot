*** Settings ***
Library           Selenium2Library
Library           StringFormat
Resource          sanxuat_list_page.robot

*** Keywords ***
Go to select export file manufacturing
    [Arguments]   ${button_export}
    Wait Until Page Contains Element    ${button_xuatfile_phieu_sx}    1 mins
    Click Element     ${button_xuatfile_phieu_sx}
    Wait Until Page Contains Element    ${button_export}    1 mins
    Click Element    ${button_export}
