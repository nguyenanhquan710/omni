*** Settings ***
Library            BrowserMobProxyLibrary
Library            JSONLibrary
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_keywords.robot
Resource        ../../../Web/KiotViet/dang_nhap.robot
Resource        ../../../Web/Pos_Online/Ban_hang_online/sale_online.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Đi đến 'Thiết lập cửa hàng'
    go to   ${url_thiet_lap_cua_hang}
    wait until page finish loading

Chọn Giao dịch
    wait element and click     ${label_giao_dich}

Chọn tích hợp kênh bán Shopee
    click element    ${label_kenh_shopee}

Chọn tích hợp kênh bán Lazada
    click element    ${label_kenh_lazada}

Chọn tích hợp kênh bán Sendo
    click element    ${label_kenh_sendo}

Chọn tích hợp kênh bán Tiki
    click element    ${label_kenh_tiki}

Chọn tích hợp kênh bán theo tên sàn TMDT
    [Arguments]      ${ten_san_tmdt}
    wait element and click    //span[text()='${ten_san_tmdt}']

Chọn danh sách hàng liên kết theo tên shop
    [Arguments]      ${ten_shop}
    FOR    ${i}    IN RANGE    3
        wait until element is visible       //div[@class='ng-binding'][contains(text(),'${ten_shop}')]/a
        click element using JS              //div[@class='ng-binding'][contains(text(),'${ten_shop}')]/a
        wait until page finish loading
        ${count}    get element count       ${label_danh_sach_hang_lien_ket}
        exit for loop if                    ${count}==1
    END

Chọn filter 'Đã liên kết'
    wait element and click    ${radio_da_lien_ket}

Chọn filter 'Chưa liên kết'
    wait element and click    ${radio_chua_lien_ket}

Chọn filter 'Tất cả'
    wait element and click    ${radio_tat_ca}

Đóng menu danh sách hàng liên kết
    wait element and click    ${button_close_danh_sach_hang_lk}
    wait until element is not visible      ${button_close_danh_sach_hang_lk}

Lấy danh sách hàng trên Sàn TMDT
    Wait until page finish loading
    ${danh_sach_hang}    get text    ${table_danh_sach_hang}
    log    ${danh_sach_hang}
    [Return]    ${danh_sach_hang}

Mở menu cập nhật kết nối sàn giao dịch
    [Arguments]    ${ten_shop}
    set test variable    ${changed}         0
    FOR    ${i}    IN RANGE    3
        wait until page finish loading
        run keyword and ignore error        click element      //div[contains(text(),'${ten_shop}') and @class='ng-binding']
        wait until page finish loading
        ${count}    run keyword and ignore error     wait until element is visible     ${title_menu_cnkn}
#        ${count}    get element count       ${title_menu_cnkn}
        exit for loop if                    '${count}[0]'=='PASS'
        reload page
    END

Bật thu khác khi bán hàng
    ${check}    run keyword and return status    wait until element is visible     ${button_ql_thu_khac_not_active}
    run keyword if    '${check}'=='True'    click element    ${button_ql_thu_khac_not_active}
    wait until page finish loading
    run keyword if    '${check}'=='True'    element should contain      ${toast_check_message}          Thiết lập đã được cập nhật thành công!

Tắt thu khác khi bán hàng
    ${check}    run keyword and return status    wait until element is visible     ${button_ql_thu_khac_active}
    run keyword if    '${check}'=='True'    click element    ${button_ql_thu_khac_active}
    wait until page finish loading
    run keyword if    '${check}'=='True'    element should contain      ${toast_check_message}          Thiết lập đã được cập nhật thành công!

Bật tính năng đồng bộ số lượng bán
    ${display}     run keyword and return status       wait until element is visible    ${toogle_dong_bo_so_luong_ban_active}
    run keyword if
    ...     '${display}'=='False'
    ...     run keywords    execute javascript click on element by xpath    ${toogle_dong_bo_so_luong_ban_not_active}
    ...     AND
    ...     set test variable    ${changed}     1

Tắt tính năng đồng bộ số lượng bán
    ${display}     run keyword and return status       wait until element is visible    ${toogle_dong_bo_so_luong_ban_active}
    run keyword if
    ...     '${display}'=='True'
    ...     run keywords    execute javascript click on element by xpath    ${toogle_dong_bo_so_luong_ban_active}
    ...     AND
    ...     set test variable    ${changed}     1

Click button đồng ý Tắt đồng bộ số lượng bán
    run keyword and warn on failure    should contains      ${popup_confirm_msg}     Nếu TẮT tính năng Đồng bộ số lượng bán, các hàng hóa đã đồng bộ lỗi này sẽ không còn trong danh sách được đồng bộ lại nữa.
    ...     Bạn có chắc chắn muốn TẮT tính năng đồng bộ số lượng bán hàng hóa?
    run keyword and ignore error      wait element and click    ${button_dong_y}
    wait until page finish loading

