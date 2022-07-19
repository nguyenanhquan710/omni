*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API
*** Variables ***
${ma_sku_shopee}     100013044
${ma_sp_kv}          AUTOinventoryCase1

*** Test Cases ***
[Shopee] Đồng bộ giá bán trên shopee
    [Tags]    KOL-1624  shopee   smoke   system   live    dev    quick  api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo             ${ma_sp_kv}         ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                        shopee
    Bật đồng bộ giá                                         shopee
    Mapping hàng hóa trên sàn                               ${ma_sku_shopee}  ${ma_sp_kv}
    Thay đổi giá của sản phẩm                               ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Shopee thông qua API

[Shopee] Đồng bộ tồn kho trên shopee
    [Tags]    KOL-1623  shopee   smoke   system    live   dev   quick   api    inventory
    Lấy thông tin cấu hình thiết lập            shopee
    Bật đồng bộ tồn                             shopee
    Mapping hàng hóa trên sàn                   ${ma_sku_shopee}  ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API

[Shopee] Đồng bộ tồn và giá sau khi xóa và thêm mới kết nối gian hàng
    [Tags]      KOL-8628    shopee    system    live   dev   quick   api    inventory


*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}    ${identitykey_id}  Get shopee channel id and identitykey id thr API    ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_shopee}      ${ma_sp_kv}
    Run keyword and ignore error            Delete product mapping shopee thr API            ${shopee_shop}   ${ma_sku_shopee}
    Mapping product with shopee thr API     ${shopee_shop}   ${ma_sku_shopee}  ${ma_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${gia_moi}                  generate random string      6   [NUMBERS]
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}                  generate random string      3   [NUMBERS]
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Kiểm tra đồng bộ giá trên Shopee thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Shopee

Kiểm tra đồng bộ giá trên Shopee
    ${get_map_id}   ${get_item_id}   ${get_parent_item_id}     Get map id, item id, parent item id in Shopee by item sku thr API     ${shopee_shop}    ${ma_sku_shopee}
    ${response}     Get item information via shopee api     ${get_item_id}
    should be equal as numbers   ${response.json()['item']['price']}  ${gia_moi}

Kiểm tra đồng bộ tồn kho trên Shopee thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Shopee

Kiểm tra đồng bộ tồn kho trên Shopee
    ${get_map_id}   ${get_item_id}   ${get_parent_item_id}     Get map id, item id, parent item id in Shopee by item sku thr API     ${shopee_shop}    ${ma_sku_shopee}
    ${response}     Get item information via shopee api     ${get_item_id}
    should be equal as numbers    ${response.json()['item']['stock']}   ${ton_moi}