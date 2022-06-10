*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup        Login qua API

*** Variables ***
${ten_sp_kv}          AUTO mapping hh case 1 bánh ngọt
${ma_sp_kv}           automapcase11458796

*** Test Cases ***
[Lazada] Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]    KOL-16271  lazada    smoke    quick     live    dev   api    mapping
    Lấy thông tin cấu hình thiết lập                                lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                              lazada              auto_mapping_product=${False}
    Lấy item id của sản phẩm                                        ${lazada_shop}      ${ten_sp_kv}
    Xóa mapping hàng hóa trên kiotviet                              ${lazada_shop}      ${ma_sp_kv}
    Tùy chỉnh đồng bộ mapping hàng hóa                              lazada              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã đồng bộ qua API

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get lazada channel id thr API    ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}

Lấy item id của sản phẩm
    [Arguments]    ${lazada_shop}   ${ma_sp_kv}
    ${item_id}  ${parent_item_id}  ${item_sku}  Get item id and parent item id in Lazada by kv product name     ${lazada_shop}   ${ten_sp_kv}
    set test variable    ${item_id}             ${item_id}
    set test variable    ${parent_item_id}      ${parent_item_id}
    set test variable    ${item_sku}            ${item_sku}

Xóa mapping hàng hóa trên kiotviet
    [Arguments]    ${lzd_shop}       ${ma_sp_kv}
    run keyword and ignore error    Delete product mapping Lazada             ${lazada_shop}   ${ma_sp_kv}    ${item_id}

Kiểm tra hàng hóa đã đồng bộ
    ${item_id}  ${parent_item_id}  ${item_sku}  Get item id and parent item id in Lazada by kv product name     ${lazada_shop}   ${ten_sp_kv}
    should be equal as strings    ${ma_sp_kv}      ${item_sku}

Kiểm tra hàng hóa đã đồng bộ qua API
    [Arguments]
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã đồng bộ