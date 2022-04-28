*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        chua_xu_ly.robot

*** Keywords ***
Đi đến trang 'Đang giao' Pos Online
    go to    ${url_dang_giao}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

Kiểm tra đơn hàng ở trong DS 'Đang giao'
    [Arguments]    ${order_sn}
    FOR    ${i}     IN RANGE    3
        Đi đến trang 'Đang giao' Pos Online
        ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    page should contain element    //span[contains(text(),'${order_sn}')]
        run keyword if    '${check}'=='True'    exit for loop
    END
    page should contain element    //span[contains(text(),'${order_sn}')]

Kiểm tra cột tổng đơn hàng
    [Arguments]    ${order_sn}
    FOR     ${i}        IN RANGE    3
        ${check}    run keyword and return status    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),' đ 50,000 ')]
        run keyword if    '${check}'=='Fasle'     reload page
        wait until page finish loading
        exit for loop if  '${check}'=='True'
    END
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//h5[contains(text(),'Thanh toán khi nhận hàng')]

Verify hiển thị đúng ngày đặt hàng của đơn hàng trên sàn
    [Arguments]    ${get_created_at}
    ${date}    Convert Date    ${get_created_at}      result_format=%Y-%m-%d %H:%M:%S.%f
    ${time}    add time to date     ${date}     7 hours     result_format=%d/%m/%Y %H:%M
    ${order_time}     get text    //div[@class='cell-order-date']
    should be equal    ${time}      ${order_time}

Verify thông tin đơn hàng ở tab Đang giao
    [Arguments]    ${order_sn}      ${get_shipping_carrier}     ${get_tracking_no}      ${get_item_name}
    Đi đến trang 'Đang giao' Pos Online
    Tìm kiếm đơn hàng    ${order_sn}
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'${get_shipping_carrier}')]
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'Đã giao cho ĐVVC')]
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//h5[contains(text(),'${get_tracking_no}')]
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'${get_item_name}')]

Kiểm tra nút thông tin vận chuyển tab 'Đang giao'
    [Arguments]    ${order_sn}      ${get_shipping_carrier}         ${get_tracking_no}
    Tìm kiếm đơn hàng    ${order_sn}
    Wait Element And Click    ${button_thong_tin_van_chuyen}
    wait until page finish loading
    page should contain     Vận chuyển bởi ${get_shipping_carrier} - ${get_tracking_no}

Verify hiển thị đúng số lượng của sản phẩm trong đơn hàng
    page should contain element             //span[contains(text(),'')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'x1')]

*** Variables ***
${button_loc_tt_giao}                   (//span[@class="k-icon k-i-arrow-s"])[2]
${url_dang_giao}                        ${URL}/posonline/#/order/shipping
${button_thong_tin_van_chuyen}          //a[contains(text(),'Thông tin vận chuyển')]
${url_da_giao}                          ${URL}/posonline/#/order/completed
${url_don_huy}                          ${URL}/posonline/#/order/cancellation