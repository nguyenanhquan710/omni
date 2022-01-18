*** Settings ***
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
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
    wait until element is visible    //div[@class='ng-binding'][text()='${ten_shop}']/a
    click element using JS    //div[@class='ng-binding'][text()='${ten_shop}']/a
    wait until page finish loading

Chọn filter 'Đã liên kết'
    wait element and click    ${radio_da_lien_ket}

Chọn filter 'Chưa liên kết'
    wait element and click    ${radio_chua_lien_ket}

Chọn filter 'Tất cả'
    wait element and click    ${radio_tat_ca}

Đóng menu danh sách hàng liên kết
    wait element and click    ${button_close_danh_sach_hang_lk}

Lấy danh sách hàng trên Sàn TMDT
    Wait until page finish loading
    ${danh_sach_hang}    get text    ${table_danh_sach_hang}
    log    ${danh_sach_hang}
    [Return]    ${danh_sach_hang}

Mở menu cập nhật kết nối sàn giao dịch
    [Arguments]    ${ten_shop}
    wait element and click    //div[text()='${ten_shop}' and @class='ng-binding']
    wait until page finish loading

Bật thu khác khi bán hàng
    ${check}    run keyword and return status    wait until element is visible     ${button_ql_thu_khac_not_active}
    run keyword if    '${check}'=='True'    click element    ${button_ql_thu_khac_not_active}
    run keyword if    '${check}'=='True'    element should contain      ${toast_check_message}          Thiết lập đã được cập nhật thành công!

Tắt thu khác khi bán hàng
    ${check}    run keyword and return status    wait until element is visible     ${button_ql_thu_khac_active}
    run keyword if    '${check}'=='True'    click element    ${button_ql_thu_khac_active}
    run keyword if    '${check}'=='True'    element should contain      ${toast_check_message}          Thiết lập đã được cập nhật thành công!

Bật tính năng đồng bộ số lượng bán
    ${display}     run keyword and return status       wait until element is visible    ${toogle_dong_bo_so_luong_ban_active}
    run keyword if
    ...     '${display}'=='False'
    ...     click element    ${toogle_dong_bo_so_luong_ban_not_active}

Bật tính năng đồng bộ đơn hàng
    ${display}     run keyword and return status       wait until element is visible    ${toogle_dong_bo_don_hang_active}
    run keyword if
    ...     '${display}'=='False'
    ...     click element    ${toogle_dong_bo_don_hang_not_active}

Tắt tính năng đồng bộ đơn hàng
    ${display}     run keyword and return status       wait until element is visible    ${toogle_dong_bo_don_hang_active}
    run keyword if
    ...     '${display}'=='True'
    ...     click element    ${toogle_dong_bo_don_hang_active}
    ${confirm}     run keyword and return status       wait until element is visible    ${button_tat_dong_bo_don_hang_confirm}
    run keyword if
    ...     '${confirm}'=='True'
    ...     click element    ${button_tat_dong_bo_don_hang_confirm}

Bật tính năng đồng bộ giá bán
    ${display}     run keyword and return status       wait until element is visible    ${toogle_dong_bo_gia_ban_active}
    run keyword if
    ...     '${display}'=='False'
    ...     click element    ${toogle_dong_bo_gia_ban_not_active}

Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    ${GET_auto_link_if_same_sku_ON}    run keyword and return status    wait until element is visible    ${toggle_tu_dong_lien_ket_trung_ma_hang_not_active}
    run keyword if    '${GET_auto_link_if_same_sku_ON}'=='True'    click element    ${toggle_tu_dong_lien_ket_trung_ma_hang_not_active}

Tắt tính năng tự động liên kết hàng trùng mã hàng - sku
    ${display}     run keyword and return status       wait until element is visible    ${toggle_tu_dong_lien_ket_trung_ma_hang_active}
    run keyword if
    ...     '${display}'=='True'
    ...     click element    ${toggle_tu_dong_lien_ket_trung_ma_hang_active}

Tùy chỉnh cấu hình đồng bộ số lượng bán
    [Arguments]    ${tuy_chinh_so_luong_ban}
    execute javascript click on element by xpath    ${select_so_luong_ban}
    execute javascript click on element by xpath    //li[@role='option'][.='${tuy_chinh_so_luong_ban}']

Tùy chỉnh cấu hình đồng bộ giá bán
    [Arguments]    ${tuy_chinh_gia_ban}
    execute javascript click on element by xpath    ${select_bang_gia_ban}
    execute javascript click on element by xpath    //ul[@aria-hidden='false']/li[@role='option' and text()='${tuy_chinh_gia_ban}']

Tùy chỉnh cấu hình bảng giá khuyến mãi
    [Arguments]    ${tuy_chinh_gia_khuyen_mai}
    execute javascript click on element by xpath    ${select_bang_gia_khuyen_mai}
    execute javascript click on element by xpath    //ul[@aria-hidden='false']/li[@role='option' and text()='${tuy_chinh_gia_khuyen_mai}']

