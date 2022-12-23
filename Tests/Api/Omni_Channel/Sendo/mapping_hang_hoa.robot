*** Settings ***
Resource    ../../../../Api/import.robot
Resource    ../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup         Login qua API
*** Variables ***
*** Test Cases ***
[Sendo] Tự động mapping hàng hóa khi trùng SKU
    [Tags]     mapping   KOL-1630   sendo    smoke     live    dev    api
    [Setup]     Kiểm tra hàng hóa KV đã được tạo                                SKU10030                HH KV Sendo 1630 hh mapping trùng sku
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            SKU10030
    Lấy thông tin cấu hình thiết lập                                            sendo
    Tùy chỉnh đồng bộ mapping hàng hóa                                          sendo              auto_mapping_product=${True}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết              SKU10030     SKU10030

[Sendo] Xoá hàng hoá KV có liên kết với sàn TMĐT
    [Tags]     KOL-2045  sendo    system    live    dev   api    mapping
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                                 auto2046APIsendo478                HH KV Sendo 2045 Xóa hh KV có lk sàn
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            SD0508005
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                     SD0508005                         auto2046APIsendo478
    delete product thr api                                                      auto2046APIsendo478
    Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết      SD0508005         auto2046APIsendo478

[Sendo] Mapping hàng hoá không trùng SKU tại tab liên kết kênh bán
    [Tags]     KOL-2046  sendo    system    live    dev   api    mapping
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            SD0508005
    Kiểm tra hàng hóa KV đã được tạo                                            auto2046APIsendo478          HH KV Sendo 2046 lkhh khac SKU
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                     SD0508005                   auto2046APIsendo478
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết              SD0508005                   auto2046APIsendo478

[Sendo] Thêm hàng hoá trên popup Danh sách hàng liên kết
    [Tags]     KOL-2047  sendo    system    live    dev   api    mapping
    [Setup]    run keyword and ignore error             Delete product thr API              AT2047themHH02
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            5907609330789
    Tạo hàng hoá KV trên trang Danh mục qua API                                 AT2047themHH02      HH KV AT2047themHH02 SENDO Kiểm tra thêm HH trên pp    auto_test   66000    50000    9000
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Sendo                     5907609330789           AT2047themHH02
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết              5907609330789           AT2047themHH02
    [Teardown]     run keywords    run keyword and ignore error                                Delete product thr API              AT2047themHH02
                   ...      AND      run keyword and ignore error    Delete product mapping Sendo thr API     ${sendo_shop}    5907609330789
*** Keywords ***
Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Sendo          ${sendo_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Delete product mapping Sendo thr API     ${sendo_shop}    ${sku_sp_san}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    FOR     ${i}    IN RANGE     ${retry}
        ${resp}    API GET thông tin hàng hóa trên sàn Sendo            ${sendo_shop}        ${sku_sp_san}
        ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
        EXIT FOR LOOP IF     ${check}
        run keyword if     '${check}'=='False'    sleep     ${retry_interval}
        run keyword if     '${i}'=='3'    fail     Không mapping hàng hóa sau ${retry}x ${retry_interval} giây
    END

Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết
    [Arguments]    ${ma_sku_hh_san}    ${ma_hh_kv}
    ${res}    API GET thông tin hàng hóa trên sàn Sendo     ${sendo_shop}    ${ma_sku_hh_san}
    should not contain    ${res.text}     "KvProductSku":"${ma_hh_kv}"
    ${check}    run keyword and return status     should not contain     ${res.text}     "KvProductSku":"${ma_hh_kv}{DEL
    run keyword if     '${check}'=='False'    Delete product mapping Sendo thr API     ${sendo_shop}    ${ma_sku_hh_san}
    ${res}    API GET thông tin hàng hóa trên sàn Sendo     ${sendo_shop}    ${ma_sku_hh_san}
    should contain    ${res.text}     "KvProductSku":""

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   ${identity_id}    Get Sendo channel id and identitykey id thr API         ${sendo_shop}
    set suite variable    ${channel_id}     ${channel_id}