Bật tính năng đồng bộ đơn hàng
    ${display}     run keyword and return status       wait until element is visible    ${toogle_dong_bo_don_hang_active}
    run keyword if
    ...     '${display}'=='False'
    ...     run keywords    click element    ${toogle_dong_bo_don_hang_not_active}
    ...     AND
    ...     set test variable    ${changed}     1

Tắt tính năng đồng bộ đơn hàng
    ${display}     run keyword and return status       wait until element is visible    ${toogle_dong_bo_don_hang_active}
    run keyword if
    ...     '${display}'=='True'
    ...     run keywords    click element    ${toogle_dong_bo_don_hang_active}
    ...     AND
    ...     set test variable    ${changed}     1
    ${confirm}     run keyword and return status       wait until element is visible    ${button_tat_dong_bo_don_hang_confirm}
    run keyword if
    ...     '${confirm}'=='True'
    ...     click element    ${button_tat_dong_bo_don_hang_confirm}


Bật tính năng đồng bộ giá bán
    ${display}     run keyword and return status       wait until element is visible    ${toogle_dong_bo_gia_ban_active}
    run keyword if
    ...     '${display}'=='False'
    ...     run keywords    click element    ${toogle_dong_bo_gia_ban_not_active}
    ...     AND
    ...     set test variable    ${changed}     1

Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    ${GET_auto_link_if_same_sku_ON}    run keyword and return status    wait until element is visible    ${toggle_tu_dong_lien_ket_trung_ma_hang_not_active}
    run keyword if
    ...     '${GET_auto_link_if_same_sku_ON}'=='True'
    ...     run keywords    click element    ${toggle_tu_dong_lien_ket_trung_ma_hang_not_active}
    ...     AND
    ...     set test variable    ${changed}     1

Tắt tính năng tự động liên kết hàng trùng mã hàng - sku
    ${display}     run keyword and return status       wait until element is visible    ${toggle_tu_dong_lien_ket_trung_ma_hang_active}
    run keyword if
    ...     '${display}'=='True'
    ...     run keywords    click element    ${toggle_tu_dong_lien_ket_trung_ma_hang_active}
    ...     AND
    ...     set test variable    ${changed}     1

Tùy chỉnh cấu hình đồng bộ số lượng bán
    [Arguments]    ${tuy_chinh_so_luong_ban}
    ${option}      get text                         ${option_so_luong_ban}
    run keyword if
    ...     '${option}'!='${tuy_chinh_so_luong_ban}'
    ...     run keywords
    ...     execute javascript click on element by xpath    ${select_so_luong_ban}
    ...     AND
    ...     execute javascript click on element by xpath    //li[@role='option'][.='${tuy_chinh_so_luong_ban}']
    ...     AND
    ...     set test variable    ${changed}     1

Tùy chỉnh cấu hình đồng bộ giá bán
    [Arguments]    ${tuy_chinh_gia_ban}
    ${option}      get text                         ${option_bang_gia_ban}
    run keyword if
    ...     '${option}'!='${tuy_chinh_gia_ban}'
    ...     run keywords
    ...     Lựa chọn bảng giá bán   ${tuy_chinh_gia_ban}
    ...     AND
    ...     set test variable    ${changed}     1

Lựa chọn bảng giá bán
    [Arguments]    ${bang_gia_ban}
    FOR     ${i}    IN RANGE    ${retry}
        run keyword and ignore error    execute javascript click on element by xpath    ${select_bang_gia_ban}
        ${status}   ${return}   run keyword and ignore error    execute javascript click on element by xpath    //ul[@aria-hidden='false']/li[@role='option' and text()='${bang_gia_ban}']
        exit for loop if    '${status}'=='PASS'
    END

Tùy chỉnh cấu hình bảng giá khuyến mãi
    [Arguments]    ${tuy_chinh_gia_khuyen_mai}
    ${option}      get text                         ${option_bang_gia_khuyen_mai}
    run keyword if
    ...     '${option}'!='${tuy_chinh_gia_khuyen_mai}'
    ...     run keywords
    ...     execute javascript click on element by xpath    ${select_bang_gia_khuyen_mai}
    ...     AND
    ...     execute javascript click on element by xpath    //ul[@aria-hidden='false']/li[@role='option' and text()='${tuy_chinh_gia_khuyen_mai}']
    ...     AND
    ...     set test variable    ${changed}     1

Lưu cấu hình cập nhật kết nối sàn giao dịch
    run keyword if
    ...     '${changed}'=='1'
    ...     Lưu cấu hình cập nhật kết nối
    ...     ELSE
    ...     Đóng cửa sổ cập nhật kết nối sàn giao dịch

Lưu cấu hình cập nhật kết nối
    execute javascript click on element by xpath    ${button_luu_cau_hinh_ket_noi}
    wait until page finish loading
    ${check}    get element count     ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    click element    ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    wait until page finish loading
    wait until element is not visible    ${button_luu_cau_hinh_ket_noi}    timeout=30s

