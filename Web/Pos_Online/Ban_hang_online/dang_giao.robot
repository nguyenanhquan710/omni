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

Đi đến trang 'Đã giao' Pos Online
    go to    ${url_da_giao}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

Đi đến trang 'Đơn hủy' Pos Online
    go to    ${url_don_huy}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

*** Variables ***
${button_loc_tt_giao}                   (//span[@class="k-icon k-i-arrow-s"])[2]
${url_dang_giao}                 ${URL}/posonline/#/order/shipping
${button_thong_tin_van_chuyen}      //a[contains(text(),'Thông tin vận chuyển')]
${url_da_giao}                      ${URL}/posonline/#/order/completed
${url_don_huy}                  ${URL}/posonline/#/order/cancellation