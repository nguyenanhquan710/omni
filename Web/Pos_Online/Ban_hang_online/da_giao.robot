*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        chua_xu_ly.robot
*** Keywords ***

Đi đến trang 'Đã giao' Pos Online
    go to    ${url_da_giao}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

Tìm kiếm đơn hàng trong tab 'Đã giao"
    [Arguments]    ${order_sn}
    wait element and input text    ${textbox_tim_kiem_dh}     ${order_sn}
    ${check}      run keyword and return status     wait until element is visible     //span[text()='Mã đơn hàng ${order_sn}']
    run keyword if     '${check}'=='False'          fail      Không tìm thấy mã đơn hàng '${order_sn}'
    Wait until page finish loading

Kiểm tra đơn hàng ở trong DS 'Đã giao'
    [Arguments]    ${order_sn}
    FOR    ${i}     IN RANGE    3
        Đi đến trang 'Đã giao' Pos Online
        ${check}    run keyword and return status   Tìm kiếm đơn hàng trong tab 'Đã giao"    ${order_sn}
        exit for loop if     ${check}
        run keyword if    '${check}'=='fail'    fail      Đơn hàng '${order_sn}' không nằm trong DS 'đã giao'
        sleep     ${retry_interval}
    END
    page should contain element    //span[contains(text(),'${order_sn}')]

*** Variables ***
${url_da_giao}                      ${URL}/posonline/#/order/completed
${textbox_tim_kiem_dh}                  //input[@placeholder='Tìm kiếm đơn hàng']