Lưu cấu hình đồng bộ đơn hàng tạo kể từ hôm nay
    execute javascript click on element by xpath    ${button_luu_cau_hinh_ket_noi}
    wait until page finish loading
    click element    ${select_dong_bo_don_hang_phuong_thuc}
    click element using js    ${option_dong_bo_don_hang_tao}
    click element    ${select_tuy_chinh_dong_bo_thoi_gian}
    click element using js    ${option_thoi_gian_dong_bo_hom_nay}
    ${check}    get element count     ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    click element    ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    wait until page finish loading
    wait until element is not visible    ${button_luu_cau_hinh_ket_noi}    timeout=30s

Lưu cấu hình đồng bộ đơn hàng tạo sau khi thiết lập
    execute javascript click on element by xpath    ${button_luu_cau_hinh_ket_noi}
    wait until page finish loading
    click element    ${select_dong_bo_don_hang_phuong_thuc}
    click element using js    ${option_dong_bo_don_hang_tao}
    click element    ${select_tuy_chinh_dong_bo_thoi_gian}
    click element using js    ${option_thoi_gian_dong_bo_sau_khi_thiet_lap}
    ${check}    get element count     ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    click element    ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    wait until page finish loading
    wait until element is not visible    ${button_luu_cau_hinh_ket_noi}    timeout=30s

Lưu cấu hình đồng bộ đơn hàng tạo hoặc cập nhật kể từ hôm nay
    execute javascript click on element by xpath    ${button_luu_cau_hinh_ket_noi}
    wait until page finish loading
    click element    ${select_dong_bo_don_hang_phuong_thuc}
    click element using js    ${option_dong_bo_don_hang_tao_hoac_cap_nhat}
    click element    ${select_tuy_chinh_dong_bo_thoi_gian}
    click element using js    ${option_thoi_gian_dong_bo_hom_nay}
    ${check}    get element count     ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    click element    ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    wait until page finish loading
    wait until element is not visible    ${button_luu_cau_hinh_ket_noi}    timeout=30s

Lưu cấu hình đồng bộ đơn hàng tạo hoặc cập nhật sau khi thiết lập
    execute javascript click on element by xpath    ${button_luu_cau_hinh_ket_noi}
    wait until page finish loading
    click element    ${select_dong_bo_don_hang_phuong_thuc}
    wait until page finish loading
    click element using js    ${option_dong_bo_don_hang_tao_hoac_cap_nhat}
    click element    ${select_tuy_chinh_dong_bo_thoi_gian}
    wait until page finish loading
    click element using js    ${option_thoi_gian_dong_bo_sau_khi_thiet_lap}
    ${check}    get element count     ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    click element    ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    wait until page finish loading
    wait until element is not visible    ${button_luu_cau_hinh_ket_noi}    timeout=30s

Xoá hàng hoá liên kết trên sàn và KV
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}    ${ten_san_pham_tren_san}
    Chọn tích hợp kênh bán theo tên sàn TMDT    ${ten_kenh_ban}
    wait until page finish loading
    Chọn danh sách hàng liên kết theo tên shop    ${ten_shop}
    run keywords    input text    ${textbox_tim_kiem_tren_san}     ${ten_san_pham_tren_san}    AND    Press Keys     ${textbox_tim_kiem_tren_san}    ENTER
    Wait until page finish loading
    ${results}    get text    ${table_danh_sach_hang}
    ${check}   run keyword and return status    should contains    ${results}     Chọn hàng liên kết
    run keyword if    '${check}'=='False'    click element    ${button_huy_lien_ket_tren_thiet_lap}
    wait until page finish loading
    Đóng menu danh sách hàng liên kết

Tắt tự động liên kết hàng hoá khi trùng SKU
    [Documentation]   sinhht
    ...    Note: cần đăng nhập và đi tới trang thiết lập cửa hàng, tên shop cần viết giống y hệt hiển thị trên giao diện
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}
    Chọn tích hợp kênh bán theo tên sàn TMDT    ${ten_kenh_ban}
    # click vào tên shop để hiện popup cập nhật kết nối sàn giao dịch
    wait element and click    (//div[text()='${ten_shop}' and not(contains(@class,'hide'))])[1]
    Wait until page finish loading
    ${ten_kenh_ban}    convert to title case    ${ten_kenh_ban}
    wait until element is visible    //a[@ng-click='vm.preSave${ten_kenh_ban}()']     timeout=10s
    # kiểm tra đã  tự động liên kết ở trạng thái tắt hay chưa, nếu chưa thì click => bật
    ${GET_auto_link_if_same_sku_ON}    get element count    ${toggle_tu_dong_lien_ket_trung_ma_hang_active}
    run keyword if    '${GET_auto_link_if_same_sku_ON}'=='1'    click element    ${toggle_tu_dong_lien_ket_trung_ma_hang_active}
    # lưu lại liên kết
    click element   //a[@ng-click='vm.preSave${ten_kenh_ban}()']
    wait until element is not visible     //a[@ng-click='vm.preSave${ten_kenh_ban}()']    timeout=1m

Tìm kiếm hàng hoá trên sàn TMDT
    [Documentation]    sinhht
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}   ${ten_san_pham_tren_san}
    Chọn tích hợp kênh bán theo tên sàn TMDT    ${ten_kenh_ban}
    Chọn danh sách hàng liên kết theo tên shop    ${ten_shop}
    run keywords    wait element and input text      ${textbox_tim_kiem_tren_san}     ${ten_san_pham_tren_san}    AND    Press Keys     ${textbox_tim_kiem_tren_san}    ENTER
    ${ket_qua}    Lấy danh sách hàng trên Sàn TMDT
    [Return]    ${ket_qua}

