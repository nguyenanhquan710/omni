*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Library         ../../../Common/Lib/number.py
Resource        chua_xu_ly.robot
*** Keywords ***
Đi đến 'Bán hàng'
    go to   ${url_mh_ban_hang}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

Tìm mặt hàng trên MHBH
    [Arguments]    ${ten_hang_hoa}
    wait element and input text     ${textbox_tim_mat_hang}    ${ten_hang_hoa}
    run keyword and ignore error     wait until element is visible    (${popup_goi_y_ten_hh})[1]
    run keyword and ignore error    element should contain      (${popup_goi_y_ten_hh})[1]    ${ten_hang_hoa}
    press keys      ${textbox_tim_mat_hang}    ENTER
    run keyword and ignore error     wait until element is visible    //div[text()='${ten_hang_hoa}']

Thông báo gợi ý tìm kiếm
    [Arguments]     ${message}
    wait until element is visible      ${popup_not_found}
    wait until keyword succeeds      2x    2s    element should contain    ${popup_not_found}    ${message}

Tìm Khách hàng
    [Arguments]    ${ten_kh_hang}    # hoặc mã KH, hoặc số điên thoại
    wait element and input text     ${textbox_tim_kh}     ${ten_kh_hang}
    wait until element is visible      //div[contains(text(),'${ten_kh_hang}')]
    press keys      ${textbox_tim_kh}    ENTER
    run keyword and ignore error      wait until element is not visible    ${textbox_tim_kh}

Nhập giảm giá sản phẩm VND
    [Arguments]      ${so_tien_giam}
    wait until page finish loading
    ${chec_vnd}    run keyword and return status      wait until element is visible    ${button_select_VND}    timeout=2s
    run keyword if    '${chec_vnd}'=='False'    click element      ${button_not_select_VND}
    clear element text      ${textbox_giam_gia}
    wait element and input text      ${textbox_giam_gia}     ${so_tien_giam}

Click sửa giá sản phẩm
    wait element and click     ${bottom_sua_gia_sp}

Nhập giảm giá sản phẩm %
    [Arguments]      ${so_phan_tram}
    wait until page finish loading
    ${chec_vnd}    run keyword and return status      wait until element is visible    ${button_select_percent}    timeout=2s
    run keyword if    '${chec_vnd}'=='False'    click element      ${button_not_select_percent}
    wait element and input text      ${textbox_giam_gia}     ${so_phan_tram}

Xoá sản phẩm vừa tìm
    wait until keyword succeeds      3x    2s    wait element and click      (${button_xoa_sp})
    wait until element is not visible      (${button_xoa_sp})

Chọn hàng hoá trên màn hình bán hàng
    [Documentation]     chọn ngẫu nhiên những sản phẩm đầu tiên tại góc bên phải của mà hình bán hàng
    [Arguments]     ${so_luong}
    ${so_luong}    evaluate     ${so_luong}+1
    @{list_sp}    create list
    @{list_gia_ban}     create list
    FOR    ${i}      IN RANGE    1    ${so_luong}
        ${ten_hh}    wait element and get text     (${ngcontent_ten_hh_mhbh})[${i}]
        ${gia_sp}    wait element and get text     (${ngcontent_ten_hh_mhbh}/following-sibling::h5)[${i}]
        append to list      ${list_sp}    ${ten_hh}
        append to list      ${list_gia_ban}     ${gia_sp}
        wait element and click      (${ngcontent_ten_hh_mhbh})[${i}]
    END
    set test variable     ${list_sp}    ${list_sp}
    set test variable      ${list_gia_ban}    ${list_gia_ban}
    [Return]     ${list_sp}    ${list_gia_ban}

Click tuỳ chỉnh hoá đơn
    wait element and click          ${font_bold_hoa_don}
    wait until element is visible      ${textbox_giam_gia_hd}

Click giảm giá hoá đơn
    Wait Element And Click      ${textbox_giam_gia_hd}

Click Thanh toán hoá đơn
    wait element and click      ${button_thanh_toan}
    run keyword and ignore error     wait until element is not visible    ${button_thanh_toan}      timeout=1.5s

Check nội dung mesage
    [Arguments]      ${message}
    wait until element is visible      (${label_message})[1]
    wait until keyword succeeds      3x    2s    element should contain     (${label_message})[1]    ${message}
    run keyword and ignore error     wait until element is not visible      (${label_message})[1]    timeout=10s

