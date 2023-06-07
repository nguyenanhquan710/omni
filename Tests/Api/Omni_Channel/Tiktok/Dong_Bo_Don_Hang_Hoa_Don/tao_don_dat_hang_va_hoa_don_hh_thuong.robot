*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/Pos_Online/api_tiktok.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup  Login qua API
*** Variables ***
&{trang_thai_dh_dic}            1=Phiếu tạm  2=Đang giao hàng  3=Hoàn thành  4=Đã hủy
&{trang_thai_giao_dic}          1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công  4=Đang chuyển hoàn  5=Đã chuyển hoàn  6=Đã hủy  7=Đang lấy hàng  9=Đã lấy hàng
@{ma_sp_kv}                     ordertiktok7w8q
@{ten_sp_kv}                    Tạo đơn hàng Tiktok ordertiktok7w8q
@{ma_Sku_sp_san}                sporrdercn17279

@{ma_Sku_sp_san_2}              SP0004
@{ma_sp_kv_2}                   AUTOorderTIKTOK
@{ten_sp_kv_2}                  AUTOorderTIKTOK
@{ma_sp_kv_2_lodate}            AUTOorderlodateTIKTOK
@{ten_sp_kv_2_lodate}           AUTOorderlodateTIKTOK

${ma_sp_kv_nkd}                 ma_sp_kv_ngung_kinh_doanh
${ten_sp_kv_nkd}                sản phẩm test đơn hh ngừng kinh doanh
@{ma_sku_sp_san_nkd}            SP9555561158

*** Test Cases ***
[Tiktok] Đồng bộ đơn hàng có chứa hàng hóa ngừng kinh doanh
     [Tags]    KOL-17279    order    tiktok    api   system   dev
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv_nkd}     ${ten_sp_kv_nkd}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}      ${ma_sku_sp_san_nkd[0]}    ${ma_sp_kv_nkd}
     Ngừng kinh doanh hàng hóa                                  ${ma_sp_kv_nkd}
     Tạo đơn đặt hàng tiktok                                    ${ma_sku_sp_san_nkd}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     [Teardown]    Xoá hàng hoá KV qua API                      ${ma_sp_kv_nkd}

[Tiktok] Đồng bộ đơn hàng có chứa hàng hóa không bán trực tiếp
     [Tags]      KOL-17280    order    tiktok    api   system   dev
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv_nkd}     ${ten_sp_kv_nkd}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_sku_sp_san_nkd[0]}    ${ma_sp_kv_nkd}
     Cập nhật hàng hóa theo API                                 pro                  ${ma_sp_kv_nkd}       none  none   none      ban_truc_tiep=false
     Tạo đơn đặt hàng tiktok                                    ${ma_sku_sp_san_nkd}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     [Teardown]  Xoá hàng hoá KV qua API                        ${ma_sp_kv_nkd}

[Tiktok] Check đồng bộ đặt hàng với trạng thái UNPAID
     [Tags]    KOL-7711    tiktok   smoke   dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok với trạng thái UNPAID              ${ma_Sku_sp_san}     ${tiktok_shop}
     Kiểm tra đơn hàng chưa đồng bộ về                          ${ma_dh_kv}

[Tiktok] Check đồng bộ đặt hàng với trạng thái AWAITING_SHIPMENT = 111 = Đang giao - Đang chờ vận chuyển
     [Tags]    KOL-7712    tiktok   smoke   dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     Kiểm tra trạng thái đơn hàng                               ${ma_dh_kv}          1

[Tiktok] Check đồng bộ đặt hàng với trạng thái CANCELLED = 140 = Đã hủy
     [Tags]    KOL-7713    tiktok    dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     Cập nhật đơn đặt hàng tiktok qua API                       ${ma_sp_kv[0]}       ${tiktok_shop}       ${order_id}     order_status=140
     Kiểm tra trạng thái đơn hàng                               ${ma_dh_kv}          4

