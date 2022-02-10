*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
*** Keywords ***
Đi đến trang 'Chưa xử lý' Pos Online
    go to    ${url_chua_xu_ly}
    wait until page finish loading
    chua_xu_ly.Đóng popup thông báo mở facebook fanpage

Đóng popup thông báo mở facebook fanpage
    ${check}    run keyword and ignore error    wait element and click      ${button_close_facebook}
    run keyword if    '${check}[0]'=='PASS'     wait until element is not visible    ${button_close_facebook}

Tìm kiếm đơn hàng
    [Arguments]    ${ma_dh_pos}
    Wait Element And Input Text    ${textbox_tim_kiem_dh}       ${ma_dh_pos}
    ${check}     run keyword and return status    wait until element is visible    //span[text()='Mã đơn hàng ${ma_dh_pos}']
    run keyword if    '${check}'=='False'       fail    Không tìm thấy mã đơn hàng '${ma_dh_pos}'

*** Variables ***
${url_chua_xu_ly}                       ${URL}/posonline/#/order/unresolved
${button_close_facebook}                //a[@role='button' and text()='Đóng']
${content_chua_xu_ly}                   //span[text()='Chưa xử lý']
${textbox_tim_kiem_dh}                  //input[@placeholder='Tìm kiếm đơn hàng']