Lưu cấu hình cập nhật kết nối sàn giao dịch
    execute javascript click on element by xpath    ${button_luu_cau_hinh_ket_noi}
    wait until page finish loading
    ${check}    get element count     ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    click element    ${button_confirm_da_hieu}
    run keyword if    '${check}'!='0'    wait until page finish loading
    wait until element is not visible    ${button_luu_cau_hinh_ket_noi}    timeout=10s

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
    wait until element is not visible    ${button_luu_cau_hinh_ket_noi}    timeout=10s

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
    wait until element is not visible    ${button_luu_cau_hinh_ket_noi}    timeout=10s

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
    wait until element is not visible    ${button_luu_cau_hinh_ket_noi}    timeout=10s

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
    wait until element is not visible    ${button_luu_cau_hinh_ket_noi}    timeout=10s

Lấy Danh sách tên và Sku hàng hoá đã liên kết với hàng KV trên sàn TMDT
    [Documentation]    sinht
    ...    Điều kiện: Đã liên kết hoặc chưa liên kết. mặc định: tất cả
    ...    Note: đăng nhập và đi đến thiết lập cửa hàng, chỉ lấy ra list sản phẩm trong trang đầu tiên của kết uqra tìm kiếm
    ...     keyword trả về kết quả là tên sản phẩm, và mã sku
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}
    wait until page finish loading
    Chọn tích hợp kênh bán theo tên sàn TMDT    ${ten_kenh_ban}
    ${ten_kenh_ban}    convert to lower case    ${ten_kenh_ban}
    wait element and click    //*[@id='${ten_kenh_ban}s']//div[text()='${ten_shop}' and not(contains(@class,'hide'))]/a
    Wait until page finish loading
    click element    ${radio_da_lien_ket}
    Wait until page finish loading
    ${danh_sach_hang}    get text    ${table_danh_sach_hang}
    log    ${danh_sach_hang}
    ${lenght}   get line count    ${danh_sach_hang}
    @{list_ten_san_pham_san}    create list
    @{list_sku_san_pham_san}    create list
    @{list_ten_san_pham_KV}    create list
    @{list_ma_san_pham_KV}    create list
    FOR    ${i}    IN RANGE    0    ${lenght}    4
        #lấy tên sản phẩm trên sàn
        ${ten_san_pham}    get line    ${danh_sach_hang}    ${i}
        append to list    ${list_ten_san_pham_san}    ${ten_san_pham}
        # lấy SKU sản phẩm trên sàn
        ${i+}    evaluate    ${i}+1
        ${ma_sku_raw}    get line    ${danh_sach_hang}    ${i+}
        ${ma_sku}    get regexp matches    ${ma_sku_raw}    \\d+.-.(.*)    1
        log    ${ma_sku[0]}
        append to list    ${list_sku_san_pham_san}    ${ma_sku[0]}
        #lấy tên sản phẩm KV liên kết với sản phẩm trên sàn
        ${i2}    evaluate    ${i}+2
        ${ten_san_pham2}    get line    ${danh_sach_hang}    ${i2}
        append to list    ${list_ten_san_pham_KV}    ${ten_san_pham2}
        #lấy mã hàng hoá trên KV liên kết với sản phẩm trên sàn
        ${i3}    evaluate    ${i}+3
        ${ma_hang_hoa_raw}    get line    ${danh_sach_hang}    ${i3}
        ${ma_hang_hoa}    get regexp matches    ${ma_hang_hoa_raw}    (.*).-    1
        append to list    ${list_ma_san_pham_KV}    ${ma_hang_hoa}[0]
    END
    log many    ${list_ten_san_pham_san}
    log many    ${list_sku_san_pham_san}
    log    ${list_ten_san_pham_KV}
    log    ${list_ma_san_pham_KV}
    Đóng menu danh sách hàng liên kết
    [Return]     ${list_ten_san_pham_san}    ${list_sku_san_pham_san}    ${list_ten_san_pham_KV}    ${list_ma_san_pham_KV}

