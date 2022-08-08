*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup        Login qua API

*** Variables ***
${ma_sp_kv_mapping_hang_hoa}           SP00909887670
###########2048##
${sku_sp_san_2048}                     shopee10003l1
${sku_sp_san_A1}                       shopee10006l2
${sku_sp_san_A2}                       shopee10008l2
${sku_sp_san_A3}                       shopee10009l2
${ten_sp_B_tren_KV_2}                  Auto mapping hh 1 vs n shoppe case 235
${ma_sp_B_tren_KV_2}                   automaphhcase1vsNSKU1234

*** Test Cases ***
[Shopee] Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]    KOL-1622   shopee    smoke    live   dev   quick   api   mapping
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                     ${ma_sp_kv_mapping_hang_hoa}         ${ma_sp_kv_mapping_hang_hoa}
    Lấy thông tin cấu hình thiết lập                                shopee
    Tùy chỉnh đồng bộ mapping hàng hóa                              Shopee              auto_mapping_product=${False}
    Xóa mapping hàng hóa
    Tùy chỉnh đồng bộ mapping hàng hóa                              Shopee              auto_mapping_product=${True}
    Kiểm tra hàng hóa đã đồng bộ qua API                            ${ma_sp_kv_mapping_hang_hoa}

[Shopee] Xoá hàng hoá KV có liên kết với sàn TMĐT
    [Tags]    KOL-2048     shopee   system    live    dev    quick   api    mapping
    [Setup]    Kiểm tra hàng hóa KV đã được tạo          auto2048APISHOPEE     HH KV Shopee 2048 Xóa hh KV có lk sàn
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                                        ${sku_sp_san_2048}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee                                ${sku_sp_san_2048}    auto2048APISHOPEE
    delete product thr api                                                                  auto2048APISHOPEE
    Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết                  ${sku_sp_san_2048}     auto2048APISHOPEE
    [Teardown]     run keyword and ignore error    delete product thr api                   auto2048APISHOPEE

[Shopee] Thêm hàng hoá trên popup Danh sách hàng liên kết
    [Tags]       KOL-2050       shopee   system    live    dev    quick   api    mapping
    [Setup]    run keyword and ignore error             Delete product thr API              AT2050themHH02shopee
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                                        SP9555559057
    Tạo hàng hoá KV trên trang Danh mục qua API                                             AT2050themHH02shopee      HH KV shopee 2050 thêm HH trên pp DSLK    auto_test   66000    50000    9000
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee                                SP9555559057         AT2050themHH02shopee
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                          SP9555559057         AT2050themHH02shopee

[Shopee] Liên kết sản phẩm Y tới sản phẩm X đã có liên kết hh với KV
    [Documentation]    Sản phẩm X (trên sàn) đã có kết nối với 1 sản phẩm Z (trên KV)
                    ...      Kết nối thêm sản phẩm Y (trên KV) tới sản phẩm X (trên sàn)
                    ...     EXPECT: Kết nối được sản phẩm X -> Y, sản phẩm X có 2 kết nối với sản phẩm KV

#    [Tags]       KOL-2051       shopee   system    live    dev    quick   api    mapping
    Kiểm tra hàng hóa KV đã được tạo                                    AT20511vsNshopee     HH KV Shopee 2051 LK 1 vs N 4784 lần 1
    Kiểm tra hàng hóa KV đã được tạo                                    AT20511vsNlan2222     HH KV Shopee 2051 LK 1 vs N 4784 AT20511vsNlan2222
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee            SP9555561119         AT20511vsNshopee
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee            SP9555561119         AT20511vsNlan2222
    Check liên kết 1 - N giữa SP sàn và KV                              SP9555561119        AT20511vsNlan2222       AT20511vsNshopee

