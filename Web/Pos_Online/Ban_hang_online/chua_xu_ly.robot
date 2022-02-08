*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
*** Keywords ***
Đi đến trang 'Chưa xử lý' Pos Online
    go to    ${url_chua_xu_ly}
    wait until page finish loading
*** Variables ***
${url_chua_xu_ly}           ${URL}/posonline/#/order/unresolved