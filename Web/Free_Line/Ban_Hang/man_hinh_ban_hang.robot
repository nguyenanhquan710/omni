*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Library         ../../../Common/Lib/number.py
*** Keywords ***
Đi đến 'Bán hàng'
    go to   ${url_mh_ban_hang}
    wait until page finish loading

Tìm mặt hàng
    [Arguments]    ${ten_hang_hoa}
    wait element and input text     ${textbox_tim_mat_hang}

*** Variables ***
${url_mh_ban_hang}                                  ${URL}/sale/#/    #https://autofreeline02.kvpos.com:59921/sale/#/
${textbox_tim_mat_hang}                             //input[@placeholder="Tìm mặt hàng (F3)"]