Nhập số lượng hàng hoá trên hoá đơn
    [Documentation]     ${vi_tri}    số thứ tự hh tính từ trên xuống bắt đầu từ 0,
    ...    ex: điền ${vi_tri}=0    NHẬP SỐ lượng cho hh đầu tiên trong danh sách hh trong hoá đơn, nhập ${vi_tri}=2 nhập số lượng cho hh thứ 3 trong danh sách hh trong hoá đơn
    [Arguments]      ${so_luong}     ${vi_tri}=0

    wait element and click     ${button_giam_sl_hh}
    wait element and input text         //input[@id="quantity-input${vi_tri}"]     ${so_luong}
    wait until keyword succeeds      3x    1s    element attribute value should be      //input[@id="quantity-input${vi_tri}"]    ng-reflect-model    ${so_luong}

Nhập ghi chú đơn hàng
    [Arguments]     ${ghi_chu}
    wait element and input text      ${textarea_note_hoa_don}     ${ghi_chu}

Chọn phương thức thanh toán
    [Documentation]      chọ phương thức thanh toán là Tiền mặt, Chuyển khoản hoặc thẻ
    [Arguments]     ${phuong_thuc_tt}
    ${label_phuong_thuc_tt_r}    replace string using regexp     ${label_phuong_thuc_tt}    {}    ${phuong_thuc_tt}
    Wait Element And Click     ${label_phuong_thuc_tt_r}

Nhập số tiền Khách thanh toán
    [Arguments]     ${so_tien}
    wait element and input text     ${textbox_tien_khach_tt}    ${so_tien}

*** Variables ***
${url_mh_ban_hang}                                  ${URL}/posonline/#/sale    #https://autofreeline02.kvpos.com:59921/sale/#/
${textbox_tim_mat_hang}                             //input[@placeholder='Tìm hàng hóa']
${button_close_facebook}                            //a[@role='button' and text()='Đóng']
${content_chua_xu_ly}                               //span[text()='Chưa xử lý']
${popup_not_found}                                  //div[@class='not-found ng-star-inserted']
${textbox_tim_kh}                                   //input[@placeholder='Tìm khách hàng']
${popup_goi_y_ten_hh}                               //div[@class='product-name']
${bottom_sua_gia_sp}                                //div[@class='d-flex align-items-center cart-item-change-price']//div[@placement="bottom"]
${button_select_VND}                                //a[@class='btn-toggle active ng-star-inserted' and contains(text(),'VND')]
${button_not_select_VND}                            //a[@class="btn-toggle ng-star-inserted" and contains(text(),'VND')]
${button_select_percent}                            //a[@class='btn-toggle active ng-star-inserted' and contains(text(),'%')]
${button_not_select_percent}                        //a[@class="btn-toggle ng-star-inserted" and contains(text(),'%')]
${textbox_giam_gia}                                 //*[@id="discount-input"] | //*[@id="cart-discount-input"]
${textbox_gia_ban_hh}                               //*[@id="adjusted-price-input"]
${textbox_don_gia_hh}                               //*[@id="new-price-input"]
${button_xoa_sp}                                    //div[@class="cart-item-delete"]/a
${ngcontent_ten_hh_mhbh}                            //h5[@class='product-name font-normal']
${font_bold_hoa_don}                                //span[@class="btn-icon btn-icon-sm btn-circle btn-icon-gray ms-24"]
${textbox_giam_gia_hd}                              //div[contains(text(),'Giảm giá ')]/following-sibling::div/div
${button_thanh_toan}                                //a[text()='Thanh Toán']
${label_message}                                    //div[@id="toast-container"]/div
${button_giam_sl_hh}                                //span/i[@class="fal fa-minus fs-icon-16"]
${textarea_note_hoa_don}                            //*[@id="invoice-note"]
${label_phuong_thuc_tt}                             //label/span[text()='{}']
${textbox_tien_khach_tt}                            //div[contains(text(),'Khách thanh toán')]/following-sibling::div/input
${label_tien_thua_tra_kh}                           //div[contains(text(),'Tiền thừa trả khách')]/following-sibling::div/div
${button_switch_page_right}                         //div[@class="product-page"]/following-sibling::div