[Tiktok] Check đồng bộ hóa đơn -vận đơn với trạng thái AWAITING_COLLECTION = 112 = Đang giao - Đang chờ lấy hàng
     [Tags]    KOL-7715    tiktok   smoke   dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     Cập nhật đơn đặt hàng tiktok qua API                       ${ma_Sku_sp_san}     ${tiktok_shop}         ${order_id}     order_status=112
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
     Kiểm tra trạng thái đơn hàng                               ${ma_dh_kv}          3
     Kiểm tra trạng thái hóa đơn                                ${ma_hd_kv}          Đang xử lý             Chờ xử lý

[Tiktok] Check đồng bộ hóa đơn -vận đơn khi đơn chuyển từ trạng thái awaiting_collection sang Cancelled
     [Tags]    KOL-7716    tiktok    dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     Cập nhật đơn đặt hàng tiktok qua API                       ${ma_Sku_sp_san}     ${tiktok_shop}         ${order_id}     order_status=112
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
     Cập nhật đơn đặt hàng tiktok qua API                       ${ma_sp_kv[0]}       ${tiktok_shop}         ${order_id}     order_status=140
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Kiểm tra trạng thái đơn hàng                               ${ma_dh_kv}          3
     Chờ đến khi hóa đơn thay đổi trạng thái                    ${ma_hd_kv}          Đã hủy                 Đã hủy

[Tiktok] Check đồng bộ hóa đơn -vận đơn với trạng thái IN_TRANSIT = 121 = Đã vận chuyển - Đang vận chuyển
     [Tags]    KOL-7717    tiktok    dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     Cập nhật đơn đặt hàng tiktok qua API                       ${ma_Sku_sp_san}     ${tiktok_shop}         ${order_id}     order_status=121
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
     Kiểm tra trạng thái đơn hàng                               ${ma_dh_kv}          3
     Chờ đến khi hóa đơn thay đổi trạng thái                    ${ma_hd_kv}          Đang xử lý             Đang giao hàng

[Tiktok] Check đồng bộ hóa đơn khi đơn chuyển trạng thái từ in_transit sang cancelled
#     [Tags]    KOL-7718    tiktok    dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     Cập nhật đơn đặt hàng tiktok qua API                       ${ma_Sku_sp_san}     ${tiktok_shop}         ${order_id}     order_status=121
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}         order_status=121
     Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
     Click hủy đơn đặt hàng tiktok trên tab chưa xử lý          ${tiktok_shop}      ${tiktok_api_shop_id}    ${order_id}    seller_cancel_reason_wrong_price
#     Cập nhật đơn đặt hàng tiktok qua API với cancel reason     ${ma_sp_kv[0]}       ${tiktok_shop}         ${order_id}     order_status=140
#     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}         order_status=140
     Kiểm tra trạng thái đơn hàng                               ${ma_dh_kv}          3
     Chờ đến khi hóa đơn thay đổi trạng thái                    ${ma_hd_kv}          Đang xử lý             Đang chuyển hoàn

[Tiktok] Check đồng bộ hóa đơn -vận đơn với trạng thái DELIVERED = 122 = Đã vận chuyển - Đã giao hàng
     [Tags]    KOL-7719    tiktok    dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Cập nhật đơn đặt hàng tiktok qua API                       ${ma_Sku_sp_san}     ${tiktok_shop}         ${order_id}     order_status=122
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
     Kiểm tra trạng thái đơn hàng                               ${ma_dh_kv}          3
     Chờ đến khi hóa đơn thay đổi trạng thái                    ${ma_hd_kv}          Đang xử lý             Giao thành công

[Tiktok] Check đồng bộ đặt hàng lỗi khi không đủ tồn
     [Tags]    KOL-7729    tiktok    dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv_2[0]}     ${ten_sp_kv_2[0]}
     Thay đổi tồn của sản phẩm                                  ${ma_sp_kv_2[0]}     0
     Xóa mapping hàng hóa tiktok                                ${tiktok_shop}       ${ma_Sku_sp_san_2[0]}    ${ma_sp_kv_2[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san_2}   ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}

