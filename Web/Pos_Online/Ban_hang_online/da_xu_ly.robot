*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Variables ***
${url_da_xu_ly}                 ${URL}/posonline/#/order/resolved

*** Keywords ***
Đi đến trang 'Đã xử lý' Pos Online
    go to    ${url_da_xu_ly}
    wait until page finish loading