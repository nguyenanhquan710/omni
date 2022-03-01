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

Chuẩn bị hàng
    Wait Element And Click    ${button_chuan_bi_hang}
    wait until page finish loading
    Wait Element And Click    ${button_xac_nhan}
    Wait for text to appear on page    Xác nhận giao đơn hàng thành công

Hủy đơn hàng
    Wait Element And Click    ${button_huy_don}
    wait until page finish loading
    Wait Element And Click    ${dropdownlist_chon_ly_do_huy_don}
    wait until page finish loading
    Wait Element And Click    ${option_het_hang}
    Wait Element And Click    ${button_xac_nhan}
    Wait for text to appear on page    Hủy đơn hàng ${order_sn} thành công!

Chuẩn bị hàng lazada
    Wait Element And Click    ${button_chuan_bi_hang}
    wait until page finish loading
*** Variables ***
${url_chua_xu_ly}                       ${URL}/posonline/#/order/unresolved
${button_close_facebook}                //a[@role='button' and text()='Đóng']
${content_chua_xu_ly}                   //span[text()='Chưa xử lý']
${textbox_tim_kiem_dh}                  //input[@placeholder='Tìm kiếm đơn hàng']
${button_chuan_bi_hang}                 //a[text()=' Chuẩn bị hàng ']
${button_huy_don}                       //a[text()='Hủy đơn ']
${button_tim_kiem_filter_date}          //span[text()='Tìm kiếm']
${button_xac_nhan}                      //button[text()='Xác nhận ']
${button_huy_bo}                        //button[text()='Huỷ bỏ ']
${dropdownlist_chon_ly_do_huy_don}      //span[text()='Chọn lý do hủy đơn']
${option_het_hang}                      //li[text()='Hết hàng']
${button_xem_them}                      //h5[text()=' Xem thêm ']
${button_thu_gon}                       //h5[text()=' Thu gọn ']