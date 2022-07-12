*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Library         DateTime

*** Keywords ***
Đi đến trang 'Chưa xử lý' Pos Online
    go to    ${url_chua_xu_ly}
#    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

Đóng popup thông báo mở facebook fanpage
    ${check}    run keyword and ignore error    wait element and click               ${button_close_facebook}
    run keyword if    '${check}[0]'=='PASS'     wait until element is not visible    ${button_close_facebook}

Tìm kiếm đơn hàng
    [Arguments]    ${ma_dh_pos}
    Wait Element And Input Text                   ${textbox_tim_kiem_dh}       ${ma_dh_pos}
    ${check}     run keyword and return status    wait until element is visible    //span[text()='Mã đơn hàng ${ma_dh_pos}']
    run keyword if    '${check}'=='False'         fail    Không tìm thấy mã đơn hàng '${ma_dh_pos}'

Chuẩn bị hàng
    Wait Element And Click    ${button_xac_nhan_don}
    wait until page finish loading
    Wait Element And Click    ${button_xac_nhan}
    Wait for text to appear on page    Xác nhận giao đơn hàng thành công

Hủy đơn hàng
    [Arguments]    ${order_sn}
    Wait Element And Click    ${button_huy_don}
    wait until page finish loading
    Wait Element And Click    ${dropdownlist_chon_ly_do_huy_don}
    wait until page finish loading
    Wait Element And Click    ${option_het_hang}
    Wait Element And Click    ${button_xac_nhan}
    Wait for text to appear on page    Hủy đơn hàng ${order_sn} thành công!

Chuẩn bị hàng lazada
    Wait Element And Click    ${button_xac_nhan_don}
    wait until page finish loading

Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'
    [Arguments]    ${order_sn}
    FOR    ${i}     IN RANGE    3
        Đi đến trang 'Chưa xử lý' Pos Online
        ${check}    run keyword and return status    Tìm kiếm đơn hàng       ${order_sn}
        exit for loop if    ${check}
        run keyword if      '${i}'=='2'    fail      Đơn hàng '${order_sn}' không nằm trong DS 'Chưa xử lý'
        sleep      10s
    END
    page should contain element        //span[contains(text(),'${order_sn}')]

Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'
    [Arguments]    ${order_sn}
    Đi đến trang 'Chưa xử lý' Pos Online
    FOR     ${i}    IN RANGE      4
        run keyword if      '${i}'!='0'    reload page
        wait until page finish loading
        Wait Element And Input Text    ${textbox_tim_kiem_dh}       ${order_sn}
        wait until page finish loading
        ${check}    run keyword and return status     page should contain    Không tìm thấy đơn hàng nào phù hợp
        exit for loop if     ${check}
        run keyword if      '${i}'=='3'    fail      Đơn hàng "${order_sn}" vẫn nằm trong danh sách 'Chưa xử lý
        sleep      10s
    END

Kiểm tra giao diện hiển thị ra danh sách 2 hàng và button xem thêm
    page should contain element    //div[text()=' Balo cho bé ']
    page should contain element    //div[text()=' Muối sấy Ngọc Yến ']
    page should contain element    ${button_xem_them}
    wait element and click         ${button_xem_them}
    wait until element is visible      ${button_thu_gon}
    page should contain element    //div[text()=' Nắp cốc silicon ']

Kiểm tra số lượng của sản phẩm trong đơn hàng lazada
    [Arguments]    ${order_id}
    page should contain element             //span[contains(text(),'${order_id}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'x2')]

Verify hiển thị đúng ngày đặt hàng của đơn hàng trên sàn lazada
    [Arguments]    ${get_created_at}
    ${date}    Convert Date    ${get_created_at}      result_format=%d/%m/%Y %H:%M
    ${order_time}     get text      ${xpath_ngay_dat}
    should be equal    ${date}      ${order_time}

Veriry hiển thị đúng đơn vị vận chuyển lazada
    [Arguments]    ${order_sn}      ${get_shipping_carrier}
    FOR    ${i}     IN RANGE    3
        ${check}    run keyword and return status    page should contain element    //span[contains(text(),'${order_sn}')]
        run keyword if    '${check}'=='Fasle'     reload page
        exit for loop if    '${check}'=='True'
    END
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'${get_shipping_carrier}')]

Kiểm tra thông tin khách hàng trong đơn
    [Arguments]      ${order_sn}      ${get_ten_KH}
    page should contain element     //span[contains(text(),'${order_sn}')]/../..//div[contains(text(),'${get_ten_KH}')]

Kiểm tra cột tổng đơn hàng Tiki
   [Arguments]     ${order_sn}
    FOR    ${i}    IN RANGE     3
        ${check}    run keyword and return status    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),' đ 100,000 ')]
        run keyword if     '${check}'=='Fasle'     reload page
        exit for loop if   '${check}'=='True'
    END
    page should contain element     //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//h5[contains(text(),'Thanh toán tiền mặt khi nhận hàng ')]

Kiểm tra số lượng sản phẩm trong đơn Tiki
    [Arguments]     ${order_sn}
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'x1')]

