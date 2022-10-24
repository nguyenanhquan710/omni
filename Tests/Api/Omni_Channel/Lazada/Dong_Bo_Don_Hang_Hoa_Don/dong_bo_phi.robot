*** Settings ***
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    tao_hoa_don_hh_thuong_kw.robot
Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}

*** Variables ***
&{trang_thai_dic}                            1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công    4=Đang chuyển hoàn    5=Đã chuyển hoàn
@{ten_san_pham_tren_san}                     Xịt khoáng
@{ma_SKU_san_pham_tren_san}                  nhung00
@{list_ma_hang_tren_kv}                      12771feeLZD
@{list_ten_san_pham_tren_kv}                 Kiểm tra tạo phí lzd 1277xFeeLZD
@{list_so_luong_san_pham}                    1
@{list_don_gia_san_pham}                     89000
${voucher_seller}                            1000

*** Test Cases ***
[Lazada] Kiểm tra luồng đơn mới + hóa đơn mới đối với các fee_type trong danh sách ignore
    [Tags]     KOL-12771    lazada    system     dev   api    order
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_san_pham_tren_san[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san[0]}          ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn Lazada có VoucherSeller               ${ma_SKU_san_pham_tren_san}             pending                             ${VoucherSeller}
    Post webhook Lazada                                             ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san}             ${list_don_gia_san_pham}            ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Tạo phí cho đơn hàng                                            ${ma_dh}
    Post webhook Lazada                                             ${ma_dh_kv}
    Kiểm tra thông tin giảm giá hàng hóa trên đơn hàng              ${ma_dh}                                ${voucher_seller}
    Kiểm tra không đồng bộ các phí về phí trả DTGH                  ${ma_dh}

Kiểm tra đồng bộ đơn lỗi + hóa đơn đối với các fee_type trong danh sách ignore
    [Tags]     KOL-12772    lazada    system     dev   api    order
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}      ${ma_SKU_san_pham_tren_san[0]}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                ${ma_SKU_san_pham_tren_san}[0]
    Tạo đơn đặt hàng trên sàn Lazada có VoucherSeller               ${ma_SKU_san_pham_tren_san}             pending                             ${voucher_seller}
    Kiểm tra đơn hàng trong danh sách lỗi                           ${ma_dh_kv}
    Tạo phí cho đơn hàng                                            ${ma_dh}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san[0]}  ${list_ma_hang_tren_kv[0]}
    Post webhook Lazada                                             ${ma_dh_kv}
    Đồng bộ lại đơn hàng lỗi                                        ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Kiểm tra thông tin giảm giá hàng hóa trên đơn hàng đồng bộ lỗi  ${ma_dh}                                ${voucher_seller}
    Kiểm tra không đồng bộ các phí về phí trả DTGH                  ${ma_dh}

Kiểm tra đơn vừa có VoucherSeller, vừa có fee_type trong danh sách ignore
    [Tags]     KOL-12775    lazada    system     dev   api    order
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_san_pham_tren_san[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san[0]}          ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn Lazada có VoucherSeller               ${ma_SKU_san_pham_tren_san}             pending                             ${voucher_seller}
    Post webhook Lazada                                             ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san}             ${list_don_gia_san_pham}            ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Tạo phí cho đơn hàng                                            ${ma_dh}
    Post webhook Lazada                                             ${ma_dh_kv}
    Kiểm tra thông tin giảm giá hàng hóa trên đơn hàng              ${ma_dh}                                ${voucher_seller}
    Kiểm tra không đồng bộ các phí về phí trả DTGH                  ${ma_dh}

Kiểm tra luồng đơn mới + hóa đơn mới đối với các fee_type trong danh sách đồng bộ về Phí
    [Tags]     KOL-12781    lazada    system     dev   api    order
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_san_pham_tren_san[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san[0]}          ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn Lazada có VoucherSeller               ${ma_SKU_san_pham_tren_san}             pending                             ${voucher_seller}
    Post webhook Lazada                                             ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Tạo phí cho đơn hàng với fee_type trong danh sách đồng bộ phí   ${ma_dh}
    Post webhook Lazada                                             ${ma_dh_kv}
    Kiểm tra thông tin giảm giá hàng hóa trên đơn hàng              ${ma_dh}                                ${voucher_seller}
    Chờ đến khi đơn hàng đồng bộ phí                                ${ma_dh}                                ${phi_tra_DTGH}