Tìm kiếm hàng hóa trên sàn
    [Arguments]    ${ten_hang_hoa}
    wait element and input text    ${textbox_tim_kiem_tren_san}     ${ten_hang_hoa}
    press keys    ${textbox_tim_kiem_tren_san}     ENTER
#    wait until page contains element    //tr[1]/td[@class='tdProduct']//span[text()='${ten_hang_hoa}']
    wait until page finish loading

Tìm kiếm hàng hóa trên kiotviet
    [Arguments]    ${ten_hang_hoa}
    wait element and input text    ${textbox_tim_kiem_kiotviet}     ${ten_hang_hoa}
    press keys    ${textbox_tim_kiem_tren_san}     ENTER
    wait until page finish loading

Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    FOR    ${i}    IN RANGE    10
        ${display}     run keyword and return status       wait until element is visible    (${button_huy_lien_ket_tren_thiet_lap})[1]
        exit for loop if    '${display}'!='True'
        run keyword if
        ...     '${display}'=='True'
        ...     run keywords
        ...     click element    (${button_huy_lien_ket_tren_thiet_lap})[1]
        ...     AND
        ...     wait until page finish loading
    END

Kiểm tra hàng hóa đã mapping
    [Arguments]    ${ten_hang_hoa_tmdt}    ${ten_hang_hoa_kv}
    ${is_mapped}    set variable     ${false}
    ${count}    get element count    //td[preceding-sibling::td//span[text()='${ten_hang_hoa_tmdt}']]/div//span[contains(text(),'${ten_hang_hoa_kv}')]
    Run Keyword If    ${count}!=0    return from keyword   ${true}
    [Return]    ${is_mapped}

Liên kết hàng hóa với sản phẩm trên kiotviet
    [Arguments]    ${ten_hang_hoa_tmdt}    ${ten_hang_hoa_kv}
    ${display}     run keyword and return status       wait until element is visible    //td[preceding-sibling::td//span[text()='${ten_hang_hoa_tmdt}']]/div[not(@class='ng-hide')]//a[@title='Hủy liên kết']
    run keyword if
    ...     '${display}'=='True'
    ...     run keywords
    ...     Click element till it disappear    //td[preceding-sibling::td//span[text()='${ten_hang_hoa_tmdt}']]/div[not(@class='ng-hide')]//a[@title='Hủy liên kết']
    ...     AND
    ...     wait until page finish loading
    click element    ${textbox_chon_hang_lien_ket}
    input text    ${input_chon_hang_lien_ket}    ${ten_hang_hoa_kv}
    press keys    ${input_chon_hang_lien_ket}    ENTER
    run keyword and ignore error    wait until page contains element     ${button_huy_lien_ket_tren_thiet_lap}      10s
    wait until page finish loading

Xóa liên kết hàng hóa với sản phẩm trên kiotviet
    [Arguments]    ${ten_hang_hoa_tmdt}
    Tìm kiếm hàng hóa trên sàn    ${ten_hang_hoa_tmdt}
    ${display}     run keyword and return status       wait until element is visible    //td[preceding-sibling::td//span[text()='${ten_hang_hoa_tmdt}']]//a[@title='Hủy liên kết']
    run keyword if
    ...     '${display}'=='True'
    ...     run keywords
    ...     click element    //td[preceding-sibling::td//span[text()='${ten_hang_hoa_tmdt}']]//a[@title='Hủy liên kết']
    ...     AND
    ...     wait until page finish loading

Lấy tên hàng hóa đầu tiên
    ${text}=    wait element and get text    ${label_ten_hang_hoa_dau_tien}
    [Return]    ${text}

Lấy id hàng hóa đầu tiên
    ${link}=    get element attribute        ${label_id_hang_hoa_dau_tien}      ng-href
    ${text}     get regexp matches           ${link}       ([^\/]+$)
    [Return]    ${text}[0]

