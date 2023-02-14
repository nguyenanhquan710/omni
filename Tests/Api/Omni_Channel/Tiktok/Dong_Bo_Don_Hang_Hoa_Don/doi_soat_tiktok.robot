*** Settings ***
Resource    Keyword/doisoat_kw.robot
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/Pos_Online/api_tiktok.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup      Login qua API
*** Variables ***
${SUITE_DOCUMENTATION}      Tạo order -> chuyển trạng thái 130 -> Tạo phí Trả sàn /mock/order/settlements -> settlement_amount (phí trả sàn ) 1 phần, trả nhiều lần thì nhân lên nhiều cục phí
...    chú ý: cần thay unique_key (mã định danh) = các số khác nhau giữa 2 lần tạo phí
${ma_hh_kv}                 14528doisoatTT
${ten_hh_kv}                14528 đối soát tiktok jdpw jdkd
${sku_hh_san}               doisoat14s57dwyqe
@{list_sku_san}             doisoat14s57dwyqe
*** Test Cases ***
[Tiktok] Check trạng thái đơn 130 (Không có lý do hủy) + Sàn đã thanh toán
    [Tags]     KOL-14528      tiktok    dev   system   api   order
    Lấy thông tin hàng hóa sàn Tiktok                          ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok
    Kiểm tra hàng hóa KV đã được tạo                           ${ma_hh_kv}          ${ten_hh_kv}
    Xóa mapping hàng hóa tiktok                                ${tiktok_shop}       ${sku_hh_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok   ${tiktok_shop}       ${sku_hh_san}           ${ma_hh_kv}
    Tạo đơn đặt hàng tiktok                                    ${tiktok_shop}       ${list_sku_san}    payment_fee=0    flat_fee=0    settlement_amount=66000
    Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
    Cập nhật đơn đặt hàng tiktok cho testcase đối soát                               ${list_sku_san}      ${tiktok_shop}          ${order_id}         order_status=130
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
    Kiểm tra đơn hàng đã thanh toán tại màn hình đối soát                         ${ma_hd_kv}         "DiffStatus":0    "PaymentTotalFromKv":66000

[Tiktok] Check phân quyền chức năng thanh toán hóa đơn tiktok
    [Tags]     KOL-14533     tiktok    dev   system   api   order
    Kiểm tra người dùng đã được tạo                             sinhht     sinh
    Chia quyền thanh toán hóa đơn cho người dùng                sinhht     thanh_toan_hoa_don_stt=${True}
    Kiểm tra người dùng có quyền thanh toán hóa đơn             sinhht      123
    Chia quyền thanh toán hóa đơn cho người dùng                sinhht     thanh_toan_hoa_don_stt=${False}
    Kiểm tra người dùng không có quyền thanh toán hóa đơn       sinhht      123

[Tiktok] Check case thanh toán hóa đơn đã tạo phiếu thu thanh toán 1 phần
    [Tags]     KOL-14543    tiktok    dev   system   api   order
    Lấy thông tin hàng hóa sàn Tiktok                          ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok
    Kiểm tra hàng hóa KV đã được tạo                           ${ma_hh_kv}          ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok   ${tiktok_shop}      ${sku_hh_san}    ${ma_hh_kv}
    Tạo đơn đặt hàng tiktok                                    ${tiktok_shop}      ${list_sku_san}      payment_fee=5000    flat_fee=5000    settlement_amount=11000
    Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
    Cập nhật đơn đặt hàng tiktok cho testcase đối soát                               ${list_sku_san}      ${tiktok_shop}       ${order_id}     order_status=130
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
    Kiểm tra trạng và thông tin hóa đơn                              ${ma_hd_kv}       3    "PaidAmount":0     # key = 3 đơn giao thành công    PaidAmount= tiền Khách đã trả
    Click Thanh toán với đối tác giao hàng cho hóa đơn shopee     ${order_id}      12000
    Kiểm tra trạng và thông tin hóa đơn                              ${ma_hd_kv}       3     "StatusValue":"Đang xử lý"      "PaidAmount":12000
    Tạo phiếu thu khi thanh toán với đối tác sàn               ${order_id}
    Kiểm tra trạng và thông tin hóa đơn                              ${ma_hd_kv}       3     "StatusValue":"Hoàn thành"     "PaidAmount":66000

[Tiktok] Check case sàn thanh toán 1 lần
    [Tags]     KOL-14531    tiktok    dev   system   api   order
    Lấy thông tin hàng hóa sàn Tiktok                          ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok
    Kiểm tra hàng hóa KV đã được tạo                           ${ma_hh_kv}          ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok   ${tiktok_shop}      ${sku_hh_san}    ${ma_hh_kv}
    Tạo đơn đặt hàng tiktok                                    ${tiktok_shop}      ${list_sku_san}      payment_fee=5000    flat_fee=5000    settlement_amount=22000
    Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
    Cập nhật đơn đặt hàng tiktok cho testcase đối soát                               ${list_sku_san}      ${tiktok_shop}       ${order_id}     order_status=130
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
    Kiểm tra trạng và thông tin hóa đơn                              ${ma_hd_kv}       3    "PaidAmount":0     # key = 3 đơn giao thành công    PaidAmount= tiền Khách đã trả
    Kiểm tra đơn hàng tại màn hình đối soát                    ${ma_hd_kv}          "RealPaymentReturnFromChannel":22000     "SumDeliveryPrices":44000

[Tiktok] Check case sàn thanh toán nhiều lần
    [Tags]     KOL-14532    tiktok    dev   system   api   order
    Lấy thông tin hàng hóa sàn Tiktok                          ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok
    Kiểm tra hàng hóa KV đã được tạo                           ${ma_hh_kv}          ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok   ${tiktok_shop}      ${sku_hh_san}    ${ma_hh_kv}
    Tạo đơn đặt hàng tiktok                                    ${tiktok_shop}      ${list_sku_san}      payment_fee=0    flat_fee=0    settlement_amount=33000
    Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
    Cập nhật đơn đặt hàng tiktok cho testcase đối soát                              ${list_sku_san}      ${tiktok_shop}       ${order_id}     order_status=130
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
    Kiểm tra đơn hàng tại màn hình đối soát                    ${ma_hd_kv}          "RealPaymentReturnFromChannel":33000    "DiffReturnValue":-33000
    Tạo order settlements khi thanh toán hết tiền bằng nhiều lần cho đơn tiktok     ${order_id}     ${tiktok_shop}    2     0    0    0    0
    ...    0  vat=0    shipping_fee_adjustment=0   shipping_fee=0     settlement_amount=66000
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Kiểm tra đơn hàng tại màn hình đối soát                    ${ma_hd_kv}          "RealPaymentReturnFromChannel":66000     "DiffReturnValue":0

[Tiktok] Check đối soát tiktok case Sàn update trả thêm tiền để cho lệch bằng 0+ Hóa đơn đã hoàn thành trước đó
    [Tags]     KOL-14545    tiktok    dev   system   api   order
    Lấy thông tin hàng hóa sàn Tiktok                          ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok
    Kiểm tra hàng hóa KV đã được tạo                           ${ma_hh_kv}          ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok   ${tiktok_shop}      ${sku_hh_san}    ${ma_hh_kv}
    Tạo đơn đặt hàng tiktok                                    ${tiktok_shop}      ${list_sku_san}      payment_fee=1000    flat_fee=2000    settlement_amount=33000
    Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
    Cập nhật đơn đặt hàng tiktok cho testcase đối soát                              ${list_sku_san}      ${tiktok_shop}       ${order_id}     order_status=130
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
    Kiểm tra đơn hàng tại màn hình đối soát                    ${ma_hd_kv}          "RealPaymentReturnFromChannel":33000    "DiffReturnValue":0
    Click Thanh toán với đối tác giao hàng cho hóa đơn shopee     ${order_id}      66000
    Kiểm tra trạng và thông tin hóa đơn                              ${ma_hd_kv}       3     "StatusValue":"Hoàn thành"     "PaidAmount":66000
    Tạo order settlements khi thanh toán hết tiền bằng nhiều lần cho đơn tiktok     ${order_id}     ${tiktok_shop}    2     0    0    0    0
    ...    0  vat=0    shipping_fee_adjustment=0   shipping_fee=0     settlement_amount=66000
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Kiểm tra đơn hàng không ở màn hình đối soát                ${order_id}

[Tiktok] Check trạng thái đơn hiển thị ở màn hình đối soát Order status 130 không có lý do hủy + sàn chưa thanh toán
    [Tags]     KOL-14527    tiktok    dev   system   api   order
    Lấy thông tin hàng hóa sàn Tiktok                          ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok
    Kiểm tra hàng hóa KV đã được tạo                           ${ma_hh_kv}          ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok   ${tiktok_shop}       ${sku_hh_san}           ${ma_hh_kv}
    Tạo đơn đặt hàng tiktok với trạng sàn chưa thanh toán      ${tiktok_shop}        ${list_sku_san}                     # ${tiktok_shop}
    Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
    Cập nhật đơn đặt hàng tiktok cho testcase đối soát         ${list_sku_san}      ${tiktok_shop}          ${order_id}         order_status=130
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
    Kiểm tra đơn hàng chưa thanh toán tại màn hình đối soát                         ${ma_hd_kv}         "DiffStatus":2    "SumDeliveryPrices":0

[Tiktok] Check trạng thái đơn khác 122 và 130 (không có lý do hủy)
    [Tags]     KOL-14530     tiktok    dev   system   api   order
    Lấy thông tin hàng hóa sàn Tiktok                          ${sku_hh_san}
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok
    Kiểm tra hàng hóa KV đã được tạo                           ${ma_hh_kv}          ${ten_hh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok   ${tiktok_shop}       ${sku_hh_san}           ${ma_hh_kv}
    Tạo đơn đặt hàng tiktok với trạng sàn chưa thanh toán      ${tiktok_shop}        ${list_sku_san}                     # ${tiktok_shop}
    Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
    Cập nhật đơn đặt hàng tiktok cho testcase đối soát         ${list_sku_san}      ${tiktok_shop}          ${order_id}         order_status=121
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
    Kiểm tra trạng và thông tin hóa đơn                        ${ma_hd_kv}       2
    Kiểm tra đơn hàng không ở màn hình đối soát                ${order_id}