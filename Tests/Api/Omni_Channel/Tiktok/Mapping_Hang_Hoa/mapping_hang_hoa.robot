*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}         ${ten_sp_kv}

*** Variables ***
${ma_sp_kv}           TIKTOKMAP
${ma_sku_tiktok}      TIKTOKMAP
${ma_sp_kv1}          TIKTOKNOMAP
${ma_sku_tiktok1}     TIKTOKNOMAP
${ten_sp_kv}          AUTO mapping TIKTOK
${ten_nhom}           auto_test
#${item_id}            1729555769986877681

*** Test Cases ***
[Tiktok] Tạo hàng hóa mới trên KV và Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]   Thêm mới hàng hóa A ở KV trùng SKU SP B trên sàn tiktok  => TỰ ĐỘNG LIÊN KẾT SP B TRÊN SÀN VỚI SP A TRÊN KV
    [Tags]      KOL-7929    tiktok    smoke    system    live    dev       api     mapping
    Lấy product id của hàng hóa tiktok                              ${ma_sku_tiktok}
    Run keyword and ignore error      Xóa mapping hàng hóa trên sàn tiktok      ${tiktok_shop}    ${product_id_tiktok}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_sp_kv}         ${ma_sp_kv}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn                 ${ma_sku_tiktok}
    Xoá hàng hoá KV qua API                                         ${ma_sp_kv}
    Tạo hàng hoá KV trên trang Danh mục qua API                     ${ma_sp_kv}     ${ten_sp_kv}    ${ten_nhom}     10000      5000      10
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok             auto_mapping_product=${True}
    Chờ đến khi hàng hóa mapping                                    ${product_id_tiktok}      "KvProductSku":"${ma_sp_kv}"

[Tiktok] Update mã hàng hóa trên KV và Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]   Update hàng hóa A ở KV trùng SKU SP B trên sàn tiktok  => TỰ ĐỘNG LIÊN KẾT SP B TRÊN SÀN VỚI SP A TRÊN KV
    [Tags]      KOL-7925    tiktok    smoke   system    live    dev       api     mapping
    Lấy product id của hàng hóa tiktok                              ${ma_sku_tiktok1}
    Run keyword and ignore error      Xóa mapping hàng hóa trên sàn tiktok      ${tiktok_shop}    ${ma_sku_tiktok1}
    Lấy thông tin cấu hình thiết lập                                tiktok
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok             auto_mapping_product=${True}
    Xoá hàng hoá KV qua API                                         ${ma_sp_kv}
    Xoá hàng hoá KV qua API                                         ${ma_sp_kv1}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_sp_kv1}    ${ten_sp_kv}    ${ten_nhom}     10000      5000      10
#    Tạo hàng hoá KV trên trang Danh mục qua API                     ${ma_sp_kv1}    ${ten_sp_kv}    ${ten_nhom}     10000      5000      10
    Cập nhật mã hàng hóa qua API                                    ${ma_sp_kv1}    pro     ${ma_sp_kv}
    Chờ đến khi hàng hóa mapping                                    ${product_id_tiktok}      "KvProductSku":"${ma_sp_kv}"
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok             auto_mapping_product=${False}
    Xoá hàng hoá KV qua API                                         ${ma_sp_kv}
    Xoá hàng hoá KV qua API                                         ${ma_sp_kv1}

*** Keywords ***
Kiểm tra và hủy liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn tiktok          ${tiktok_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_sp_san}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Xóa liên kết mapping hàng hóa
    [Arguments]    ${ma_sp_kv}
    run keyword and ignore error         Delete product mapping Tiktok thr API         ${tiktok_shop}     ${ma_sp_kv}

Kiểm tra mapping hàng hóa
    [Arguments]     ${search_key}    @{check_msg}
    ${resp}    api_tiktok.api get thông tin hàng hóa trên sàn tiktok       ${tiktok_shop}     ${search_key}
    should contains     ${resp.text}     @{check_msg}

Chờ đến khi hàng hóa mapping
    [Arguments]     ${search_key}    @{check_msg}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra mapping hàng hóa     ${search_key}    @{check_msg}

Lấy product id của hàng hóa tiktok
    [Arguments]    ${ma_sku_tiktok}
    ${response}     Get item information via tiktok api    ${tiktok_shop}    ${ma_sku_tiktok}
    set test variable    ${product_id_tiktok}       ${response.json()['data']['product_id']}