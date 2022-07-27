*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Variables ***
${ma_sku_tiki}       TIKI002
${ten_sp_kv}         AUTOinventoryCaseTiki
${ma_sp_kv}          AUTOinventoryCaseTiki

*** Test Cases ***
[Tiki] Đồng bộ tồn kho trên Tiki
    [Tags]    KOL-1631    tiki    smoke   system   live    dev    quick   api    inventory
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                     ${ma_sp_kv}         ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập            tiki
    Bật đồng bộ tồn                             tiki
    Mapping hàng hóa trên sàn                   ${ma_sku_tiki}  ${ma_sp_kv}
    Lấy item id của sản phẩm                    ${tiki_shop}   ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Tiki thông qua API

[Tiki] Đồng bộ giá bán trên Tiki
    [Tags]   KOL-1632    tiki    smoke    live      dev    quick   api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                     ${ma_sp_kv}         ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập            tiki
    Bật đồng bộ giá                             tiki
    Lấy item id của sản phẩm                    ${tiki_shop}   ${ma_sp_kv}
    Mapping hàng hóa trên sàn                   ${ma_sku_tiki}  ${ma_sp_kv}
    Thay đổi giá của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Tiki thông qua API

[Tiki] Kiểm tra đồng bộ tồn kho hàng hóa = cách thay đổi công thức đồng bộ số lượng bán
   [Tags]   KOL-10284    tiki     quick     smoke   system    live    dev   api    inventory
   [Documentation]    Cập nhật kết nối => Thay đổi công thức đồng bộ số lượng bán = tồn kho - đặt hàng
        ...            Expected Result: Đồng bộ tồn kho đúng theo công thức = tồn kho - đặt hàng lên sàn
    Lấy thông tin cấu hình thiết lập            tiki
    Bật đồng bộ tồn                             tiki    2
    Lấy item id của sản phẩm                    ${tiki_shop}   ${ma_sp_kv}
    Mapping hàng hóa trên sàn                   ${ma_sku_tiki}  ${ma_sp_kv}
    Lấy thông tin tồn kho hh KV                 ${ma_sp_kv}
    Lấy thông tin khách hàng đặt qua API        ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên tiki theo công thức tồn kho trừ đặt hàng


*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get tiki channel id thr API    ${tiki_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_lazada}      ${ma_sp_kv}
    run keyword and ignore error                   wait until keyword succeeds    2x    5s      Delete product mapping Tiki thr API         ${tiki_shop}    ${ma_sp_kv}
    Mapping product with tiki thr API              ${tiki_shop}        ${ma_sku_tiki}          ${ma_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   [NUMBERS]
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}                  generate random string      3   123456789
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Lấy item id của sản phẩm
    [Arguments]    ${tiki_shop}   ${ma_sp_kv}
    ${item_id}  Get item id in Tiki by product code thr API     ${tiki_shop}   ${ma_sp_kv}
    set test variable    ${item_id}             ${item_id}

Kiểm tra đồng bộ tồn kho trên Tiki thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Tiki

Kiểm tra đồng bộ giá trên Tiki thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Tiki

Kiểm tra đồng bộ tồn kho trên Tiki
    ${response}     Get item information via Tiki api     ${item_id}
    log    ${response.json()}
    should be equal as numbers     ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}   ${ton_moi}

Kiểm tra đồng bộ giá trên Tiki
    ${response}     Get item information via tiki api     ${item_id}
    should be equal as numbers     ${response.json()['price']}  ${gia_moi}

Kiểm tra đồng bộ tồn kho trên tiki theo công thức tồn kho trừ đặt hàng
   ${ton_tru_dat}   evaluate  ${ton_kho}-${KH_dat}
   ${item_id}  Get item id in Tiki by product code thr API     ${tiki_shop}   ${ma_sp_kv}
   ${response}     Get item information via tiki api     ${item_id}
   log  ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}
   should be equal as numbers    ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}     ${ton_tru_dat}