Kiểm tra phương thức vận chuyển mô hình dropship trong đơn Tiki
    [Arguments]     ${order_sn}
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'Giao từ nhà bán')]

Kiểm tra phương thức vận chuyển mô hình seller_delivery trong đơn Tiki
    [Arguments]     ${order_sn}
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'Nhà bán vận hành')]

Kiểm tra phương thức vận chuyển mô hình tiki_delivery trong đơn Tiki
    [Arguments]     ${order_sn}
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'Tiki giao hàng')]

Kiểm tra phương thức vận chuyển mô hình cross_border trong đơn Tiki
    [Arguments]     ${order_sn}
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'Giao từ nước ngoài')]

Verify hiển thị đúng ngày đặt hàng của đơn hàng Tiki trên sàn
    [Arguments]    ${get_created_at}
    ${date}    Convert Date      ${get_created_at}     result_format=%d/%m/%Y %H:%M
    ${order_time}     get text    ${xpath_ngay_dat}
    should be equal   ${date}      ${order_time}

Kiểm tra cột trạng thái đơn
    [Arguments]     ${order_sn}     ${get_available_confirm_sla}
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'Chờ xác nhận')]
    ${date}    Convert Date       ${get_available_confirm_sla}    result_format=%d/%m/%Y %H:%M:%S
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//h5[contains(text(),'Xác nhận/giao hàng trước ${date}')]

Check user không có quyền xác nhận hết hàng tiki
    Wait Element And Click     ${button_xac_nhan_don}
    wait until page finish loading
    page should not contain element     ${radio_button_het_hang_tiki}

Xác nhận còn hàng đơn Tiki
    Wait Element And Click    ${button_xac_nhan_don}
    wait until page finish loading
    Wait Element And Click    ${button_xac_nhan}
    Wait for text to appear on page    Xác nhận đơn hàng thành công

Xác nhận hết hàng đơn Tiki
    Wait Element And Click    ${button_xac_nhan_don}
    wait until page finish loading
    wait element and click    ${radio_button_het_hang_tiki}
    Wait Element And Click    ${button_xac_nhan}
    Wait for text to appear on page    Xác nhận đơn hàng thành công

Xác nhận còn hàng hàng loạt đơn tiki
    [Arguments]    ${danh_sach_order_sn}
    ${length}     Get Length     ${danh_sach_order_sn}
    Wait Element And Click       ${button_nhan_don}
    Wait for element to appear on page     ${popup_xac_nhan_giao_hang_loat}
    Wait Element And Click      ${button_xac_nhan}
    Wait for text to appear on page    Xác nhận đơn ${length} đơn hàng thành công.
    Wait Element And Click      ${button_dong_popup}

Xác nhận hết hàng hàng loạt đơn tiki
    [Arguments]    ${danh_sach_order_sn}
    ${length}     Get Length     ${danh_sach_order_sn}
    Wait Element And Click       ${button_nhan_don}
    Wait for element to appear on page     ${popup_xac_nhan_giao_hang_loat}
    wait element and click       ${radio_button_het_hang_tiki}
    Wait Element And Click       ${button_xac_nhan}
    Wait for text to appear on page    Xác nhận đơn ${length} đơn hàng thành công.
    Wait Element And Click      ${button_dong_popup}

Check chọn đơn hàng
    [Arguments]    ${danh_sach_order_sn}
    ${length}     Get Length     ${danh_sach_order_sn}
     FOR     ${i}    IN RANGE     ${length}
        Wait Element And Click    //span[contains(text(),'${danh_sach_order_sn}[${i}]')]/../../../..//input[@class="k-checkbox"]
     END

*** Variables ***
${url_chua_xu_ly}                       ${URL}/posonline/#/order/unresolved
${button_close_facebook}                //a[@role='button' and text()='Đóng']
${content_chua_xu_ly}                   //span[text()='Chưa xử lý']
${textbox_tim_kiem_dh}                  //input[@placeholder='Tìm kiếm đơn hàng']
${button_xac_nhan_don}                 //a[text()=' Xác nhận đơn ']
${button_huy_don}                       //a[text()='Hủy đơn ']
${button_tim_kiem_filter_date}          //span[text()='Tìm kiếm']
${button_xac_nhan}                      //button[text()='Xác nhận ']
${button_huy_bo}                        //button[text()='Huỷ bỏ ']
${dropdownlist_chon_ly_do_huy_don}      //span[text()='Chọn lý do hủy đơn']
${option_het_hang}                      //li[text()='Hết hàng']
${button_xem_them}                      //h5[text()=' Xem thêm ']
${button_thu_gon}                       //h5[text()=' Thu gọn ']
${xpath_ngay_dat}                       //div[@class='cell-order-date']
${xpath_ngay_xac_nhan_giao}
${radio_button_het_hang_tiki}           //span[contains(text(),'Hết hàng')]
${button_nhan_don}                      //a[contains(text(),'Nhận đơn')]
${popup_xac_nhan_giao_hang_loat}        //h3[contains(text(),'Giao hàng loạt')]
${button_dong_popup}                    //button[contains(text(),'Đóng')]
