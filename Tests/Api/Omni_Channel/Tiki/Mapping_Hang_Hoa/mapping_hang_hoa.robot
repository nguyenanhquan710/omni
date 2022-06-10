*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup        Login qua API

*** Variables ***
${ma_sp_kv}           TIKIMAP3

*** Test Cases ***
[Tiki] Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]    KOL-1633   tiki   smoke    live    dev    quick   api    mapping
    Lấy thông tin cấu hình thiết lập                                tiki
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiki              auto_mapping_product=${False}
    Xóa liên kết mapping hàng hóa                                   ${ma_sp_kv}
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiki              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã mapping qua API                            ${ma_sp_kv}

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get tiki channel id thr API    ${tiki_shop}
    set suite variable    ${channel_id}     ${channel_id}

Xóa liên kết mapping hàng hóa
    [Arguments]    ${ma_sp_kv}
    run keyword and ignore error         Delete product mapping Tiki thr API         ${tiki_shop}    ${ma_sp_kv}

Kiểm tra hàng hóa đã đồng bộ
    [Arguments]    ${ma_sku_kv}
    ${ma_sku_tiki}  Get item sku tiki by kv product sku     ${tiki_shop}   ${ma_sku_kv}
    should be equal as strings    ${ma_sku_tiki}      ${ma_sku_kv}

Kiểm tra hàng hóa đã mapping qua API
    [Arguments]    ${ma_sku_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã đồng bộ  ${ma_sku_kv}