*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
#Resource    ../../../../Omni_Channel/Lazada/Hang_Hoa/Dong_Bo_Ton_Kho_Va_Gia/dong_bo_ton_kho_va_gia.robot
Suite Setup        Login qua API

*** Variables ***
${ma_sku_lazada}     AUTOinventoryCaseLazada
${ten_sp_kv}         AUTOinventoryCaseLazada
${ten_sp_lazada}     AUTOinventoryCaseLazada
${ma_sp_kv}          AUTOinventoryCaseLazada
###KOL-10269####
${ma_sp_kv_10269}           AUTOLazadaMapping
${ma_sp_kv1_10269}          AUTOLazadaMapping1
${ten_sp_kv}          AUTO mapping Lazada
${ten_nhom}           auto_test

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
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                    ${ma_sku_lazada}  ${ma_sp_kv}
    Thay đổi tồn của sản phẩm                   ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Lazada thông qua API        AUTOinventoryCaseLazada     ${ton_moi}

Kiểm tra đồng bộ tồn kho LZD sau khi thực hiện liên kết hàng hóa
    [Tags]   KOL-10265    lazada     quick      system  live    dev   api    inventory
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                  ${ma_sp_kv}         ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập                             lazada
    Bật đồng bộ tồn                                              lazada
    Lấy item id của sản phẩm                                     ${lazada_shop}   ${ten_sp_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada     ${ma_sku_lazada}  ${ma_sp_kv}
    Lấy thông tin tồn kho hh KV                                  ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Lazada thông qua API           ${ma_sku_lazada}    ${ton_kho}

[Lazada] Kiểm tra đồng bộ tồn kho hàng hóa = cách thay đổi công thức đồng bộ số lượng bán
   [Tags]   KOL-10267    lazada     quick     system  live    dev   api    inventory
   [Documentation]    Cập nhật kết nối => Thay đổi công thức đồng bộ số lượng bán = tồn kho - đặt hàng
        ...            Expected Result: Đồng bộ tồn kho đúng theo công thức = tồn kho - đặt hàng lên sàn
   Lấy thông tin cấu hình thiết lập            lazada
   Bật đồng bộ tồn                             lazada       2
   Lấy item id của sản phẩm                    ${lazada_shop}   ${ten_sp_kv}
   Mapping hàng hóa trên sàn                   ${ma_sku_lazada}  ${ma_sp_kv}
   Lấy thông tin tồn kho hh KV                 ${ma_sp_kv}
   Lấy thông tin khách hàng đặt qua API        ${ma_sp_kv}
   Kiểm tra đồng bộ tồn kho trên Lazada theo công thức tồn kho trừ đặt hàng

[Lazada] Kiểm tra đồng bộ tồn kho hàng hóa khi tự động xóa liên kết khi hàng hóa thay đổi
    [Tags]     KOL-10269    lazada     quick      system  live    dev   api    inventory
    [Documentation]    Bật tự động xóa liên kết khi mã hàng thay đổi. Hàng hóa A1 đang liên kết với hàng hóa A1 trên sàn
       ...             Update mã hàng A1 thành B1 cũng trùng với hàng hóa trên sàn LZD
       ...            Expected Result: Tự động xóa mapping hàng hóa A1 với hàng A1 và mapping với hàng A2 . Đồng bộ tồn kho lên sàn
    Lấy thông tin cấu hình thiết lập           lazada
    Bật đồng bộ tồn                            lazada
    Tùy chỉnh đồng bộ mapping hàng hóa         Lazada           auto_mapping_product=${True}
    Xoá hàng hoá KV qua API                    ${ma_sp_kv_10269}
    Tạo hàng hoá KV trên trang Danh mục qua API                 ${ma_sp_kv_10269}      ${ten_sp_kv}    ${ten_nhom}     10000      5000      10
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết             ${ma_sp_kv_10269}      ${ma_sp_kv_10269}
    Lấy thông tin cấu hình thiết lập           lazada
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi    lazada         auto_delete_mapping_product=${True}
    Xoá hàng hoá KV qua API                    ${ma_sp_kv1_10269}
    Cập nhật mã hàng hóa qua API               ${ma_sp_kv_10269}     pro      ${ma_sp_kv1_10269}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết             ${ma_sp_kv1_10269}      ${ma_sp_kv1_10269}
    Lấy thông tin tồn kho hh KV                ${ma_sp_kv1_10269}
    Kiểm tra đồng bộ tồn kho trên Lazada thông qua API          ${ma_sp_kv1_10269}      ${ton_kho}
    Bật/Tắt Xóa liên kết hàng hóa nếu Mã hàng - SKU thay đổi    lazada         auto_delete_mapping_product=${False}

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get lazada channel id thr API    ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_lazada}      ${ma_sp_kv}
    run keyword and ignore error          wait until keyword succeeds    2x    5s   Xóa mapping HH Lazada bằng sản phẩm trên sàn        ${lazada_shop}       ${item_id}
    run keyword and ignore error          Xóa mapping HH Lazada bằng sản phẩm trên sàn                   ${lazada_shop}        ${item_id}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada           ${ma_sku_lazada}  ${ma_sp_kv}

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
    [Return]    ${item_id}     ${item_sku}

Kiểm tra đồng bộ tồn kho trên Lazada thông qua API
    [Arguments]     ${item_id}    ${ton}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên Lazada     ${item_id}    ${ton}

Kiểm tra đồng bộ tồn kho trên Lazada
    [Arguments]     ${item_id}    ${ton}
    ${item_id}  ${parent_item_id}   Get item id and parent item id in Lazada by kv product sku     ${lazada_shop}    ${item_id}
    ${response}     Get item information via Lazada api     ${parent_item_id}   ${item_id}
    log    ${response.json()['data']['skus'][0]['quantity']}
    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}    ${ton}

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
    ${item_id}  ${parent_item_id}   Get item id and parent item id in Lazada by kv product sku     ${lazada_shop}   ${ma_sp_kv}
    ${response}     Get item information via Lazada api     ${parent_item_id}   ${item_id}
    Log    ${response.json()['data']['skus'][0]['quantity']}
    should be equal as numbers     ${response.json()['data']['skus'][0]['quantity']}   ${ton_tru_dat}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada            ${lazada_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    wait until keyword succeeds    ${retry}x     ${retry_interval}         should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