Kiểm tra luồng đơn mới + hóa đơn mới đối với các fee_type trong danh sách đồng bộ về Phí và ds ignore
    [Tags]     KOL-12790    lazada    system     dev   api    order
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_san_pham_tren_san[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san[0]}          ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn Lazada có VoucherSeller               ${ma_SKU_san_pham_tren_san}             pending                             ${voucher_seller}
    Post webhook Lazada                                             ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Tạo phí cho đơn hàng với các fee_type trong danh sách đồng bộ về phí và ds ignore                       ${ma_dh}
    Post webhook Lazada                                             ${ma_dh_kv}
    Kiểm tra thông tin giảm giá hàng hóa trên đơn hàng              ${ma_dh}                                ${voucher_seller}
    Chờ đến khi đơn hàng đồng bộ phí                                ${ma_dh}                                ${phi_tra_DTGH}

*** Keywords ***
Tạo phí cho đơn hàng
    [Arguments]     ${ma_hd_kv}
    &{dict_1}    create dictionary     13=-13   14=-14    286=-286    513=-513     209=-209    118=-118    210=-210    121=-121
    Tạo phí Lazada    ${ma_hd_kv}    &{dict_1}

Tạo phí cho đơn hàng với fee_type trong danh sách đồng bộ phí
    [Arguments]     ${ma_hd_kv}
    &{dict_1}    create dictionary     59=-59    21=-21    1040=-1040    239=-239
    ${phi_tra_DTGH}   evaluate       59+21+1040+239
    set test variable    ${phi_tra_DTGH}    ${phi_tra_DTGH}
    Tạo phí Lazada    ${ma_hd_kv}    &{dict_1}

Tạo phí cho đơn hàng với các fee_type trong danh sách đồng bộ về phí và ds ignore
    [Arguments]     ${ma_hd_kv}
    &{dict_1}    create dictionary    13=-13   14=-14    286=-286    513=-513     209=-209    118=-118    210=-210    121=-121   59=-59    21=-21    1040=-1040    239=-239
    ${phi_tra_DTGH}   evaluate       59+21+1040+239
    set test variable    ${phi_tra_DTGH}    ${phi_tra_DTGH}
    Tạo phí Lazada    ${ma_hd_kv}    &{dict_1}

Kiểm tra thông tin giảm giá hàng hóa trên đơn hàng
    [Arguments]    ${ma_dh}     ${gia_giam}
    ${resp}    Lấy thông tin đơn đặt hàng    ${ma_dh}
    ${discount}     get value from json    ${resp.json()}       $..Discount
    ${discount}     set variable    ${discount}[0]
    ${discount}     convert to string       ${discount}
    should contain        ${discount}       ${gia_giam}

Kiểm tra thông tin giảm giá hàng hóa trên đơn hàng đồng bộ lỗi
    [Arguments]    ${ma_dh}     ${gia_giam}
    ${resp}    Lấy thông tin đơn đặt hàng    ${ma_dh}
    ${discount}     get value from json    ${resp.json()}       $..Discount
    ${discount}     set variable    ${discount}[1]
    ${discount}     convert to string       ${discount}
    should contain        ${discount}       ${gia_giam}

Kiểm tra không đồng bộ các phí về phí trả DTGH
    [Arguments]    ${ma_dh}
    sleep    30s
    ${resp}    Lấy thông tin đơn đặt hàng    ${ma_dh}
    ${Partner_invoiced}     get value from json    ${resp.json()}       $..PartnerDelivery.TotalInvoiced
    ${Partner_invoiced}     set variable    ${Partner_invoiced}[0]
    ${Partner_invoiced}     convert to string    ${Partner_invoiced}
    should be equal as strings    ${Partner_invoiced}      0

Kiểm tra đồng bộ phí về phí trả DTGH
    [Arguments]    ${ma_dh}         ${phi_tra_DTGH}
    ${resp}    Lấy thông tin đơn đặt hàng    ${ma_dh}
    ${Partner_invoiced}     get value from json    ${resp.json()}       $.InvoiceDeliveries..TotalPrice
    ${Partner_invoiced}     set variable    ${Partner_invoiced}[0]
    ${Partner_invoiced}     convert to string    ${Partner_invoiced}
    should be equal as numbers    ${Partner_invoiced}      ${phi_tra_DTGH}

Chờ đến khi đơn hàng đồng bộ phí
    [Arguments]    ${ma_dh}         ${phi_tra_DTGH}
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra đồng bộ phí về phí trả DTGH    ${ma_dh}         ${phi_tra_DTGH}
    run keyword if    '${check}'=='False'    Fail    Không đồng bộ phí trả DTGH thành công