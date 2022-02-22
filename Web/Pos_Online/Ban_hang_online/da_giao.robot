*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        chua_xu_ly.robot
*** Keywords ***

Đi đến trang 'Đã giao' Pos Online
    go to    ${url_da_giao}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

*** Variables ***
${url_da_giao}                      ${URL}/posonline/#/order/completed
