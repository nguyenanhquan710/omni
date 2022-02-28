*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Library         ../../../Common/Lib/number.py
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

Đóng popup thông báo mở facebook fanpage
    ${check}    run keyword and ignore error    wait element and click      ${button_close_facebook}
    run keyword if    '${check}[0]'=='PASS'     wait until element is not visible    ${button_close_facebook}

Thông báo gợi ý tìm kiếm
    [Arguments]     ${message}
    wait until element is visible      ${popup_not_found}
    wait until keyword succeeds      2x    2s    element should contain    ${popup_not_found}    ${message}

Tìm Khách hàng
    [Arguments]    ${ten_kh_hang}    # hoặc mã KH, hoặc số điên thoại
    wait element and input text     ${textbox_tim_kh}     ${ten_kh_hang}
    wait until element is visible      //div[contains(text(),'${ten_kh_hang}')]
    press keys      ${textbox_tim_kh}    ENTER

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


*** Variables ***
${url_mh_ban_hang}                                  ${URL}/posonline/#/sale    #https://autofreeline02.kvpos.com:59921/sale/#/
${textbox_tim_mat_hang}                             //input[@placeholder='Tìm hàng hóa']
${button_close_facebook}                            //a[@role='button' and text()='Đóng']
${content_chua_xu_ly}                               //span[text()='Chưa xử lý']
${popup_not_found}                                  //div[@class='not-found']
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