Lấy seller SKU hàng hóa đầu tiên
    ${text}=    wait element and get text    ${label_id_hang_hoa_dau_tien}
    [Return]    ${text}

Lấy tên hàng hóa thứ hai
    ${text}=    wait element and get text    ${label_ten_hang_hoa_thu_hai}
    [Return]    ${text}

Lấy id hàng hóa thứ hai
    ${link}=    get element attribute        ${label_id_hang_hoa_thu_hai}      ng-href
    ${text}     get regexp matches           ${link}       ([^\/]+$)
    [Return]    ${text}[0]

Lấy seller SKU hàng hóa thứ hai
    ${text}=    wait element and get text    ${label_id_hang_hoa_thu_hai}
    [Return]    ${text}

Click bật chức năng tự động chọn hàng lô date khi tạo hoá đơn
    ${check}    run keyword and return status    page should contain element    ${checkbox_auto_select_lodate_not_active}
    run keyword if
    ...     '${check}'=='True'
    ...     run keywords    Click element using JS   ${checkbox_auto_select_lodate_not_active}
    ...     AND
    ...     set test variable    ${changed}     1

Click tắt chức năng tự động chọn hàng lô date khi tạo hoá đơn
    ${check}    run keyword and return status    page should contain element    ${checkbox_auto_select_lodate_active}
    run keyword if
    ...     '${check}'=='True'
    ...     run keywords    Click element using JS   ${checkbox_auto_select_lodate_active}
    ...     AND
    ...     set test variable    ${changed}     1

Click bật chức năng 'Xác nhận vận đơn chuyển hoàn'
    ${check}    run keyword and return status    element should be enabled    ${checkbox_auto_xn_van_don_chuyen_hoan_not_click}
    run keyword if
    ...     '${check}'=='True'
    ...     run keywords    Click element using JS   ${checkbox_auto_xn_van_don_chuyen_hoan_not_click}
    ...     AND
    ...     set test variable    ${changed}     1

Click tắt chức năng 'Xác nhận vận đơn chuyển hoàn'
    ${check}    run keyword and return status    element should be enabled   ${checkbox_auto_xn_van_don_chuyen_hoan_click}
    run keyword if    '${check}'=='True'
    ...     run keywords    Click element using JS  ${checkbox_auto_xn_van_don_chuyen_hoan_click}
    ...     AND
    ...     set test variable    ${changed}     1

Click button thêm hàng KV tại danh sách liên kết
    wait element and click     ${button_them_hh_KV}
    wait until page finish loading

Thêm hàng hoá KV mới tại danh sách liên kết
    [Arguments]     ${ma_hh_kv}=none    ${ten_hh_KV}=none    ${ten_nhom_hang}=auto_test
    Wait Element And Click           ${dropdown_nhom_hang}
    ${dropdown_chon_nhom_hang_r}     replace string using regexp                                    ${dropdown_chon_nhom_hang}    {}     ${ten_nhom_hang}
    wait element and click           ${dropdown_chon_nhom_hang_r}
    run keyword if                  '${ma_hh_kv}'!='none'    wait element and input text            ${textbox_mh_kv}        ${ma_hh_kv}
    run keyword if                  '${ten_hh_KV}'!='none'   wait element and input text            ${textbox_ten_kv}        ${ten_hh_KV}
    wait element and click           ${button_save_hh_kv}
    wait until element is not visible       ${button_save_hh_kv}        15s

Đóng cửa sổ cập nhật kết nối sàn giao dịch
   FOR    ${i}    IN RANGE    4
        run keyword and ignore error     click element using js           ${button_dong_cua_so_cau_hinh_ket_noi_san}
        wait until page finish loading
        ${count}    get element count    ${button_dong_cua_so_cau_hinh_ket_noi_san}
        exit for loop if                 '${count}'=='0'
   END

Xóa liên kết gian hàng tmdt
    [Arguments]    ${ten_shop}
    click element    //td[following-sibling::td[@class='tdShopName']/div[contains(text(),'${ten_shop}')]]//a[@class='icon del dele']
    click element    ${button_dong_y_xoa_lien_ket_shop}
    wait until page finish loading

Thêm kết nối gian hàng tmdt
    [Arguments]    ${user}=SANDBOX.156a2bd931afe97f20ba      ${password}=67bfbb831ce58bc3       ${chi_nhanh}=autotmdt01
    click element                           ${button_them_ket_noi}
    wait element and click                  ${button_chon_tai_khoan_ket_noi}
    sleep   5s
    @{windows}                              get window handles
    switch window                           ${windows}[1]
    click element                           ${button_chon_dang_nhap_tk_shopee}
    wait element and click                  ${option_chon_viet_nam}
    input text                              ${input_tai_khoan_shopee}       SANDBOX.156a2bd931afe97f20ba
    input text                              ${input_mat_khau_shopee}        67bfbb831ce58bc3
    click element using js                  ${button_login_shopee}
    wait element and click                  ${button_confirm_login_shopee}
    switch window                           ${windows}[0]
    wait until element is not visible       ${button_chon_tai_khoan_ket_noi}     20s
    click element                           ${button_chon_chi_nhanh}
    click element                           //ul[@aria-hidden='false']/li[text()='${chi_nhanh}']
    Lưu cấu hình đồng bộ đơn hàng tạo kể từ hôm nay

