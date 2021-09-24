*** Settings ***
Library           Selenium2Library
Resource          tao_phieu_sx_add_page.robot
Resource          ../share/javascript.robot
Resource          ../share/constants.robot

*** Keywords ***
Input data to Thong tin Sx
    [Arguments]     ${input_ma_phieu}    ${product_code}
    Wait Until Element Is Visible    ${texbox_search_sx_mathang}
    Input Text    ${textbox_ma_phieu_sx}     ${input_ma_phieu}
    Input Text    ${texbox_search_sx_mathang}    ${product_code}
    Wait Until Page Contains Element    ${item_hang_sx_in_dropdownlist}     20s
    Press Key    ${texbox_search_sx_mathang}    ${ENTER_KEY}
    sleep    1s