[Tiktok] Check đồng bộ dặt hàng lỗi
     [Tags]    KOL-7730    tiktok    dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa lodate KV đã được tạo                    ${ma_sp_kv_2_lodate[0]}     ${ten_sp_kv_2_lodate[0]}
     Xóa mapping hàng hóa tiktok                                ${tiktok_shop}       ${ma_Sku_sp_san_2[0]}    ${ma_sp_kv_2_lodate[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san_2}   ${tiktok_shop}
     Kiểm tra đơn hàng trong danh sách lỗi                      ${ma_dh_kv}

[Tiktok] Check luồng retry đơn lỗi
     [Tags]    KOL-7731    tiktok    dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv_2[0]}     ${ten_sp_kv_2[0]}
     Thay đổi tồn của sản phẩm                                  ${ma_sp_kv_2[0]}     0
     Xóa mapping hàng hóa tiktok                                ${tiktok_shop}       ${ma_Sku_sp_san_2[0]}    ${ma_sp_kv_2[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san_2}   ${tiktok_shop}
     Kiểm tra đơn hàng trong danh sách lỗi                      ${ma_dh_kv}
     Thay đổi tồn của sản phẩm                                  ${ma_sp_kv_2[0]}     10000
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san_2[0]}    ${ma_sp_kv_2[0]}
     Đồng bộ lại đơn hàng lỗi                                   ${ma_dh_kv}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}

[Tiktok] Check 1 đơn đồng bộ nhiều loại phí khác nhau
     [Tags]    KOL-9184   tiktok    dev   smoke    system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
#     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san}     ${tiktok_shop}
     Tạo đơn đặt hàng tiktok với payment info                   ${ma_Sku_sp_san}     ${tiktok_shop}     sub_total=1000   platform_discount=200   shipping_fee_seller_discount=200
     Tạo order settlements cho đơn tiktok đã tạo                ${order_id}          ${tiktok_shop}     payment_fee=100   platform_commission=100    flat_fee=100     sales_fee=100
     ...                                                        affiliate_commission=100    vat=100   shipping_fee_adjustment=100  shipping_fee=100    settlement_amount=100
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     Cập nhật đơn đặt hàng tiktok qua API                       ${ma_Sku_sp_san}     ${tiktok_shop}         ${order_id}     order_status=112
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
     Kiểm tra trạng thái đơn hàng                               ${ma_dh_kv}          3
     Kiểm tra trạng thái hóa đơn                                ${ma_hd_kv}          Đang xử lý             Chờ xử lý

[Tiktok] Check 1 đơn đồng bộ nhiều loại phí khác nhau theo cơ chế schedule
     [Tags]    tiktok    dev   smoke    system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok với payment info                   ${ma_Sku_sp_san}     ${tiktok_shop}     sub_total=1000   platform_discount=200   shipping_fee_seller_discount=200
     Tạo order settlements cho đơn tiktok đã tạo                ${order_id}          ${tiktok_shop}     payment_fee=100   platform_commission=100    flat_fee=100     sales_fee=100
     ...                                                        affiliate_commission=100    vat=100   shipping_fee_adjustment=100  shipping_fee=100    settlement_amount=100
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     Cập nhật đơn đặt hàng tiktok qua API                       ${ma_Sku_sp_san}     ${tiktok_shop}         ${order_id}     order_status=112
     Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
     Kiểm tra trạng thái đơn hàng                               ${ma_dh_kv}          3
     Kiểm tra trạng thái hóa đơn                                ${ma_hd_kv}          Đang xử lý             Chờ xử lý

[Tiktok] Check tắt xác nhận vận đơn chuyển hoàn đơn hàng đồng bộ về trạng thái đã chuyển hoàn
    [Documentation]    Trạng thái đơn (Order status 140 + Cancel_reson :" Giao gói hàng thất bại" +Cancel_user: "SYSTEM")
     [Tags]    KOL-14026    tiktok    dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt xác nhận vận đơn chuyển hoàn                       tiktok        is_confirm_Returning=${False}
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     Cập nhật đơn đặt hàng tiktok qua API                       ${ma_Sku_sp_san}     ${tiktok_shop}         ${order_id}     order_status=112
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
     Cập nhật đơn đặt hàng tiktok qua API với cancel reason     ${ma_sp_kv[0]}       ${tiktok_shop}         ${order_id}       order_status=140
     Tạo - sửa đơn trả hàng hoàn tiền tiktok                    ${order_id}          reverse_status_value=100      input_tiktok=${tiktok_shop}       reverse_type=1
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Kiểm tra trạng thái đơn hàng                               ${ma_dh_kv}          3
     Chờ đến khi hóa đơn cập nhật trạng thái                    ${ma_hd_kv}          Hoàn thành          Đã chuyển hoàn

