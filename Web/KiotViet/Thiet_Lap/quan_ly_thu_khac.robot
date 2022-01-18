*** Settings ***
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Đi đến 'Quản lý thu khác'
    go to   ${url_quan_ly_thu_khac}
    wait until page finish loading

*** Variables ***
${url_quan_ly_thu_khac}                                   ${web_url}/#/Surcharge