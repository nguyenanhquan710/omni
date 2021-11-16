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
    wait until page contains element    //span[text()='${ten_san_tmdt}']
    click element    //span[text()='${ten_san_tmdt}']

Chọn danh sách hàng liên kết theo tên shop
    [Arguments]      ${ten_shop}
    wait until page contains element    //div[@class="ng-binding"][text()="${ten_shop}"]/a
    click element    //div[@class="ng-binding"][text()="${ten_shop}"]/a

Chọn filter 'Đã liên kết'
    click element    ${radio_da_lien_ket}

Đóng menu danh sách hàng liên kết
    click element    ${button_close_danh_sach_hang_lk}

Lấy danh sách hàng Kiotviet
    Wait until page finish loading
    ${danh_sach_hang}    get text    ${table_danh_sach_hang}
    Đóng menu danh sách hàng liên kết
    [Return]    ${danh_sach_hang}

*** Variables ***
${label_kenh_shopee}                     //span[text()='Shopee']
${label_kenh_lazada}                     //span[text()='Lazada']
${label_kenh_sendo}                      //span[text()='Sendo']
${label_kenh_tiki}                       //span[text()='Tiki']
${radio_da_lien_ket}                     //span[@class="ng-binding"][.="Đã liên kết"]
${button_close_danh_sach_hang_lk}        //div[@kendo-window="myKendoWindow"]/preceding-sibling::div//a[@role="button"]
${table_danh_sach_hang}                  //*[@id="grdChannelProduct"]/div[2]/table
${url_thiet_lap_cua_hang}                ${url}/#/PosParameter#tab-product