[Tiktok] Check bật xác nhận vận đơn chuyển hoàn đơn hàng đồng bộ về trạng thái đang chuyển hoàn
    [Documentation]    Trạng thái đơn (Order status 140 + Cancel_reson :" Giao gói hàng thất bại" +Cancel_user: "SYSTEM")
     [Tags]    KOL-14025    tiktok    dev   system   api   order
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt đồng bộ đơn hàng                                   tiktok
     Lấy thông tin cấu hình thiết lập                           tiktok
     Bật/Tắt xác nhận vận đơn chuyển hoàn                       tiktok     is_confirm_Returning=${True}
     Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
     Cập nhật đơn đặt hàng tiktok qua API                       ${ma_Sku_sp_san}     ${tiktok_shop}         ${order_id}     order_status=112
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
     Cập nhật đơn đặt hàng tiktok qua API với cancel reason     ${ma_sp_kv[0]}       ${tiktok_shop}         ${order_id}       order_status=140
     Tạo - sửa đơn trả hàng hoàn tiền tiktok                    ${order_id}          reverse_status_value=100      input_tiktok=${tiktok_shop}       reverse_type=1
     Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
     Kiểm tra trạng thái đơn hàng                               ${ma_dh_kv}          3
     Chờ đến khi hóa đơn cập nhật trạng thái                    ${ma_hd_kv}          Đang xử lý            Đang chuyển hoàn

Bổ sung thêm case với đơn chuyển hoàn TTS
    [Documentation]     Chuyển trạng thái đơn hàng lần lượt sang 112 => 121 => 140 + reverse_type =1 + reverse_status_value = 100 + có thông tin reverse_order_id + có trackingnumber
    ...                 => Mong muốn : Đồng bộ trạng thái vận đơn / hóa đơn : đang xử lý / đang chuyển hoàn
    [Tags]    KOL-19032    tiktok    dev   system   api   order
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt xác nhận vận đơn chuyển hoàn                       tiktok     is_confirm_Returning=${True}
    Kiểm tra hàng hóa KV đã được tạo                           ${ma_sp_kv[0]}       ${ten_sp_kv[0]}
    Mapping hàng hóa trên sàn                                  ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
    Tạo đơn đặt hàng tiktok                                    ${ma_Sku_sp_san}     ${tiktok_shop}
    Chờ đến khi đơn hàng tạo thành công                        ${ma_dh_kv}
    Cập nhật đơn đặt hàng tiktok qua API                       ${ma_Sku_sp_san}     ${tiktok_shop}         ${order_id}     order_status=112
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Chờ đến khi hóa đơn tạo thành công                         ${ma_hd_kv}
    Cập nhật đơn đặt hàng tiktok qua API                       ${ma_sp_kv[0]}       ${tiktok_shop}         ${order_id}     order_status=121
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Chờ đến khi hóa đơn cập nhật trạng thái                    ${ma_hd_kv}          Đang xử lý             Đang giao hàng
    Cập nhật đơn đặt hàng tiktok qua API với cancel reason     ${ma_Sku_sp_san}     ${tiktok_shop}         ${order_id}     order_status=140
    Tạo - sửa đơn trả hàng hoàn tiền tiktok                    ${order_id}          reverse_status_value=100      input_tiktok=${tiktok_shop}       reverse_type=1
    Call webhook tiktok                                        ${order_id}          ${tiktok_shop}
    Kiểm tra trạng thái giao trong thông tin giao hàng         ${order_id}          5
    Chờ đến khi hóa đơn cập nhật trạng thái                    ${ma_hd_kv}          Đang xử lý            Đang chuyển hoàn
