*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot

*** Keywords ***
Đi đến trang 'Dashboard Pos Online'
    go to   ${url_ban_hang_online}
    ${check}    run keyword and ignore error    wait element and click               ${button_close_facebook}
    run keyword if    '${check}[0]'=='PASS'     wait until element is not visible    ${button_close_facebook}

Kiểm tra phân quyền cho User không xem được đơn hàng của 2 kết nối shopee
    Wait Element And Click                                                  ${button_ban_hang_online}
    Wait until page finish loading
    run keyword and ignore error     wait element and click                 ${button_close_facebook}
    Wait Until Element Is Visible                                           ${popup_giai_phap_ban_hang}      20s
    element should contain                                                  ${popup_giai_phap_ban_hang}     Giải pháp quản lý bán hàng sàn TMĐT

Kiểm tra phân quyền cho User không xem được đơn hàng của 2 kết nối lazada
    Wait Element And Click                                                  ${button_ban_hang_online}
    Wait until page finish loading
    run keyword and ignore error     wait element and click                 ${button_close_facebook}
    page should contain element                                             ${button_tu_van_popup_qc}
*** Variables ***
${url_ban_hang_online}              ${URL}/posonline/#/dashboard/analysis
${button_close_facebook}            //a[@role='button' and text()='Đóng']
${content_chua_xu_ly}               //span[text()='Chưa xử lý']
${menu_dashboard}                   //i[@class='fal fa-home-lg-alt']
${menu_don_hang}                    //i[@class='far fa-box-check']
${menu_chua_xu_ly}                  //div[text()=' Chưa xử lý ']
${menu_da_xu_ly}                    //div[text()=' Đã xử lý ']
${menu_dang_giao}                   //div[text()=' Đang giao ']
${menu_da_giao}                     //div[text()=' Đã giao ']
${menu_don_huy}                     //div[text()=' Đơn hủy ']
${menu_tra_hang_hoan_tien}          //div[text()=' Trả hàng/Hoàn tiền ']
${select_all_checkbox}              //input[@id='selectAllOrder']
${dropdownlist_tat_ca_gian_hang}    //span[text()='Tất cả gian hàng']
${date_filter}                      //span[@class='date-filter']
${order_status_chua_xu_ly}          READY_TO_SHIP               #trackingNO = null
${order_status_da_xu_ly}            READY_TO_SHIP               #trackingNo != null
${order_status_dang_giao}           SHIPPED                     # hoặc bằng "TO_CONFIRM_RECEIVE"
${order_status_da_giao}             COMPLETED                   # LogisticsStatus = "LOGISTICS_DELIVERY_DONE"
${order_status_yeu_cau_huy}         IN_CANCEL
${button_ban_hang_online}           //a[text()='Bán hàng Online']
${popup_giai_phap_ban_hang}         //div[@class="advice-header"]
${button_tu_van_popup_qc}           //button[text()='Tôi cần tư vấn thêm']
${popup_dong_toi_can_tu_van}        (//a[@class="k-window-action k-link"])[2]