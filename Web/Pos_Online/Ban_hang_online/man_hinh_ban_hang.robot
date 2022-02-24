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
    [Arguments]    ${ten_kh_hang}
    wait element and input text     ${textbox_tim_kh}     ${ten_kh_hang}

Nhập giảm giá sản phẩm VND
    [Arguments]      ${so_tien_giam}
    wait element and click     ${bottom_sua_gia_sp}
    ${chec_vnd}    run keyword and return status      wait until element is visible    ${button_select_VND}
    run keyword if    '${chec_vnd}'=='False'    click element      ${button_not_select_VND}
    wait element and input text      ${textbox_giam_gia}     ${so_tien_giam}

*** Variables ***
${url_mh_ban_hang}                                  ${URL}/posonline/#/sale    #https://autofreeline02.kvpos.com:59921/sale/#/
${textbox_tim_mat_hang}                             //input[@placeholder='Tìm hàng hóa']
${button_close_facebook}                            //a[@role='button' and text()='Đóng']
${content_chua_xu_ly}                               //span[text()='Chưa xử lý']
${popup_not_found}                                  //div[@class='not-found']
${textbox_tim_kh}                                   //input[@placeholder='Tìm khách hàng']
${popup_goi_y_ten_hh}                               //div[@class='product-name']
${bottom_sua_gia_sp}                                //div[@class='d-flex align-items-center cart-item-change-price']//div[@placement="bottom"]
${button_select_VND}                                //a[@class='btn-toggle active' and contains(text(),'VND')]
${button_not_select_VND}                            //a[@class='btn-toggle' and contains(text(),'VND')]
${button_select_percent}                            //a[@class='btn-toggle active' and contains(text(),'%')]
${button_not_select_percent}                        //a[@class='btn-toggle' and contains(text(),'%')]
${textbox_giam_gia}                                 //*[@id="discount-input"]
${textbox_gia_ban}                                  //*[@id="adjusted-price-input"]