*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Tạo đơn hàng trả hàng hoàn tiền sàn Tiktok
    [Arguments]     ${order_id}    ${reverse_status_value}      ${input_tiktok}=${tiktok_shop}       ${reverse_type}=2     #    reverse_status_value đƠN Hủy về tab chưa xử lý, có hiện button đồng ý, từ chối hủy đơn trên tab đơn hủy
    ${reverse_order_id}    Tạo - sửa đơn trả hàng hoàn tiền tiktok     ${order_id}    ${reverse_status_value}      ${input_tiktok}       ${reverse_type}
    set test variable     ${reverse_order_id}    ${reverse_order_id}
    Call webhook tiktok                             ${order_id}             ${tiktok_shop}

Mapping hàng hóa trên sàn
    [Arguments]     ${input_tiktok}       ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error          Delete product mapping Tiktok thr API        ${input_tiktok}     ${ma_Sku_sp_san}    ${ma_hh_KV}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok       ${input_tiktok}     ${ma_Sku_sp_san}     ${ma_hh_KV}

Xóa mapping hàng hóa tiktok
    [Arguments]     ${input_tiktok}       ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error          Delete product mapping Tiktok thr API        ${input_tiktok}     ${ma_Sku_sp_san}    ${ma_hh_KV}

Tạo đơn đặt hàng tiktok
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}
    ${get_order_id}      Tạo đơn đặt hàng tiktok qua API        ${list_sku_san_pham}    ${input_tiktok}
    Tạo order settlements cho đơn tiktok                        ${get_order_id}         ${tiktok_shop}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}          ${get_order_id}
    set test variable   ${ma_dh_kv}          ${ma_dh_kv}
    set test variable   ${ma_hd_kv}          ${ma_hd_kv}

Tạo đơn đặt hàng tiktok với payment info
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}     ${sub_total}=1   ${platform_discount}=0   ${shipping_fee_seller_discount}=0
    ${get_order_id}     Tạo đơn đặt hàng tiktok qua API     ${list_sku_san_pham}    ${input_tiktok}    sub_total=${sub_total}   platform_discount=${platform_discount}   shipping_fee_seller_discount=${shipping_fee_seller_discount}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}                         ${get_order_id}
    set test variable   ${ma_dh_kv}                         ${ma_dh_kv}
    set test variable   ${ma_hd_kv}                         ${ma_hd_kv}
    set test variable   ${sub_total}                        ${sub_total}
    set test variable   ${platform_discount}                ${platform_discount}
    set test variable   ${shipping_fee_seller_discount}     ${shipping_fee_seller_discount}

Tạo order settlements cho đơn tiktok đã tạo
    [Arguments]    ${order_id}      ${tiktok_shop}      ${payment_fee}=100   ${platform_commission}=100    ${flat_fee}=100     ${sales_fee}=100    ${affiliate_commission}=100    ${vat}=100   ${shipping_fee_adjustment}=100  ${shipping_fee}=100    ${settlement_amount}=100
    Tạo order settlements cho đơn tiktok                ${order_id}      ${tiktok_shop}     payment_fee=${payment_fee}    platform_commission=${platform_commission}    flat_fee=${flat_fee}   sales_fee=${sales_fee}  affiliate_commission=${affiliate_commission}   vat=${vat}    shipping_fee_adjustment=${shipping_fee_adjustment}    shipping_fee=${shipping_fee}   settlement_amount=${settlement_amount}
    set test variable   ${payment_fee}                  ${payment_fee}
    set test variable   ${platform_commission}          ${platform_commission}
    set test variable   ${flat_fee}                     ${flat_fee}
    set test variable   ${sales_fee}                    ${sales_fee}
    set test variable   ${affiliate_commission}         ${affiliate_commission}
    set test variable   ${vat}                          ${vat}
    set test variable   ${shipping_fee_adjustment}      ${shipping_fee_adjustment}
    set test variable   ${shipping_fee}                 ${shipping_fee}
    set test variable   ${settlement_amount}            ${settlement_amount}

