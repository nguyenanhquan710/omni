*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup        Login qua API

*** Variables ***
${ma_sp_kv}           TIKIMAP3
########TC-2055######
${sku_sp_san_2055}           667567
${ma_hh_kv_2055}             hhmapingTIKI010145
${ten_hh_Kv_2055}            HH Auto mapping api 011
#########2054 sử dụng lại đc của 2055
*** Test Cases ***
[Tiki] Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]    KOL-1633   tiki   smoke    live    dev    quick   api    mapping
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                     ${ma_sp_kv}         ${ma_sp_kv}
    Lấy thông tin cấu hình thiết lập                                tiki
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiki              auto_mapping_product=${False}
    Xóa liên kết mapping hàng hóa                                   ${ma_sp_kv}
    Tùy chỉnh đồng bộ mapping hàng hóa                              tiki              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã mapping qua API                            ${ma_sp_kv}

[Tiki] Mapping hàng hóa không trùng SKU tại tab liên kết kênh bán
    [Tags]     KOL-2055     tiki   system    live    dev    quick   api    mapping
    [Setup]     Kiểm tra HH KV đã được tạo                              ${ma_hh_kv_2055}        ${ten_hh_Kv_2055}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                    ${sku_sp_san_2055}
    API Mapping hàng hóa tại tab liên kết kênh bán Tiki                      ${ma_hh_kv_2055}        ${sku_sp_san_2055}
    API GET thông tin hàng hóa trên sàn Tiki              ${tiki_shop}            ${sku_sp_san_2055}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết      ${sku_sp_san_2055}      ${ma_hh_kv_2055}
    [Teardown]     Xóa mapping HH Tiki bằng sản phẩm trên sàn           ${tiki_shop}            ${sku_sp_san_2055}

[tiki] Xoá hàng hoá KV có liên kết với sàn TMĐT
    [Tags]     KOL-2041     tiki   system    live    dev    quick   api    mapping
    [Setup]    Kiểm tra HH KV đã được tạo                    auto2041APITIKI     HH KV tIKI 2041 Xóa hh KV có lk sàn
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                    ${sku_sp_san_2055}
    API Mapping hàng hóa tại tab liên kết kênh bán Tiki      auto2041APITIKI    ${sku_sp_san_2055}
    delete product thr api                                   auto2041APITIKI
    Kiểm tra chưa có liên kết hh đối với sp trên sàn            ${sku_sp_san_2055}

[Tiki] Thêm hàng hoá trên popup Danh sách hàng liên kết
    [Tags]       KOL-2054       tiki   system    live    dev    quick   api    mapping
    [Setup]    run keyword and ignore error             Delete product thr API              AT2054themHH334TIKI
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                                        TMDT02
    Tạo hàng hoá KV trên trang Danh mục qua API                         AT2054themHH334TIKI      HH KV TIKI 2054 thêm HH trên pp DSLK    auto_test   66000    50000    9000
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki            TMDT02         AT2054themHH334TIKI
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết      TMDT02         AT2054themHH334TIKI
    [Teardown]     run keyword and ignore error             Delete product thr API              AT2054themHH334TIKI

*** Keywords ***
Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Tiki            ${tiki_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Tiki            ${tiki_shop}        ${sku_sp_san}
    log    ${resp}
    ${check}    run keyword and return status      should contain            ${resp.text}        "KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH Tiki bằng sản phẩm trên sàn     ${tiki_shop}    ${sku_sp_san}

Kiểm tra HH KV đã được tạo
    [Arguments]     ${ma_hh}    ${ten_hh}
    ${get_pr_id_1}    Get product ID    ${ma_hh}
    run keyword if    '${get_pr_id_1}'=='0'    Tạo hàng hoá KV trên trang Danh mục qua API     ${ma_hh}     ${ten_hh}    auto_test   66000    50000    9000
    set test variable      ${ma_hh}         ${ma_hh}
    set test variable      ${ten_hh}        ${ten_hh}
    set test variable      ${gia_ban}       66000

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