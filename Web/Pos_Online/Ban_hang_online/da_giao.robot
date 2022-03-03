*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        chua_xu_ly.robot
*** Keywords ***

Đi đến trang 'Đã giao' Pos Online
    go to    ${url_da_giao}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

Kiểm tra đơn hàng ở trong DS 'Đã giao'
    [Arguments]    ${order_sn}
    FOR    ${i}     IN RANGE    3
        Đi đến trang 'Đã giao' Pos Online
        ${check}    run keyword and return status    page should contain element    //span[contains(text(),'${order_sn}')]
        run keyword if    '${check}'=='True'    exit for loop
    END
    page should contain element    //span[contains(text(),'${order_sn}')]

*** Variables ***
${url_da_giao}                      ${URL}/posonline/#/order/completed
