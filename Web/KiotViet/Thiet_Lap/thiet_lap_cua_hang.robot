*** Settings ***
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Đi đến 'Thiết lập cửa hàng'
    go to   ${url_thiet_lap_cua_hang}
    wait until page finish loading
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
    wait until page contains element    //div[@class="ng-binding"][text()="${ten_shop}"]/a
    click element    //div[@class="ng-binding"][text()="${ten_shop}"]/a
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
    Đóng menu danh sách hàng liên kết
    [Return]    ${danh_sach_hang}

Mở menu cập nhật kết nối sàn giao dịch
    [Arguments]    ${ten_shop}
    wait element and click    //div[text()='${ten_shop}' and @class='ng-binding']

Bật tính năng đồng bộ số lượng bán
    run keyword and ignore error    wait until element is visible    ${toogle_dong_bo_so_luong_ban_not_active}

Tùy chỉnh cấu hình đồng bộ số lượng bán
    [Arguments]    ${tuy_chinh_so_luong_ban}
    click element    ${select_so_luong_ban}
    wait element and click    //li[@role="option"][.="${tuy_chinh_so_luong_ban}"]

Lưu cấu hình cập nhật kết nối sàn giao dịch
    click element    ${button_luu_cau_hinh_ket_noi}
    wait until page finish loading

Lấy Danh sách tên và Sku hàng hoá Chưa liên kết trên sàn TMDT
    [Documentation]    sinht
    ...    Điều kiện: Đã liên kết hoặc chưa liên kết. mặc định: tất cả
    ...    Note: đăng nhập và đi đến thiết lập cửa hàng, chỉ lấy ra list sản phẩm trong trang đầu tiên của kết uqra tìm kiếm
    ...     keyword trả về kết quả là tên sản phẩm, và mã sku
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}
    wait until page finish loading
    Chọn tích hợp kênh bán theo tên sàn TMDT    ${ten_kenh_ban}
    ${ten_kenh_ban}    convert to lower case    ${ten_kenh_ban}
    wait element and click    //*[@id="${ten_kenh_ban}s"]//div[text()="${ten_shop}" and not(contains(@class,'hide'))]/a
    Wait until page finish loading
    #click element    //input[@name="isConnectedRadio"]/following-sibling::span[.="${dieu_kien_tim_kiem}"]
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
    wait element and click    (//div[text()="${ten_shop}" and not(contains(@class,'hide'))])[1]
    Wait until page finish loading
    ${ten_kenh_ban}    convert to title case    ${ten_kenh_ban}
    wait until element is visible    //a[@ng-click="vm.preSave${ten_kenh_ban}()"]     timeout=10s
    # kiểm tra đã xpath bật tự động liên kết hiển thị hay chưa , nếu hiển thị thì click => tắt
    ${GET_auto_link_if_same_sku_ON}    get element count    ${auto_link_if_same_sku_ON_btn}
    run keyword if    '${GET_auto_link_if_same_sku_ON}'=='1'    click element    ${auto_link_if_same_sku_ON_btn}
    # lưu lại liên kết
    click element   //a[@ng-click="vm.preSave${ten_kenh_ban}()"]
    wait until element is not visible     //a[@ng-click="vm.preSave${ten_kenh_ban}()"]    timeout=1m

Xoá hàng hoá liên kết trên sàn và KV
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}    ${ten_san_pham_tren_san}
    Chọn tích hợp kênh bán theo tên sàn TMDT    ${ten_kenh_ban}
    wait until page finish loading
    Chọn danh sách hàng liên kết theo tên shop    ${ten_shop}
    run keywords    input text    ${textbox_tim_kiem}     ${ten_san_pham_tren_san}    AND    Press Keys     ${textbox_tim_kiem}    ENTER
    Wait until page finish loading
    ${results}    get text    ${table_danh_sach_hang}
    ${check}   run keyword and return status    should contains    ${results}     Chọn hàng liên kết
    run keyword if    '${check}'=='False'    click element    ${btn_huy_lien_ket_tren_thiet_lap}
    wait until page finish loading
    Đóng menu danh sách hàng liên kết

