*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        chua_xu_ly.robot
*** Keywords ***
Đi đến trang 'Đã xử lý' Pos Online
    go to    ${url_da_xu_ly}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

Lọc trạng thái giao hàng
    [Documentation]    trạng thái: Chưa sẵn sàng giao' và 'đã sẵn sàng giao'
    [Arguments]    ${trang_thai_giao}
    mouse over      ${button_loc_tt_giao}
    click element    ${button_loc_tt_giao}
    wait element and click    //li[text()='${trang_thai_giao}']

Lấy đơn hàng đầu tiên trong danh sách

*** Variables ***
${url_chua_xu_ly}                       ${URL}/posonline/#/order/resolved
${button_close_facebook}                //a[@role='button' and text()='Đóng']
${content_chua_xu_ly}                   //span[text()='Chưa xử lý']
${textbox_tim_kiem_dh}                  //input[@placeholder='Tìm kiếm đơn hàng']
${button_loc_tt_giao}                   (//span[@class="k-icon k-i-arrow-s"])[2]

*** Variables ***
${url_da_xu_ly}                 ${URL}/posonline/#/order/resolved