[Shopee] Xoá hàng hoá trên KV có liên kết 1 - N với hàng hoá trên sàn
    [Documentation]    1: 1: Hàng A trên KV liên kết với 10 hàng trên sàn           2: Xóa hàng A trên KV
                ...     Do TC auto có hạn chỉ check liên kết 1 -3
                ...    1: Tự động ngắt kết nối giữa hàng A với tất cả các hàng trên sàn
    [Tags]    omni    KOL-2053     shopee    live   dev   api    system    mapping
    Tạo sản phẩm trên KV để xoá hàng hoá qua API
    Lấy thông tin cấu hình thiết lập                                            shopee
    Tùy chỉnh đồng bộ mapping hàng hóa                                          Shopee              auto_mapping_product=${False}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            ${sku_sp_san_A1}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            ${sku_sp_san_A2}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                            ${sku_sp_san_A3}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee                    ${sku_sp_san_A1}        sp1vsnAutoShopee
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee                    ${sku_sp_san_A2}        sp1vsnAutoShopee
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee                    ${sku_sp_san_A3}        sp1vsnAutoShopee
    Xoá hàng hoá KV qua API                                                     sp1vsnAutoShopee
    Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết      ${sku_sp_san_A1}        sp1vsnAutoShopee
    Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết      ${sku_sp_san_A2}        sp1vsnAutoShopee
    Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết      ${sku_sp_san_A3}        sp1vsnAutoShopee

[Shopee] Liên kết 3 sản phẩm có SKU trùng với mã hàng KV
    [Documentation]    1: 1: Tắt tự động mapping nếu trùng SKU, Trong ds hàng liên kết có 3 sp có SKU trùng với mã hàng trên KV
                ...
                ...    Expect: 1: 1: Hệ thống không tự động mapping những sản phẩm trên sàn có SKU trùng mã hàng trên KV .
    [Tags]    omni    KOL-2052   shopee    live   dev   api    system    mapping
    [Setup]     run keyword and ignore error     Delete product thr API      shopee1vsnSKU1234
    Lấy thông tin cấu hình thiết lập                                            shopee
    Tùy chỉnh đồng bộ mapping hàng hóa                                          Shopee              auto_mapping_product=${False}
    Tạo hàng hoá KV trên trang Danh mục qua API                                 shopee1vsnSKU1234    sản phẩm test trùng sku    auto_test   66000    50000    9000
    Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết      shopee1vsnSKU1234       shopee1vsnSKU1234
    Lấy thông tin cấu hình thiết lập                                            shopee
    Tùy chỉnh đồng bộ mapping hàng hóa                                          Shopee              auto_mapping_product=${True}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết              shopee1vsnSKU1234       shopee1vsnSKU1234
    Xoá hàng hoá KV qua API                                                     shopee1vsnSKU1234

*** Keywords ***
Check liên kết 1 - N giữa SP sàn và KV
    [Arguments]     ${sku_sp_san}    @{list_check}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}        ${sku_sp_san}
    FOR    ${i}    IN    @{list_check}
        should contain              ${resp.text}         KvProductSku":"${i}"
    END

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra hh KV đã bị xóa với hàng trên sàn tại danh sách hàng liên kết
    [Arguments]    ${ma_sku_hh_san}    ${ma_hh_kv}
    ${res}    API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${ma_sku_hh_san}
    should not contain    ${res.text}     "KvProductSku":"${ma_hh_kv}"
    should contain    ${res.text}     "KvProductSku":""

Kiểm tra hàng hóa KV đã được tạo
    [Arguments]     ${ma_hh}    ${ten_hh}
    ${get_pr_id_1}    Get product ID    ${ma_hh}
    run keyword if    '${get_pr_id_1}'=='0'    Tạo hàng hoá KV trên trang Danh mục qua API     ${ma_hh}     ${ten_hh}    auto_test   66000    50000    9000
    set test variable      ${ma_hh}         ${ma_hh}
    set test variable      ${ten_hh}        ${ten_hh}
    set test variable      ${gia_ban}       66000

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH shopee bằng sản phẩm trên sàn     ${shopee_shop}    ${sku_sp_san}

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

Tạo sản phẩm trên KV để xoá hàng hoá qua API
    run keyword and ignore error       Xoá hàng hoá KV qua API      sp1vsnAutoShopee
    Tạo hàng hoá KV trên trang Danh mục qua API     sp1vsnAutoShopee    Shopee sản phẩm này để xoá    auto_test    20000          10000           999
    set test variable     ${ten_sp_KV_cho_tc_xoa_hh}            Shopee sản phẩm này để xoá
    set test variable     ${ma_hang_sp_KV_cho_tc_xoa_hh}        sp1vsnAutoShopee

