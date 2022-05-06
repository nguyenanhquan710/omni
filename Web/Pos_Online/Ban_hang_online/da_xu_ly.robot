*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        chua_xu_ly.robot

*** Keywords ***
Đi đến trang 'Đã xử lý' Pos Online
    go to    ${url_da_xu_ly}
    wait until page finish loading
    Đóng popup thông báo mở facebook fanpage

Lọc theo trạng thái giao hàng
    [Documentation]    trạng thái: Chưa sẵn sàng giao' và 'đã sẵn sàng giao'
    [Arguments]    ${trang_thai_giao}
    mouse over       ${button_loc_tt_giao}
    click element    ${button_loc_tt_giao}
    wait element and click    //li[text()='${trang_thai_giao}']

Lọc theo trạng thái in phiếu giao
    [Documentation]    trạng thái: Chưa in phiếu giao và Đã in phiếu giao
    [Arguments]    ${trang_thai_in}
    wait element and click     ${dropdown_loc_tt_in}
    wait element and click     //li[text()='${trang_thai_in}']
    wait until page finish loading

Chọn đơn hàng đầu tiên trong danh sách
    Wait Element And Click                      ${td_don_hang_dau_tien_not_click}
    ${ma_dh}    wait element and get text       ${label_ma_dh_dau_tien}
    wait until element is visible               ${td_don_hang_dau_tien_click}
    ${ten_ma_dh}    should match regexp         ${ma_dh}    KOL.*     #EX: ten_ma_dh = KOL1644458196601
    [Return]    ${ten_ma_dh}

Click 'Thao Tác'
    mouse over       ${button_thao_tac}
    click element    ${button_thao_tac}

Chọn chức năng trong 'Thao tác'
    [Arguments]    ${ten_thao_tac}      #EX: Thao tác: 'In phiếu giao' và 'Sẵn sàng giao'
    ${ten_thao_tac_n}     replace string using regexp         ${dropdown_thao_tac}    {}    ${ten_thao_tac}
    wait element and click                                    ${ten_thao_tac_n}
    Wait until page finish loading

Kiểm tra đơn hàng ở trong DS 'Đã xử lý'
    [Arguments]    ${order_sn}
    FOR    ${i}     IN RANGE    3
        Đi đến trang 'Đã xử lý' Pos Online
        ${check}    run keyword and return status    Tìm kiếm đơn hàng tab đã xử lý    ${order_sn}
        exit for loop if     ${check}
        run keyword if      '${i}'=='2'    fail      Đơn hàng '${order_sn}' không nằm trong DS 'đã xử lý'
        sleep      ${retry_interval}
    END
    page should contain element    //span[contains(text(),'${order_sn}')]

Kiểm tra đơn hàng không ở trong DS 'Đã xử lý'
    [Arguments]    ${order_sn}
    FOR    ${i}     IN RANGE    3
        Đi đến trang 'Đã xử lý' Pos Online
        Lọc trạng thái giao hàng trên tab đã xủ lý                              Tất cả
        ${check}    run keyword and return status    wait until page does not contain element    //span[contains(text(),'${order_sn}')]
        run keyword if    '${check}'=='True'    exit for loop
        sleep      ${retry_interval}
    END
    page should not contain element    //span[contains(text(),'${order_sn}')]

Veriry hiển thị đúng đơn vị vận chuyển và trackingNo
    [Arguments]    ${order_sn}
    FOR    ${i}     IN RANGE    3
        Đi đến trang 'Đã xử lý' Pos Online
        ${check}    run keyword and return status    page should contain element    //span[contains(text(),'${order_sn}')]
        run keyword if    '${check}'=='Fasle'     reload page
        exit for loop if    '${check}'=='True'
    END
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//div[contains(text(),'${get_shipping_carrier}')]
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//h5[contains(text(),'${get_tracking_no}')]

Lọc trạng thái giao hàng trên tab đã xủ lý
    [Arguments]    ${trang_thai_giao}    #Trạng thái giao
    run keywords      wait until element is visible      ${dropdown_tt_giao_hang}     AND    mouse over    ${dropdown_tt_giao_hang}
    ...      AND    click element     ${dropdown_tt_giao_hang}
    wait element and click      //li[text()='${trang_thai_giao}']
    wait until page finish loading

Kiểm tra danh sách đơn hàng ở trong tab đã xử lý
    [Arguments]    ${danh_sach_order_sn}
    ${leght}     get length      ${danh_sach_order_sn}
    FOR    ${i}    IN RANGE      ${leght}
         Đi đến trang 'Đã xử lý' Pos Online
         Wait Element And Input Text                   ${textbox_tim_kiem_dh}        ${danh_sach_order_sn}[${i}]
         ${check}    run keyword and return status      wait until element is visible    //span[text()='Mã đơn hàng ${danh_sach_order_sn}[${i}]']
         run keyword if    '${check}'=='False'          fail    Không tìm thấy mã đơn hàng '${danh_sach_order_sn}[${i}]'
    END

