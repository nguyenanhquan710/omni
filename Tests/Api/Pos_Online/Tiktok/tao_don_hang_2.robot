*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           tao_don_dat_hang_kw.robot

Suite Setup        Login qua API
*** Variables ***
${suite_documentation}     TIKTOK     Doc link: https://citigo.atlassian.net/wiki/spaces/KOL/pages/43080286357/Danh+s+ch+n+tr+h+ng+ho+n+ti+n
...     1. CHƯA XỬ LÝ      AWAITING_SHIPMENT = 111 = Đang giao - Đang chờ vận chuyển
...     2. ĐÃ XỬ LÝ        AWAITING_COLLECTION = 112 = Đang giao - Đang chờ lấy hàng
...     3. ĐANG GIAO       IN_TRANSIT = 121 = Đã vận chuyển - Đang vận chuyển
...     4.  ĐÃ GIAO        DELIVERED = 122 = Đã vận chuyển - Đã giao hàng
...     Complete = 130 = Đã hoàn thành và không có thông tin hủy đơn hàng (không có thông tin "cancel_reason" "cancel_user")

...     5. TRẢ HÀNG HOÀN TIỀN
...     Chờ tiến hành:  "reverse_status_value": 1, 4
...     Đang tiến hành: "reverse_status_value": 2,3,5
...     Hoàn tiền thành công:"reverse_status_value":  50;
...     Yêu cầu đã hủy: "reverse_status_value":  51;
...     Đã hoàn thành: "reverse_status_value":  100;
...     Đóng: "reverse_status_value":  99;

...     6  ĐƠN HỦY         CANCELLED = 140 = Đã hủy

*** Test Cases ***
[Tiktok] Check hủy đơn chọn lý do hủy là Hết Hàng
    [Documentation]     1. Tạo đơn hàng tiktok có trạng thái  111 đồng bộ về tab chưa xử lý     2. Click button Hủy đơn.      3. Chọn lý do hủy " Hết hàng".     4.Nhấn xác nhận
    ...    EXPECT:    Đơn trên sàn chuyển sang tab đơn hủy. Tồn trên sàn cập nhật về 0
    [Tags]     KOL-8760    tiktok    system    dev   pos-api    order
#    [Setup]     Kiểm tra hàng hóa KV đã được tạo                            kol8760TIKTOK        8760 hủy đơn Tiktok là Hết Hàng
    Lấy thông tin cấu hình thiết lập                                        tiktok
    Bật đồng bộ tồn                                                         tiktok       1
    Kiểm tra và hủy liên kết hh đối với sp trên sàn                         ${sku_tc_8760}[0]
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok                ${tiktok_shop}     ${sku_tc_8760}[0]     kol8760TIKTOK
    Thay đổi tồn của sản phẩm                                               kol8760TIKTOK
    Kiểm tra đồng bộ tồn kho trên tiktok thông qua API                      ${tiktok_shop}     ${sku_tc_8760}[0]     ${ton_moi}
    Tạo đơn đặt hàng Tiktok                                                 ${sku_tc_8760}
    Kiểm tra đơn hàng trong DS chưa xử lý                                   ${order_id}
    # đã xử lý
#    Click hủy đơn đặt hàng tiktok trên tab chưa xử lý       ${tiktok_shop}     ${tiktok_api_shop_id}    ${order_id}    seller_cancel_reason_out_of_stock
#    Kiểm tra đơn hàng trong DS Đã hủy                       ${order_id}
#    Kiểm tra đồng bộ tồn kho trên tiktok thông qua API      ${tiktok_shop}     ${sku_tc_8760}[0]     0
#    [Teardown]        Thay đổi tồn của sản phẩm             kol8760TIKTOK

