*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Variables ***
${ma_sku_lazada}     AUTOinventoryCaseLazada
${ten_sp_kv}         AUTOinventoryCaseLazada
${ma_sp_kv}          AUTOinventoryCaseLazada

*** Test Cases ***
[Lazada] Đồng bộ giá bán trên Lazada
    [Tags]   KOL-1626  lazada    smoke   quick   system  live    dev   api    price
    [Setup]    Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}         ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ giá                             lazada
    Lấy item id của sản phẩm                    ${lazada_shop}   ${ten_sp_kv}
    Mapping hàng hóa trên sàn                   ${ma_sku_lazada}  ${ma_sp_kv}
    Thay đổi giá của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Lazada thông qua API

[Lazada] Đồng bộ tồn kho trên Lazada
    [Tags]   KOL-1625    lazada     quick     smoke  system  live    dev   api    inventory
    [Setup]    Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}         ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập            lazada
    Bật đồng bộ tồn                             lazada
    Lấy item id của sản phẩm                    ${lazada_shop}   ${ten_sp_kv}
    Mapping hàng hóa trên sàn                   ${ma_sku_lazada}  ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Lazada thông qua API

[Lazada] Kiểm tra đồng bộ tồn kho hàng hóa = cách thay đổi công thức đồng bộ số lượng bán
   [Tags]   KOL-10267    lazada     quick     smoke  system  live    dev   api    inventory
   [Documentation]    Cập nhật kết nối => Thay đổi công thức đồng bộ số lượng bán = tồn kho - đặt hàng
        ...            Expected Result: Đồng bộ tồn kho đúng theo công thức = tồn kho - đặt hàng lên sàn
   Lấy thông tin cấu hình thiết lập            lazada
   Bật đồng bộ tồn                             lazada       2
   Lấy item id của sản phẩm                    ${lazada_shop}   ${ten_sp_kv}
   Mapping hàng hóa trên sàn                   ${ma_sku_lazada}  ${ma_sp_kv}
   Lấy thông tin tồn kho hh KV                 ${ma_sp_kv}
   Lấy thông tin khách hàng đặt qua API        ${ma_sp_kv}
   Kiểm tra đồng bộ tồn kho trên Lazada theo công thức tồn kho trừ đặt hàng

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get lazada channel id thr API    ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_lazada}      ${ma_sp_kv}
    run keyword and ignore error          Delete product mapping Lazada                    ${lazada_shop}    ${ma_sp_kv}       ${item_id}
    Mapping product with Lazada thr API              ${lazada_shop}   ${ma_sku_lazada}  ${ma_sp_kv}   ${item_sku}  ${ten_sp_kv}

Thay đổi giá của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${response}     Get item information via lazada api     ${parent_item_id}   ${item_id}
    ${gia_cu}      catenate     ${response.json()['data']['skus'][0]['price']}
    ${gia_moi}     evaluate     ${gia_cu}+1000
    set test variable           ${gia_moi}     ${gia_moi}
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_moi}  none

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${ton_moi}                  generate random string      3   123456789
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Lấy item id của sản phẩm
    [Arguments]    ${lazada_shop}   ${ma_sp_kv}
    ${item_id}  ${parent_item_id}  ${item_sku}  Get item id and parent item id in Lazada by kv product name     ${lazada_shop}   ${ma_sp_kv}
    set test variable    ${item_id}             ${item_id}
    set test variable    ${parent_item_id}      ${parent_item_id}
    set test variable    ${item_sku}            ${item_sku}

Kiểm tra đồng bộ tồn kho trên Lazada thông qua API
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Lazada

Kiểm tra đồng bộ tồn kho trên Lazada
    ${response}     Get item information via Lazada api     ${parent_item_id}   ${item_id}
    log    ${response.json()}
    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}   ${ton_moi}

Kiểm tra đồng bộ giá trên Lazada thông qua API
    ${retry}    evaluate    ${retry}+1
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ giá trên Lazada

Kiểm tra đồng bộ giá trên Lazada
    ${response}     Get item information via lazada api     ${parent_item_id}   ${item_id}
    log    ${response.json()}
    should be equal as numbers     ${response.json()['data']['skus'][0]['price']}  ${gia_moi}

Kiểm tra đồng bộ tồn kho trên Lazada theo công thức tồn kho trừ đặt hàng
  # [Arguments]       ${item_id}=${ma_sku_lazada}
    ${ton_tru_dat}   evaluate  ${ton_kho}-${KH_dat}
    ${item_id}  ${parent_item_id}  ${item_sku}  Get item id and parent item id in Lazada by kv product name     ${lazada_shop}   ${ma_sp_kv}
    ${response}     Get item information via Lazada api     ${parent_item_id}   ${item_id}
    Log    ${response.json()['data']['skus'][0]['quantity']}
    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}   ${ton_tru_dat}