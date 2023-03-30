*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Variables ***
${ten_sp_kv}                    AUTO mapping hh case 1 bánh ngọt
${ma_sp_kv}                     automapcase11458796
${ma_sp_nhieu_thuoc_tinh_1}     abcc1124
${ten_sp_nhieu_thuoc_tinh_1}    Aó phao lông vũ họa tiết GẤU BEAR xinh xắn - đỏ
${ma_sp_nhieu_thuoc_tinh_2}     abcc1123
${ten_sp_nhieu_thuoc_tinh_2}    Aó phao lông vũ họa tiết GẤU BEAR xinh xắn - xanh

*** Test Cases ***
[Lazada] Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]    KOL-1627  lazada    smoke     live    dev   api    mapping
    [Setup]    Login qua API
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                lazada
    Xoá hàng hoá KV qua API                                         ${ma_sp_kv}
    Tạo hàng hoá KV trên trang Danh mục qua API                     ${ma_sp_kv}     ${ten_sp_kv}    auto_test     10000      5000      10
    Tùy chỉnh đồng bộ mapping hàng hóa                              lazada              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã đồng bộ qua API

[Lazada] Xoá hàng hoá KV có liên kết với sàn TMĐT
    [Tags]     KOL-2042     lazada   system    live    dev   api    mapping
    [Setup]    run keywords      Login qua API     AND    Kiểm tra hàng hóa KV đã được tạo                          auto2042APIlazada           HH KV LZD 2042 Xóa hh KV có lk sàn
    Mapping hàng hóa trên sàn Lazada với sản phẩm KV                                        mm01                    auto2042APIlazada
    Xoá hàng hoá KV qua API                                                                 auto2042APIlazada
    Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết                  mm01                    auto2042APIlazada

[Lazada] Thêm hàng hoá trên popup Danh sách hàng liên kết
    [Tags]       KOL-2044       lazada   system    live    dev   api    mapping
    [Setup]    run keywords      Login qua API     AND    run keyword and ignore error             Delete product thr API              AT2044themHH022222
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                                        207128
    Tạo hàng hoá KV trên trang Danh mục qua API                         AT2044themHH022222      HH KV LZD 2044 Kiểm tra thêm HH trên pp    auto_test   66000    50000    9000
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada            207128         AT2044themHH022222
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết      207128         AT2044themHH022222

[Lazada] Kiểm tra thông tin hàng hóa đa thuộc tính
    [Tags]       KOL-19608    lazada   system   smoke   live    dev   api
    [Setup]   Login qua API
    Kiểm tra hàng đa thuộc tính trong danh sách         ${ma_sp_nhieu_thuoc_tinh_1}      ${ten_sp_nhieu_thuoc_tinh_1}
    Kiểm tra hàng đa thuộc tính trong danh sách         ${ma_sp_nhieu_thuoc_tinh_2}      ${ten_sp_nhieu_thuoc_tinh_2}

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
    ${check_1}    run keyword and return status     should contain    ${res.text}     "KvProductSku":"${ma_hh_kv}{DEL
    run keyword if     '${check_1}'=='True'    Xóa mapping HH Lazada bằng sản phẩm trên sàn      ${lazada_shop}     ${ma_sku_hh_san}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada     ${lazada_shop}    ${ma_sku_hh_san}
    should contain    ${res.text}     "KvProductSku":""

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada           ${lazada_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     wait until keyword succeeds    3x     5s      Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${sku_sp_san}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn        lazada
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

Mapping hàng hóa trên sàn Lazada với sản phẩm KV
    [Arguments]    ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error    Xóa mapping HH Lazada bằng sản phẩm trên sàn      ${lazada_shop}     ${ma_Sku_sp_san}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada   ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword if    '${check}'=='False'    Fail    Không mapping thành công

Kiểm tra hàng đa thuộc tính trong danh sách
    [Arguments]    ${sku_sp}      ${ten_sp}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada           ${lazada_shop}       ${sku_sp}
    should be equal    ${res.json()['Data'][0]['ItemName']}        ${ten_sp}