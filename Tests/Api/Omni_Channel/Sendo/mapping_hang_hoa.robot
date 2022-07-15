*** Settings ***
Resource    ../../../../Api/import.robot
Resource    ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API
*** Variables ***
*** Test Cases ***
[Sendo] Xoá hàng hoá KV có liên kết với sàn TMĐT
    [Tags]     KOL-2045  sendo    system    live    dev    quick   api    mapping
    [Setup]    Kiểm tra HH KV đã được tạo                               auto2045APIsendo                HH KV Sendo 2045 Xóa hh KV có lk sàn
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                    SD0508005
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo             SD0508005                         auto2045APIsendo
    delete product thr api                                              auto2045APIsendo
    Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết              SD0508005         auto2045APIsendo

[Sendo] Mapping hàng hoá không trùng SKU tại tab liên kết kênh bán
    [Tags]     KOL-2046  sendo    system    live    dev    quick   api    mapping
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                SD0508005
    Kiểm tra HH KV đã được tạo                                      auto2046APIsendo478          HH KV Sendo 2046 lkhh khac SKU
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo         SD0508005                   auto2046APIsendo
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                            SD0508005                   auto2046APIsendo

[Sendo] Thêm hàng hoá trên popup Danh sách hàng liên kết
    [Tags]     KOL-2047  sendo    system    live    dev    quick   api    mapping
    [Setup]    run keyword and ignore error             Delete product thr API              AT2047themHH02
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                                        SD0191104
    Tạo hàng hoá KV trên trang Danh mục qua API                         AT2047themHH02      HH KV AT2047themHH02 SENDO Kiểm tra thêm HH trên pp    auto_test   66000    50000    9000
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo             SD0191104           AT2047themHH02
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết      SD0191104           AT2047themHH02
    [Teardown]      run keyword and ignore error             Delete product thr API              AT2047themHH02
*** Keywords ***
Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Sendo          ${sendo_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH sendo bằng sản phẩm trên sàn     ${sendo_shop}    ${sku_sp_san}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Sendo            ${sendo_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết
    [Arguments]    ${ma_sku_hh_san}    ${ma_hh_kv}
    ${res}    API GET thông tin hàng hóa trên sàn Sendo     ${sendo_shop}    ${ma_sku_hh_san}
    should not contain    ${res.text}     "KvProductSku":"${ma_hh_kv}"
    should contain    ${res.text}     "KvProductSku":""

Kiểm tra HH KV đã được tạo
    [Arguments]     ${ma_hh}    ${ten_hh}
    ${get_pr_id_1}    Get product ID    ${ma_hh}
    run keyword if    '${get_pr_id_1}'=='0'    Tạo hàng hoá KV trên trang Danh mục qua API     ${ma_hh}     ${ten_hh}    auto_test   66000    50000    9000
    set test variable      ${ma_hh}         ${ma_hh}
    set test variable      ${ten_hh}        ${ten_hh}
    set test variable      ${gia_ban}       66000

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   ${identity_id}    Get shopee channel id and identitykey id thr API      ${sendo_shop}
    set suite variable    ${channel_id}     ${channel_id}