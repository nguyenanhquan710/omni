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
[Tiki] Đồng bộ giá bán trên Tiki
    [Tags]   KOL-1632    tiki    smoke    live      dev    quick   api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                     ${ma_sp_kv}         ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập            tiki
    Bật đồng bộ giá                             tiki
    Lấy item id của sản phẩm                    ${tiki_shop}   ${ma_sp_kv}
    Mapping hàng hóa trên sàn                   ${ma_sku_tiki}  ${ma_sp_kv}
    Thay đổi giá của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Tiki thông qua API

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get tiki channel id thr API    ${tiki_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_lazada}      ${ma_sp_kv}
    run keyword and ignore error                   wait until keyword succeeds    2x    5s      Xóa mapping HH Tiki bằng sản phẩm trên sàn         ${tiki_shop}    ${ma_sp_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki                  ${ma_sku_tiki}          ${ma_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   [NUMBERS]
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Lấy item id của sản phẩm
    [Arguments]    ${tiki_shop}   ${ma_sp_kv}
    ${item_id}  Get item id in Tiki by product code thr API     ${tiki_shop}   ${ma_sp_kv}
    set test variable    ${item_id}             ${item_id}

Kiểm tra đồng bộ giá trên Tiki thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Tiki

Kiểm tra đồng bộ giá trên Tiki
    ${response}     Get item information via tiki api     ${item_id}
    should be equal as numbers     ${response.json()['price']}  ${gia_moi}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Tiki                        ${tiki_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    wait until keyword succeeds    10x   25S         should contain            ${resp.text}         KvProductSku":"${ma_hh_kv}"