Lấy Danh sách tên và Sku hàng hoá Chưa liên kết trên sàn TMDT
    [Documentation]    sinht
    ...    Điều kiện: Đã liên kết hoặc chưa liên kết. mặc định: tất cả
    ...    Note: đăng nhập và đi đến thiết lập cửa hàng, chỉ lấy ra list sản phẩm trong trang đầu tiên của kết uqra tìm kiếm
    ...     keyword trả về kết quả là tên sản phẩm, và mã sku
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}
    wait until page finish loading
    Chọn tích hợp kênh bán theo tên sàn TMDT    ${ten_kenh_ban}
    ${ten_kenh_ban}    convert to lower case    ${ten_kenh_ban}
    wait element and click    //*[@id='${ten_kenh_ban}s']//div[text()='${ten_shop}' and not(contains(@class,'hide'))]/a
    Wait until page finish loading
    click element    ${radio_chua_lien_ket}
    Wait until page finish loading
    ${danh_sach_hang}    get text    ${table_danh_sach_hang}
    log    ${danh_sach_hang}
    ${lenght}   get line count    ${danh_sach_hang}
    @{list_ten_san_pham}    create list
    @{list_sku_san_pham}    create list
    FOR    ${i}    IN RANGE    0    ${lenght}    3
        ${ten_san_pham}    get line    ${danh_sach_hang}    ${i}
        append to list    ${list_ten_san_pham}    ${ten_san_pham}
        ${i+}    evaluate    ${i}+1
        ${ma_sku_raw}    get line    ${danh_sach_hang}    ${i+}
        ${ma_sku}    get regexp matches    ${ma_sku_raw}    \\d+.-.(.*)    1
        log    ${ma_sku[0]}
        append to list    ${list_sku_san_pham}    ${ma_sku[0]}
    END
    ${danh_sach_hang}    convert to list    ${danh_sach_hang}
    log many    @{list_ten_san_pham}
    log many    @{list_sku_san_pham}
    Đóng menu danh sách hàng liên kết
    [Return]    ${list_ten_san_pham}     ${list_sku_san_pham}

Bật tự động liên kết hàng hoá khi trùng SKU
    [Documentation]   sinhht
    ...    Note: cần đăng nhập và đi tới trang thiết lập cửa hàng, tên shop cần viết giống y hệt hiển thị trên giao diện
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}
    Chọn tích hợp kênh bán theo tên sàn TMDT    ${ten_kenh_ban}
    # click vào tên shop để hiện popup cập nhật kết nối sàn giao dịch
    wait element and click    (//div[text()='${ten_shop}' and not(contains(@class,'hide'))])[1]
    Wait until page finish loading
    ${ten_kenh_ban}    convert to title case    ${ten_kenh_ban}
    wait until element is visible    //a[@ng-click='vm.preSave${ten_kenh_ban}()']     timeout=10s
    # kiểm tra đã xpath bật tự động liên kết hiển thị hay chưa , nếu hiển thị thì click => tắt
    ${GET_auto_link_if_same_sku_ON}    get element count    ${toggle_tu_dong_lien_ket_trung_ma_hang_not_active}
    run keyword if    '${GET_auto_link_if_same_sku_ON}'=='1'    click element    ${toggle_tu_dong_lien_ket_trung_ma_hang_not_active}
    # lưu lại liên kết
    click element   //a[@ng-click='vm.preSave${ten_kenh_ban}()']
    wait until element is not visible     //a[@ng-click='vm.preSave${ten_kenh_ban}()']    timeout=1m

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
    run keywords    input text    ${textbox_tim_kiem_tren_san}     ${ten_san_pham_tren_san}    AND    Press Keys     ${textbox_tim_kiem_tren_san}    ENTER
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

Liên kết hàng hóa với sản phẩm trên kiotviet
    [Arguments]    ${ten_hang_hoa_tmdt}    ${ten_hang_hoa_kv}
#    Tìm kiếm hàng hóa trên sàn    ${ten_hang_hoa_tmdt}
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
    run keyword if    '${check}'=='True'    Click element using JS   ${checkbox_auto_select_lodate_not_active}

Click tắt chức năng tự động chọn hàng lô date khi tạo hoá đơn
    ${check}    run keyword and return status    page should contain element    ${checkbox_auto_select_lodate_active}
    run keyword if    '${check}'=='True'    Click element using JS   ${checkbox_auto_select_lodate_active}

Click bật chức năng 'Xác nhận vận đơn chuyển hoàn'
    ${check}    run keyword and return status    element should be enabled    ${checkbox_auto_xn_van_don_chuyen_hoan_not_click}
    run keyword if    '${check}'=='True'    Click element using JS   ${checkbox_auto_xn_van_don_chuyen_hoan_not_click}

Click tắt chức năng 'Xác nhận vận đơn chuyển hoàn'
    ${check}    run keyword and return status    element should be enabled   ${checkbox_auto_xn_van_don_chuyen_hoan_click}
    run keyword if    '${check}'=='True'    Click element using JS  ${checkbox_auto_xn_van_don_chuyen_hoan_click}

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
    wait until element is not visible       ${button_save_hh_kv}

*** Variables ***
${toast_check_message}                                  //div[@class="toast-message"]
${button_ql_thu_khac_active}                            //h3[text()='Thu khác khi bán hàng']/parent::div/following-sibling::div/span[@class='toogle active']
${button_ql_thu_khac_not_active}                        //h3[text()='Thu khác khi bán hàng']/parent::div/following-sibling::div/span[@class='toogle']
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
${select_so_luong_ban}                                  //div[@ng-show='vm.IsSyncOnHand']//span[@class='k-select']
${select_bang_gia_ban}                                  //div[preceding-sibling::label[text()='Bảng giá bán']]//span[@class='k-select']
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
${url_thiet_lap_cua_hang}                               ${web_url}/#/PosParameter#tab-product