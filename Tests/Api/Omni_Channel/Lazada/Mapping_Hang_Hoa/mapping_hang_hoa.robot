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
    [Tags]    KOL-1627  lazada    smoke    quick     live    dev   api    mapping
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                     ${ma_sp_kv}         ${ten_sp_kv}
    Lấy thông tin cấu hình thiết lập                                lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                              lazada              auto_mapping_product=${False}
    Lấy item id của sản phẩm                                        ${lazada_shop}      ${ten_sp_kv}
    Xóa mapping hàng hóa trên kiotviet                              ${lazada_shop}      ${ma_sp_kv}
    Tùy chỉnh đồng bộ mapping hàng hóa                              lazada              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã đồng bộ qua API

[Lazada] Xoá hàng hoá KV có liên kết với sàn TMĐT
    [Tags]     KOL-2042     lazada   system    live    dev    quick   api    mapping
    [Setup]    Kiểm tra HH KV đã được tạo                           auto2042APIlazada           HH KV LZD 2042 Xóa hh KV có lk sàn
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                mm01
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada        mm01                        auto2042APIlazada
    delete product thr api                                          auto2042APIlazada
    Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết                      mm01                    auto2042APIlazada

[Lazada] Thêm hàng hoá trên popup Danh sách hàng liên kết
    [Tags]       KOL-2044       lazada   system    live    dev    quick   api    mapping
    [Setup]    run keyword and ignore error             Delete product thr API              AT2044themHH02
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                                        SPKNPLTN123
    Tạo hàng hoá KV trên trang Danh mục qua API                         AT2044themHH02      HH KV LZD 2044 Kiểm tra thêm HH trên pp    auto_test   66000    50000    9000
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada            SPKNPLTN123         AT2044themHH02
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết      SPKNPLTN123         AT2044themHH02
*** Keywords ***
Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Lazada            ${lazada_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết
    [Arguments]    ${ma_sku_hh_san}    ${ma_hh_kv}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada     ${lazada_shop}    ${ma_sku_hh_san}
    should not contain    ${res.text}     "KvProductSku":"${ma_hh_kv}"
    should contain    ${res.text}     "KvProductSku":""

Kiểm tra HH KV đã được tạo
    [Arguments]     ${ma_hh}    ${ten_hh}
    ${get_pr_id_1}    Get product ID    ${ma_hh}
    run keyword if    '${get_pr_id_1}'=='0'    Tạo hàng hoá KV trên trang Danh mục qua API     ${ma_hh}     ${ten_hh}    auto_test   66000    50000    9000
    set test variable      ${ma_hh}         ${ma_hh}
    set test variable      ${ten_hh}        ${ten_hh}
    set test variable      ${gia_ban}       66000

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada           ${lazada_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${sku_sp_san}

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