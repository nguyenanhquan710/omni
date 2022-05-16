*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup        Login qua API

*** Variables ***
${ma_sp_kv_mapping_hang_hoa}           SP00909887670

*** Test Cases ***
[Shopee] Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]    KOL-16221   shopee    smoke    live   dev   quick   api    #important
    Lấy thông tin cấu hình thiết lập                                shopee
    Tùy chỉnh đồng bộ mapping hàng hóa                              Shopee              auto_mapping_product=${False}
    Xóa mapping hàng hóa
    Tùy chỉnh đồng bộ mapping hàng hóa                              Shopee              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã đồng bộ qua API                            ${ma_sp_kv_mapping_hang_hoa}

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   ${identity_id}    Get shopee channel id and identitykey id thr API      ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Xóa mapping hàng hóa
    run keyword and ignore error    Delete product mapping shopee thr API           ${shopee_shop}      ${ma_sp_kv_mapping_hang_hoa}

Kiểm tra hàng hóa đã đồng bộ
    [Arguments]    ${ma_sku_kv}
    ${get_item_id}    ${get_parent_item_id}    ${ma_sku_shopee}    Get item id, parent item id and item sku in Shopee by Kv Product Sku thr API   ${shopee_shop}      ${ma_sku_kv}
    should be equal as strings    ${ma_sku_shopee}      ${ma_sku_kv}

Kiểm tra hàng hóa đã đồng bộ qua API
    [Arguments]    ${ma_sku_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã đồng bộ  ${ma_sku_kv}