Tạo đơn đặt hàng tiktok với trạng thái UNPAID
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}
    ${get_order_id}      Tạo đơn đặt hàng tiktok qua API        ${list_sku_san_pham}    ${input_tiktok}    payment_method=UNPAID    order_status=100
    Tạo order settlements cho đơn tiktok                        ${get_order_id}         ${tiktok_shop}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}          ${get_order_id}
    set test variable   ${ma_dh_kv}          ${ma_dh_kv}
    set test variable   ${ma_hd_kv}          ${ma_hd_kv}

Cập nhật đơn hàng thành hóa đơn
    [Arguments]      ${list_sku_san_pham}      ${input_tiktok}       ${order_id}
    Cập nhật đơn đặt hàng tiktok qua API         ${list_sku_san_pham}      ${input_tiktok}      ${order_id}
    Call webhook tiktok      ${order_id}         ${input_tiktok}

Kiểm tra đơn hàng chưa đồng bộ về
    [Arguments]    ${ma_dh_kv}
    sleep    30s
    ${order_id}    run keyword and ignore error    Lấy ID đơn đặt hàng     ${ma_dh_kv}
    should contain    ${order_id}      FAIL

Chờ đến khi đơn hàng tạo thành công
    [Arguments]     ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chờ đến khi hóa đơn tạo thành công
    [Arguments]     ${ma_hd_kv}
    wait until keyword succeeds    ${retry}x    ${retry_interval}     Get invoice id       ${ma_hd_kv}

Kiểm tra trạng thái đơn hàng
    [Arguments]     ${ma_dh_kv}      ${trang_thai}
#    ${get_trang_thai}   get from dictionary     ${trang_thai_dh_dic}      ${trang_thai}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}     Assert values by status    ${ma_dh_kv}     ${trang_thai}

Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}    ${trang_thai_van_don}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra trạng thái hóa đơn    ${ma_hd_kv}     ${trang_thai}    ${trang_thai_van_don}

Chờ đến khi hóa đơn cập nhật trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}    ${trang_thai_van_don}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra trạng thái hóa đơn    ${ma_hd_kv}     ${trang_thai}    ${trang_thai_van_don}

Kiểm tra trạng thái hóa đơn
    [Arguments]    ${ma_hd_kv}     ${trang_thai}    ${trang_thai_van_don}
    ${response}    Lấy thông tin hóa đơn    ${ma_hd_kv}
    ${get_trang_thai}   get value from json      ${response.json()}     $..DeliveryDetail.Status
    ${get_trang_thai}   convert to string        ${get_trang_thai[0]}
    ${get_trang_thai}   get from dictionary      ${trang_thai_giao_dic}      ${get_trang_thai}
    should be equal as strings    ${get_trangthai}      ${trang_thai_van_don}
    should be equal as strings    ${trang_thai}         ${response.json()['StatusValue']}

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}    ${ton_moi}=100
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      pro     ${ma_sp_kv}     none     none   ${ton_moi}

Kiểm tra đơn hàng trong danh sách lỗi
    [Arguments]    ${ma_dh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách đơn hàng lỗi   ${ma_dh_kv}

Kiểm tra danh sách đơn hàng lỗi
    [Arguments]    ${ma_dh_kv}
    ${response}     Lấy danh sách đơn hàng lỗi    ${ma_dh_kv}
    should contain    ${response.text}      ${ma_dh_kv}

Cập nhật hàng hóa theo API
    [Arguments]     ${loai_hh}   ${ma_hh}  ${ma_hh_up}   ${gia_ban}      ${ton_kho}    ${branch_name}=default     ${ban_truc_tiep}=true
    Update product thr API     ${loai_hh}   ${ma_hh}  ${ma_hh_up}   ${gia_ban}      ${ton_kho}    ${branch_name}     ${ban_truc_tiep}

Kiểm tra thông tin giao hàng
    [Arguments]      ${ma_dh}     ${expect_key}    @{msg_check}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra trạng thái giao trong thông tin giao hàng    ${ma_dh}     ${expect_key}     @{msg_check}