Tắt tự động liên kết hàng hoá khi trùng SKU
    [Documentation]   sinhht
    ...    Note: cần đăng nhập và đi tới trang thiết lập cửa hàng, tên shop cần viết giống y hệt hiển thị trên giao diện
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}
    Chọn tích hợp kênh bán theo tên sàn TMDT    ${ten_kenh_ban}
    # click vào tên shop để hiện popup cập nhật kết nối sàn giao dịch
    wait element and click    (//div[text()="${ten_shop}" and not(contains(@class,'hide'))])[1]
    Wait until page finish loading
    ${ten_kenh_ban}    convert to title case    ${ten_kenh_ban}
    wait until element is visible    //a[@ng-click="vm.preSave${ten_kenh_ban}()"]     timeout=10s
    # kiểm tra đã  tự động liên kết ở trạng thái tắt hay chưa, nếu chưa thì click => bật
    ${GET_auto_link_if_same_sku_ON}    get element count    ${auto_link_if_same_sku_OFF_btn}
    run keyword if    '${GET_auto_link_if_same_sku_ON}'=='1'    click element    ${auto_link_if_same_sku_OFF_btn}
    # lưu lại liên kết
    click element   //a[@ng-click="vm.preSave${ten_kenh_ban}()"]
    wait until element is not visible     //a[@ng-click="vm.preSave${ten_kenh_ban}()"]    timeout=1m

Tìm kiếm hàng hoá trên sàn TMDT
    [Documentation]    sinhht
    ...
    [Arguments]    ${ten_kenh_ban}    ${ten_shop}   ${ten_san_pham_tren_san}
    Chọn tích hợp kênh bán theo tên sàn TMDT    ${ten_kenh_ban}
    Chọn danh sách hàng liên kết theo tên shop    ${ten_shop}
    run keywords    input text    ${textbox_tim_kiem}     ${ten_san_pham_tren_san}    AND    Press Keys     ${textbox_tim_kiem}    ENTER
    ${ket_qua}    Lấy danh sách hàng trên Sàn TMDT
    [Return]    ${ket_qua}

*** Variables ***
${label_kenh_shopee}                                //span[text()='Shopee']
${label_kenh_lazada}                                //span[text()='Lazada']
${label_kenh_sendo}                                 //span[text()='Sendo']
${label_kenh_tiki}                                  //span[text()='Tiki']
${radio_da_lien_ket}                                //span[@class="ng-binding"][.="Đã liên kết"]
${radio_chua_lien_ket}                              //span[@class="ng-binding"][.="Chưa liên kết"]
${radio_tat_ca}                                     //span[@class="ng-binding"][.="Tất cả"]
${button_close_danh_sach_hang_lk}                   //div[@kendo-window="myKendoWindow"]/preceding-sibling::div//a[@role="button"]
${table_danh_sach_hang}                             //*[@id="grdChannelProduct"]/div[2]/table
${toogle_dong_bo_so_luong_ban_not_active}           //div[preceding-sibling::label[text()='Đồng bộ số lượng bán']]/span[@class='toogle']
${toogle_dong_bo_so_luong_ban_active}               //div[preceding-sibling::label[text()='Đồng bộ số lượng bán']]/span[@class='toogle active']
${select_so_luong_ban}                              //div[@ng-show="vm.IsSyncOnHand"]//span[@class="k-select"]
${button_luu_cau_hinh_ket_noi}                      //div[@kendo-window='myKendoWindow']//a[text()='Lưu']
${textbox_tim_kiem}                                 //input[@placeholder="Tìm kiếm theo item ID, mã hàng, tên hàng"] | //input[@placeholder='Tìm kiếm theo item ID, mã SKU, tên hàng']
${btn_huy_lien_ket_tren_thiet_lap}                  //a[@title="Hủy liên kết"]

#popup cập nhật kết nối sàn giao dịch
${auto_link_if_same_sku_ON_btn}                     //span[@class="toogle" and @ng-click="vm.onToggleChange('autoMappingSKU')"]    #xpath hiển thị tự động mapping đang đc bật
${auto_link_if_same_sku_OFF_btn}                    //span[@class="toogle active" and @ng-click="vm.onToggleChange('autoMappingSKU')"]    #xpath hiển thị tự động mapping đang đc tắt

${url_thiet_lap_cua_hang}                           ${web_url}/#/PosParameter#tab-product