[Tiktok] Check hủy đơn chọn lý do hủy Lỗi định giá
    [Documentation]     1. Tạo đơn hàng tiktok có trạng thái  111 đồng bộ về tab chưa xử lý     2. Click button Hủy đơn.      3. Chọn lý do hủy " Lỗi định giá"     4.Nhấn xác nhận
    ...    EXPECT:    Đơn trên sàn chuyển sang tab đơn hủy
    [Tags]     KOL-8762    tiktok    system    dev   pos-api    order
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_kv}     ${ten_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        tiktok
    Bật đồng bộ tồn                                                         tiktok       1
    Kiểm tra và hủy liên kết hh đối với sp trên sàn                         ${list_sku_san_pham}[0]
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok                ${tiktok_shop}     ${list_sku_san_pham}[0]     ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Kiểm tra đơn hàng trong DS chưa xử lý                                   ${order_id}
    Click hủy đơn đặt hàng tiktok trên tab chưa xử lý                       ${tiktok_shop}     ${tiktok_api_shop_id}    ${order_id}    seller_cancel_reason_wrong_price
    Kiểm tra đơn hàng trong DS Đã hủy                                       ${order_id}

[Tiktok] Tạo đơn trả hàng hoàn tiền chờ tiến hàng và thực hiện action từ chối yêu cầu đổi trả
    [Documentation]     Tạo đơn trả hàng hoàn tiền  "reverse_status_value": 1       Tại màn hình posonline tab trả hàng hoàn tiền click button từ chối
    ...    EXPECT:    Thành công : hiển thị thông báo thành công "Xác nhận Từ chối : "Xác nhận từ chối đổi trả cho đơn hàng"mã đơn hàng" thành công."
    [Tags]     KOL-11468    tiktok    system    dev   pos-api    order
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_kv}     ${ten_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        tiktok
    Bật đồng bộ tồn                                                         tiktok       1
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok                ${tiktok_shop}     ${list_sku_san_pham}[0]     ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                                    ${list_sku_san_pham}    ${tiktok_shop}          ${order_id}     order_status=112
    Call webhook tiktok                                                     ${order_id}             ${tiktok_shop}
    Kiểm tra đơn hàng tiktok trong DS đã xử lý                              ${order_id}
    Tạo đơn trả hàng hoàn tiền sàn Tiktok                                   ${order_id}             1
    Kiểm tra đơn hàng ở tab đơn hủy theo trạng thái chưa xử lý              ${reverse_order_id}     1    #Chờ tiến hành:  "reverse_status_value": 1
    Click từ chối yêu cầu đổi trả cho đơn tiktok                            ${order_id}             ${reverse_order_id}
    Kiểm tra đơn hàng ở tab đơn hủy theo trạng thái đã xử lý                ${reverse_order_id}     2    #Đang tiến hành: "reverse_status_value"

[Tiktok] Tạo đơn trả hàng hoàn tiền chờ tiến hàng và thực hiện action Chỉ hoàn tiền
    [Documentation]     Tạo đơn trả hàng hoàn tiền  "reverse_status_value": 1       Tại màn hình posonline tab trả hàng hoàn tiền click button "Chỉ hoàn tiền"
    ...    EXPECT:    hiển thị thông báo thành công "Xác nhận Chỉ hoàn tiền : "Xác nhận chỉ hoàn tiền cho đơn hàng"mã đơn hàng" thành công"
    ...    Đơn hàng hoàn tiền thành công chuyển sang trạng thái Hoàn tiền thành công:"reverse_status_value": 50
    [Tags]     KOL-11467    tiktok    system    dev   pos-api    order
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_kv}     ${ten_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        tiktok
    Bật đồng bộ tồn                                                         tiktok       1
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok                ${tiktok_shop}     ${list_sku_san_pham}[0]     ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                                    ${list_sku_san_pham}    ${tiktok_shop}       ${order_id}     order_status=112
    Call webhook tiktok                                                     ${order_id}             ${tiktok_shop}
    Kiểm tra đơn hàng tiktok trong DS đã xử lý                              ${order_id}
    Tạo đơn trả hàng hoàn tiền sàn Tiktok                                   ${order_id}                 1
    Kiểm tra đơn hàng ở tab đơn hủy theo trạng thái chưa xử lý              ${reverse_order_id}      1    # Chờ tiến hành:  "reverse_status_value": 1
    Clik đồng ý Chỉ hoàn tiền đơn Tiktok                                    ${order_id}             ${reverse_order_id}
    Kiểm tra đơn hàng ở tab đơn hủy theo trạng thái đã xử lý                ${reverse_order_id}      100    #Đã hoàn thành: "reverse_status_value":  100;

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Kiểm tra và hủy liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn tiktok          ${tiktok_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_sp_san}