Tìm kiếm đơn hàng tab đã xử lý
    [Arguments]    ${order_sn}
    Wait Element And Input Text                   ${textbox_tim_kiem_dh}       ${order_sn}
    ${check}     run keyword and return status    wait until element is visible    //span[text()='Mã đơn hàng ${order_sn}']
    run keyword if    '${check}'=='False'         fail    Không tìm thấy mã đơn hàng '${order_sn}'

Kiểm tra trạng thái đơn là chưa sẵn sàng giao
    [Arguments]    ${order_sn}
    page should contain element    //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//a[contains(text(),'Sẵn sàng giao')]

Kiểm tra trạng thái đơn là đã sẵn sàng giao
    [Arguments]    ${order_sn}
    page should contain element    //span[contains(text(),'${order_sn}')]/..//span[contains(text(),' Sẵn sàng giao')]

Thao tác sẵn sàng giao
     [Arguments]    ${order_sn}
     Wait element and click       //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//a[contains(text(),'Sẵn sàng giao')]

Thao tác click in phiếu giao
     [Arguments]    ${order_sn}
     Wait element and click      //span[contains(text(),'${order_sn}')]/ancestor::tr/following-sibling::tr[1]//a[contains(text(),'In phiếu giao')]
     Wait until page finish loading

Check thao tác in phiếu danh sách sản phẩm và in nhãn vận chuyển
    Wait for text to appear on page      In phiếu giao hàng
    Wait Element And Click               ${button_xac_nhan_in}
    Wait until page finish loading

Check thao tác in phiếu danh sách sản phẩm
    Wait for text to appear on page        In phiếu giao hàng
    Wait Element And Click                 ${option_nhan_van_chuyen}
    Wait Element And Click                 ${button_xac_nhan_in}
    Wait until page finish loading

Check thao tác in nhãn vận chuyển
    Wait for text to appear on page      In phiếu giao hàng
    Wait Element And Click               ${option_phieu_danh_sach_san_pham}
    Wait Element And Click               ${button_xac_nhan_in}
    Wait until page finish loading

Kiểm tra kết quả in phiếu giao TIKI
     @{windows}       get window handles
     log     ${windows}
     ${numwindows}    get length     ${windows}
     should be true     ${numwindows} > 1
     FOR    ${i}     IN RANGE     1    ${numwindows}
         switch window       ${windows}[${i}]
         ${URL}     get location
         should be equal as strings    ${URL}   https://salt.tikicdn.com/ts/print/2d/b8/23/d6883947bcd1acb9ae5c78927ce373e3.pdf
#         Wait for location to apper on page     https://salt.tikicdn.com/ts/print/2d/b8/23/d6883947bcd1acb9ae5c78927ce373e3.pdf
     END

Kiểm tra trạng thái in là Đã in phiếu giao
    [Arguments]      ${trang_thai_in}     ${order_sn}
    @{windows}       get window handles
    switch window       ${windows}[0]
    Lọc theo trạng thái in phiếu giao      ${trang_thai_in}
    Tìm kiếm đơn hàng tab đã xử lý         ${order_sn}
    page should contain element            //span[contains(text(),'${order_sn}')]

*** Variables ***
${url_da_xu_ly}                         ${URL}/posonline/#/order/resolved
${button_close_facebook}                //a[@role='button' and text()='Đóng']
${content_chua_xu_ly}                   //span[text()='Chưa xử lý']
${textbox_tim_kiem_dh}                  //input[@placeholder='Tìm kiếm đơn hàng']
${button_loc_tt_giao}                   (//span[@class='k-icon k-i-arrow-s'])[2]
${td_don_hang_dau_tien_not_click}       (//td[@role='gridcell' and @aria-selected='false'])[1]
${td_don_hang_dau_tien_click}           (//td[@role='gridcell' and @aria-selected='true'])[1]
${button_thao_tac}                      //*[@id="button-animated"][.=' Thao tác ']
${dropdown_thao_tac}                    //li[.='{}']
${label_ma_dh_dau_tien}                 (//span[@class="order-header-title"])[1]
${dropdown_tt_giao_hang}                (//span[@class="k-input"])[3]
${option_nhan_van_chuyen}               //span[contains(text(),'Nhãn vận chuyển')]
${option_phieu_danh_sach_san_pham}      //span[contains(text(),'Phiếu danh sách sản phẩm')]
${button_xac_nhan_in}                   //button[contains(text(),'Xác nhận')]
${button_huy_bo_in}                     //button[contains(text(),'Huỷ bỏ')]
${dropdown_loc_tt_in}                   (//span[@class="k-input"])[2]