Liên kết tài khoản shopee
    go to    ${web_url}/posonline/#/setting/connection/list
    run keyword and ignore error    wait element and click    ${button_dong_qc}
    ${count}        get element count      //td[preceding-sibling::td/div[text()='${shopee_shop}']]//div/span[@title='Xóa liên kết']
    run keyword if    ${count}>0    run keywords
    ...     click element    //td[preceding-sibling::td/div[text()='${shopee_shop}']]//div/span[@title='Xóa liên kết']
    ...     AND
    ...     wait element and click    ${button_xac_nhan}
    wait element and click    ${button_thêm_gian_hang}
    wait element and click    ${button_dang_nhap}
    Đăng nhập tài khoản trên shopee
    wait until element is visible    ${popup_them_moi_ket_noi_thanh_cong}      20s
    go to    ${web_url}/posonline/#/setting/connection/list
    wait element and click    //td[preceding-sibling::td/div[text()='${shopee_shop}']]//span[@title='Thiết lập tính năng']
    wait element and click    ${option_dong_bo_don_hang}
    wait element and click    ${button_luu_cau_hinh_thiet_lap}
    wait until element is visible    ${popup_luu_thiet_lap_thanh_cong}    20s
    run keyword and ignore error    wait until element is not visible    ${popup_luu_thiet_lap_thanh_cong}    20s

Đăng nhập tài khoản trên shopee
    [Arguments]    ${user}=0374656378      ${password}=KiotViet@2021
    sleep   10s
    @{windows}                              get window handles
    switch window                           ${windows}[1]
    wait element and click                  ${button_chon_dang_nhap_tk_shopee}
    wait element and click                  ${option_chon_viet_nam}
    input text                              ${input_tai_khoan_shopee}       ${user}
    input text                              ${input_mat_khau_shopee}        ${password}
    click element using js                  ${button_login_shopee}
    wait element and click                  ${button_confirm_login_shopee}
    switch window                           ${windows}[0]

Lấy token của fb
    [Arguments]    ${fb_user}       ${fb_pass}
    Start Local Server                      ${CURDIR}/../../../Common/Lib/Browsermob_Proxy/bin/browsermob-proxy.bat   options={'port': 8090}
    ${p}                                    Create dictionary    port=8100
    ${BrowserMob_Proxy}=                    Create proxy    ${p}
    New Har                                 HAR
    ${chrome_options}=                      Evaluate    selenium.webdriver.ChromeOptions()
    Call Method                             ${chrome_options}    add_argument    --proxy-server\=localhost:8100
    Call Method                             ${chrome_options}    add_argument    --ignore-certificate-errors
    Call Method                             ${chrome_options}    add_argument    --start-maximized
    Create WebDriver                        Chrome    chrome_options=${chrome_options}  executable_path=${CURDIR}/../../../Common/Lib/Drivers/Windows/chromedriver.exe
    Go to                                   ${web_url}/man/
    Đăng nhập vào quản lý                   ${account}    ${password}
    Go to                                   ${web_url}/man/#/PosParameter#tab-fanpagesetting
    sleep                                   5s
    wait until element is visible           ${button_them_ket_noi}      20s
    sleep                                   3s
    click element using js                  ${button_them_ket_noi}
    Đăng nhập facebook                      ${fb_user}     ${fb_pass}
    wait until element is visible           ${button_them_ket_noi}
    sleep                                   3s
    click element using js                  ${button_them_ket_noi}
    sleep                                   5s
    ${har}=                                 Get har as json
    Create file                             ${CURDIR}/../../../log.har     ${har}
    ${json_file}                            Load JSON From File    ${CURDIR}/../../../log.har
    ${access_token}                         Get value from json    ${json_file}    $..queryString[?(@.name=='access_token')].value
    Set suite variable                      ${fb_access_token}     ${access_token}[0]
    close browser

