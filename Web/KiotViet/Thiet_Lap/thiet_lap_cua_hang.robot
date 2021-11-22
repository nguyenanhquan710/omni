*** Settings ***
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Đi đến 'Thiết lập cửa hàng'
    go to   ${url_thiet_lap_cua_hang}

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

Lấy danh sách hàng Kiotviet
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
${toogle_dong_bo_so_luong_ban_active}               //div[preceding-sibling::label[text()='Đồng bộ số lượng bán']]/span[@class='toogle']
${select_so_luong_ban}                              //div[@ng-show="vm.IsSyncOnHand"]//span[@class="k-select"]
${button_luu_cau_hinh_ket_noi}                      //div[@kendo-window='myKendoWindow']//a[text()='Lưu']

${url_thiet_lap_cua_hang}                           ${web_url}/#/PosParameter#tab-product
