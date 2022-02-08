*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
*** Keywords ***
Đi đến trang 'Dashboard Pos Online'
    go to   ${url_ban_hang_online}
    ${check}    run keyword and ignore error    wait element and click      ${button_close_facebook}
    run keyword if    '${check}[0]'=='PASS'     wait until element is not visible    ${button_close_facebook}

Click mục 'Chưa xử lý'
    wait element and click    ${content_chua_xu_ly}
    wait until element is visible    id=kt_content

*** Variables ***
${url_ban_hang_online}                  ${URL}/posonline/#/dashboard/analysis
${button_close_facebook}                //a[@role='button' and text()='Đóng']
${content_chua_xu_ly}                   //span[text()='Chưa xử lý']