*** Variables ***
${button_dong_y}                                        //button[@class="btn-confirm btn btn-success" and text()='Đồng ý']
${popup_confirm_msg}                                    //p[@class="confirm-message"]
${title_menu_cnkn}                                      (//span[contains(text(),'Cập nhật kết nối sàn giao dịch')]|//span[contains(text(),'Cập nhật kết nối')])[1]
${toast_check_message}                                  //div[@class="toast-message"]
${button_ql_thu_khac_active}                            //h3[text()='Thu khác khi bán hàng']/parent::div/following-sibling::div/span[@class='toogle active']
${button_ql_thu_khac_not_active}                        //h3[text()='Thu khác khi bán hàng']/parent::div/following-sibling::div/span[@class='toogle']
${button_dong_cua_so_cau_hinh_ket_noi_san}              (//div[preceding-sibling::span[contains(text(),'Cập nhật kết nối sàn giao dịch')]]/a/span[@role='presentation']| //div[preceding-sibling::span[contains(text(),'Cập nhật kết nối ')]]/a/span[@role='presentation'])[1]
${label_giao_dich}                                      //span[@class='k-span ng-binding' and text() = 'Giao dịch']
${button_save_hh_kv}                                    //a[@ng-enter="SaveProduct()"]
${textbox_ten_kv}                                       //input[@kv-valid-special-chars="Tên hàng"]
${textbox_mh_kv}                                        //input[@placeholder="Mã hàng tự động"]
${dropdown_chon_nhom_hang}                              (//div[@class="k-list-scroller"]//li[.='{}'])[last()]
${dropdown_nhom_hang}                                   (//span[@class='k-input ng-scope' and text()=' ---Lựa chọn---'])[last()]
${button_them_hh_KV}                                    //a[@ng-click="vm.QuickAddProduct(dataItem)" and @ title="Thêm hàng hóa mới"]
${checkbox_auto_xn_van_don_chuyen_hoan_not_click}       //input[following-sibling::span/a[contains(@data-original-title,'vận đơn chuyển hoàn')] and contains(@class,'ng-empty')]
${checkbox_auto_xn_van_don_chuyen_hoan_click}           //input[following-sibling::span/a[contains(@data-original-title,'vận đơn chuyển hoàn')] and contains(@class,'ng-not-empty')]
${checkbox_auto_select_lodate_active}                   //span[text()='Tự động chọn hàng lô date khi tạo hóa đơn ']/preceding-sibling::input[contains(@class,'ng-not-empty')]
${checkbox_auto_select_lodate_not_active}               //span[text()='Tự động chọn hàng lô date khi tạo hóa đơn ']/preceding-sibling::input[contains(@class,'ng-empty')]
${button_confirm_da_hieu}                               //a[@ng-disabled="vm.locked"][.="Đã hiểu"]
${toogle_dong_bo_don_hang_active}                       //span[@class='toogle active' and @ng-click="vm.onToggleChange('syncOrder')"]
${toogle_dong_bo_don_hang_not_active}                   //span[@class="toogle"and @ng-click="vm.onToggleChange('syncOrder')"]
${label_kenh_shopee}                                    //span[text()='Shopee']
${label_kenh_lazada}                                    //span[text()='Lazada']
${label_kenh_sendo}                                     //span[text()='Sendo']
${label_kenh_tiki}                                      //span[text()='Tiki']
${label_danh_sach_hang_lien_ket}                        //span[text()='Danh sách hàng liên kết']
${radio_da_lien_ket}                                    //span[@class='ng-binding'][.='Đã liên kết']
${radio_chua_lien_ket}                                  //span[@class='ng-binding'][.='Chưa liên kết']
${radio_tat_ca}                                         //span[@class='ng-binding'][.='Tất cả']
${button_close_danh_sach_hang_lk}                       //div[@kendo-window='myKendoWindow']/preceding-sibling::div//a[@role='button']
${table_danh_sach_hang}                                 //*[@id='grdChannelProduct']/div[2]/table
${toogle_dong_bo_so_luong_ban_not_active}               //div[preceding-sibling::label[normalize-space(text())='Đồng bộ số lượng bán']]/span[@class='toogle']
${toogle_dong_bo_so_luong_ban_active}                   //div[preceding-sibling::label[normalize-space(text())='Đồng bộ số lượng bán']]/span[@class='toogle active']
${toogle_dong_bo_gia_ban_not_active}                    //div[preceding-sibling::label[normalize-space(text())='Đồng bộ giá bán']]/span[@class='toogle']
${toogle_dong_bo_gia_ban_active}                        //div[preceding-sibling::label[normalize-space(text())='Đồng bộ giá bán']]/span[@class='toogle active']
${toggle_tu_dong_lien_ket_trung_ma_hang_not_active}     //span[@class='toogle' and contains(@ng-click,'autoMappingSKU')]    #xpath hiển thị tự động mapping đang đc bật
${toggle_tu_dong_lien_ket_trung_ma_hang_active}         //span[@class='toogle active' and contains(@ng-click,'autoMappingSKU')]    #xpath hiển thị tự động mapping đang đc tắt
${option_so_luong_ban}                                  //div[@ng-show='vm.IsSyncOnHand']//span[@class='k-input ng-scope']
${select_so_luong_ban}                                  //div[@ng-show='vm.IsSyncOnHand']//span[@class='k-select']
${option_bang_gia_ban}                                  //div[preceding-sibling::label[text()='Bảng giá bán']]//span[@class='k-input ng-scope']
${select_bang_gia_ban}                                  //div[preceding-sibling::label[text()='Bảng giá bán']]//span[@class='k-select']
${option_bang_gia_khuyen_mai}                           //div[preceding-sibling::label[text()='Bảng giá khuyến mại']]//span[@class='k-input ng-scope']
${select_bang_gia_khuyen_mai}                           //div[preceding-sibling::label[text()='Bảng giá khuyến mại']]//span[@class='k-select']
${button_luu_cau_hinh_ket_noi}                          //div[@kendo-window='myKendoWindow']//a[text()='Lưu']
${textbox_tim_kiem_tren_san}                            //input[@placeholder='Tìm kiếm theo item ID, mã SKU, tên hàng' or @placeholder='Tìm kiếm theo item ID, mã hàng, tên hàng']
${textbox_tim_kiem_kiotviet}                            //input[@placeholder='Tìm kiếm theo mã, tên hàng']
${button_huy_lien_ket_tren_thiet_lap}                   //td/div[not(@class='ng-hide')]//a[@title='Hủy liên kết']
${textbox_chon_hang_lien_ket}                           //span[@class='txtGray cursor ng-binding'][text()='Chọn hàng liên kết']
${input_chon_hang_lien_ket}                             //input[@type='text' and @placeholder='Tìm hàng hóa theo mã, tên hàng']
${label_ten_hang_hoa_dau_tien}                          //tr[1]/td[@class='tdProduct']//span[contains(@ng-show,'ItemName')]
${label_id_hang_hoa_dau_tien}                           //tr[1]/td[@class='tdProduct']//span[@class='txtEditChannel']//a
${label_ten_hang_hoa_thu_hai}                           //tr[2]/td[@class='tdProduct']//span[contains(@ng-show,'ItemName')]
${label_id_hang_hoa_thu_hai}                            //tr[2]/td[@class='tdProduct']//span[@class='txtEditChannel']//a
${select_dong_bo_don_hang_phuong_thuc}                  //span[@aria-owns='dropdown-sync-order_listbox']
${option_dong_bo_don_hang_tao}                          //ul[@id='dropdown-sync-order_listbox' and @aria-hidden='false']/li[text()='Tạo']
${option_dong_bo_don_hang_tao_hoac_cap_nhat}            //ul[@id='dropdown-sync-order_listbox' and @aria-hidden='false']/li[text()='Tạo hoặc cập nhật']
${select_tuy_chinh_dong_bo_thoi_gian}                   //span[preceding-sibling::span[text()='kể từ']]
${option_thoi_gian_dong_bo_hom_nay}                     //ul[@data-role='staticlist' and @aria-hidden='false']/li[text()='Hôm nay']
${option_thoi_gian_dong_bo_sau_khi_thiet_lap}           //ul[@data-role='staticlist' and @aria-hidden='false']/li[text()='Sau khi thiết lập']
${button_tat_dong_bo_don_hang_confirm}                  (//button[@ng-enter='onConfirm()'])[last()]
${button_dong_y_xoa_lien_ket_shop}                      //div[@style='']//button[text()='Đồng ý']
${button_them_ket_noi}                                  //div[contains(@style,'display')]//button[contains(text(),'Thêm kết nối')]
${button_chon_tai_khoan_ket_noi}                        //a[contains(text(),' Chọn tài khoản Shopee kết nối')]
${button_chon_dang_nhap_tk_shopee}                      //div[@class='shopee-input__suffix']
${option_chon_viet_nam}                                 //ul/li/div[text()='Vietnam']
${input_tai_khoan_shopee}                               //input[@placeholder='Email / Phone / Username']
${input_mat_khau_shopee}                                //input[@placeholder='Password']
${button_login_shopee}                                  //button[span[text()='Log In']]
${button_confirm_login_shopee}                          //button[span/span[text()='Confirm Authorization']]
${button_chon_chi_nhanh}                                //span[contains(text(),'Chọn chi nhánh')]
${url_thiet_lap_cua_hang}                               ${web_url}PosParameter#tab-product
${button_dong_qc}                                       //a[normalize-space()='Đóng']
${button_xac_nhan}                                      //button[normalize-space()='Xác nhận']
${button_thêm_gian_hang}                                //kv-ol-shopee-list//button[normalize-space()='Thêm gian hàng']
${button_dang_nhap}                                     //button[text()='Đăng nhập']
${popup_them_moi_ket_noi_thanh_cong}                    //div[text()=' Thêm mới kết nối thành công ']
${option_dong_bo_don_hang}                              //span[preceding-sibling::div/h3[text()='Đồng bộ đơn hàng']]
${button_luu_cau_hinh_thiet_lap}                        //a[normalize-space()='Lưu']
${popup_luu_thiet_lap_thanh_cong}                       //div[@aria-label='Thông tin kết nối được cập nhật thành công']