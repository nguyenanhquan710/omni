*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource        chua_xu_ly.robot
Resource        da_xu_ly.robot
*** Keywords ***

Đi đến trang 'Đơn hủy' Pos Online
    go to    ${url_don_huy}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

Kiểm tra đơn hàng ở trong DS 'Đơn hủy'
    [Arguments]    ${order_sn}
    FOR    ${i}     IN RANGE    3
        Đi đến trang 'Đơn hủy' Pos Online
        ${check}    run keyword and return status   Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    page should contain element    //span[contains(text(),'${order_sn}')]
        run keyword if    '${check}'=='True'    exit for loop
    END
    page should contain element    //span[contains(text(),'${order_sn}')]

Test thao tác từ chối hủy đơn hàng có trackingNo trên POS Online
    [Arguments]    ${order_sn}
    Đi đến trang 'Đơn hủy' Pos Online
    Wait Element And Click      //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//a[contains(text(),'Từ chối')]
    Wait Element And Click              ${button_popup_xac_nhan}
    page should contain    Từ chối hủy đơn ${order_sn} thành công
    reload page
    wait until page finish loading
    page should not contain element    //span[contains(text(),'${order_sn}')]
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'     ${order_sn}
    page should contain element     //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'Chờ lấy hàng')]

Test thao tác từ chối hủy đơn hàng không có trackingNo trên POS Online
    [Arguments]    ${order_sn}
    Đi đến trang 'Đơn hủy' Pos Online
    Wait Element And Click      //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//a[contains(text(),'Từ chối')]
    Wait Element And Click              ${button_popup_xac_nhan}
    page should contain    Từ chối hủy đơn ${order_sn} thành công
    reload page
    wait until page finish loading
    page should not contain element    //span[contains(text(),'${order_sn}')]
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_sn}
    page should contain element     //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'Chờ xác nhận')]

Test thao tác không đồng ý hủy đơn hàng trên POS Online
    [Arguments]    ${order_sn}
    Đi đến trang 'Đơn hủy' Pos Online
    Wait Element And Click              //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//a[contains(text(),'Đồng ý')]
    Wait Element And Click              ${button_popup_huy}
    page should contain element    //span[contains(text(),'${order_sn}')]

Test thao tác " Đồng ý " hủy đơn hàng trên POS Online
    [Arguments]    ${order_sn}
    Đi đến trang 'Đơn hủy' Pos Online
    Wait Element And Click              //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//a[contains(text(),'Đồng ý')]
    Wait Element And Click              ${button_popup_xac_nhan}
    page should contain         Đồng ý hủy đơn ${order_sn} thành công
    reload page
    wait until page finish loading
    wait until keyword succeeds    3x    1s    page should not contain element    //span[contains(text(),'${order_sn}')]

*** Variables ***
${url_don_huy}                  ${URL}/posonline/#/order/cancellation
#${button_dong_y_huy}                //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//a[contains(text(),'Đồng ý')]
#${button_tu_choi_huy}               //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//a[contains(text(),'Từ chối')]
${button_popup_xac_nhan}              //button[text()='Xác nhận ']
${button_popup_huy}                    //button[text()=' Hủy bỏ ']