*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        chua_xu_ly.robot
*** Keywords ***
Đi đến trang 'Đang giao' Pos Online
    go to    ${url_dang_giao}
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
${button_loc_tt_giao}                   (//span[@class="k-icon k-i-arrow-s"])[2]
${url_dang_giao}                 ${URL}/posonline/#/order/shipping

