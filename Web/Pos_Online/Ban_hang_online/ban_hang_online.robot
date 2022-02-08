*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
*** Keywords ***
Đi đến trang 'Dashboard Pos Online'
    go to   ${url_ban_hang_online}





*** Variables ***
${url_ban_hang_online}                ${URL}/posonline/#/dashboard/analysis
