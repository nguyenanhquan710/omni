*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Variables ***
${ma_sku_tiki}       TIKI002
${ten_sp_kv}         AUTOinventoryCaseTiki
${ma_sp_kv}          AUTOinventoryCaseTiki
###KOL-10286###
${ma_sp_kv_10286}           AUTOTIKIMapping
${ma_sp_kv1_10286}          AUTOTIKIMappingUpdate
${ten_sp_kv}          AUTO mapping TIKI
${ten_nhom}           auto_test

*** Test Cases ***
[Tiki] Đồng bộ tồn kho trên Tiki
    [Tags]    KOL-1631    tiki    smoke   system   live    dev    quick   api    inventory
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                     ${ma_sp_kv}      ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật đồng bộ tồn                                                 tiki
    Mapping hàng hóa trên sàn                                       ${ma_sku_tiki}   ${ma_sp_kv}
    Lấy item id của sản phẩm                                        ${tiki_shop}     ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                                       ${ma_sp_kv}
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

[Tiki] Kiểm tra đồng bộ tồn kho Tiki sau khi thực hiện liên kết hàng hóa
     [Tags]    KOL-10282   tiki      system   live    dev    quick   api    inventory
     Lấy thông tin cấu hình thiết lập                                tiki
     Bật đồng bộ tồn                                                 tiki
     Mapping hàng hóa trên sàn                                       ${ma_sku_tiki}   ${ma_sp_kv}
     Lấy item id của sản phẩm                                        ${tiki_shop}     ${ma_sp_kv}
     Lấy thông tin tồn kho hh KV                                     ${ma_sp_kv}
     Kiểm tra đồng bộ tồn kho trên Tiki thông qua API                ${ma_sku_tiki}   ${ton_kho}

[Tiki] Kiểm tra đồng bộ tồn kho hàng hóa = cách thay đổi công thức đồng bộ số lượng bán
   [Tags]   KOL-10284    tiki     quick        system    live    dev   api    inventory
   [Documentation]    Cập nhật kết nối => Thay đổi công thức đồng bộ số lượng bán = tồn kho - đặt hàng
        ...            Expected Result: Đồng bộ tồn kho đúng theo công thức = tồn kho - đặt hàng lên sàn
    Lấy thông tin cấu hình thiết lập            tiki
    Bật đồng bộ tồn                             tiki
    Lấy item id của sản phẩm                    ${tiki_shop}   ${ma_sp_kv}
    Mapping hàng hóa trên sàn                   ${ma_sku_tiki}  ${ma_sp_kv}
    Lấy thông tin tồn kho hh KV                 ${ma_sp_kv}
    Lấy thông tin khách hàng đặt qua API        ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên tiki theo công thức tồn kho trừ đặt hàng

[Tiki] Kiểm tra đồng bộ tồn kho hàng hóa khi tự động xóa liên kết khi hàng hóa thay đổi
   [Tags]   KOL-10286   tiki     quick        system    live    dev   api    inventory
   [Documentation]     Bật tự động xóa liên kết khi mã hàng thay đổi. Hàng hóa A1 đang liên kết với hàng hóa A1 trên sàn
       ...             Update mã hàng A1 thành B1 cũng trùng với hàng hóa trên sàn TIKI
       ...             Expected Result: Tự động xóa mapping hàng hóa A1 với hàng A1 và mapping với hàng A2 . Đồng bộ tồn kho lên sàn
    Lấy thông tin cấu hình thiết lập            tiki
    Bật đồng bộ tồn                             tiki
    Tùy chỉnh đồng bộ mapping hàng hóa          tiki               auto_mapping_product=${True}
    Xoá hàng hoá KV qua API                                        ${ma_sp_kv_10286}        ${ma_sp_kv1_10286}
    Tạo hàng hoá KV trên trang Danh mục qua API                    ${ma_sp_kv_10286}        ${ten_sp_kv}    ${ten_nhom}     10000      5000      10
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết               ${ma_sp_kv_10286}       ${ma_sp_kv_10286}
    Lấy thông tin cấu hình thiết lập            tiki
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi       tiki         auto_delete_mapping_product=${True}
    Xoá hàng hoá KV qua API
    Cập nhật mã hàng hóa qua API                                   ${ma_sp_kv_10286}      pro     ${ma_sp_kv1_10286}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết               ${ma_sp_kv1_10286}       ${ma_sp_kv1_10286}
    Lấy thông tin tồn kho hh KV                                    ${ma_sp_kv1_10286}
    Kiểm tra đồng bộ tồn kho trên Tiki thông qua API               ${ma_sp_kv1_10286}         ${ton_kho}
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi       tiki         auto_delete_mapping_product=${False}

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
    [Arguments]     ${item_id}    ${ton}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Tiki       ${item_id}    ${ton}

Kiểm tra đồng bộ giá trên Tiki thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Tiki

Kiểm tra đồng bộ tồn kho trên Tiki
    [Arguments]     ${item_id}     ${ton}
    ${item_id}  Get item id in Tiki by product code thr API     ${tiki_shop}   ${ma_sp_kv}
    ${response}     Get item information via Tiki api           ${item_id}
    log    ${response.json()}
    should be equal as numbers     ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}   ${ton}

Kiểm tra đồng bộ giá trên Tiki
    ${response}     Get item information via tiki api     ${item_id}
    should be equal as numbers     ${response.json()['price']}  ${gia_moi}

Kiểm tra đồng bộ tồn kho trên tiki theo công thức tồn kho trừ đặt hàng
   ${ton_tru_dat}   evaluate  ${ton_kho}-${KH_dat}
   ${item_id}  Get item id in Tiki by product code thr API     ${tiki_shop}   ${ma_sp_kv}
   ${response}     Get item information via tiki api           ${item_id}
   log  ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}
   should be equal as numbers    ${response.json()['inventory']['warehouse_stocks'][0]['quantity_available']}     ${ton_tru_dat}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Tiki                        ${tiki_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    wait until keyword succeeds    10x   25S         should contain            ${resp.text}         KvProductSku":"${ma_hh_kv}"
