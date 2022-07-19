*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Variables ***
&{trang_thai_dic}  1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công
@{sku_san_pham}                                MSNY1
@{ma_hang_tren_kv}                             taoDonHangShopee147
@{so_luong_san_pham}                           1
@{gia_ban_san_pham}                            100000
@{item_id}                                     100013117

*** Test Cases ***
[Shopee] Tạo hóa đơn cho hàng hóa thường có trạng thái COMPLETED - LOGISTICS_DELIVERY_DONE
    [Tags]    KOL-1647   shopee   smoke   dev   system   api   order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật đồng đơn hàng                                               shopee
    Mapping hàng hóa trên sàn                                       ${item_id[0]}  ${ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}   ${sku_san_pham}   ${so_luong_san_pham}   ${gia_ban_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái hóa đơn                                       ${shopee_shop}   ${ma_dh}       READY_TO_SHIP       LOGISTICS_REQUEST_CREATED
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Chờ xử lý
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}       SHIPPED             LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Đang giao hàng
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}       TO_CONFIRM_RECEIVE  LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Đang giao hàng
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}       COMPLETED           LOGISTICS_DELIVERY_DONE
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Giao thành công

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   ${identity_id}    Get shopee channel id and identitykey id thr API      ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_shopee}      ${shopee_product_sku}   ${kv_product_sku}
    Run keyword and ignore error    Delete product mapping shopee thr API            ${shopee_shop}   ${shopee_product_sku}
    Mapping product with shopee thr API              ${shopee_shop}   ${shopee_product_sku}  ${kv_product_sku}

Tạo đơn đặt hàng trên sàn shopee
    [Arguments]    ${input_shop_shopee}     ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     ${giam_gia}=0
    ${info}    create order Shopee     ${input_shop_shopee}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${giam_gia}
    ${get_ma_dh_shopee}     get from dictionary    ${info}     ma_dh_shopee
    ${item_id}              get from dictionary    ${info}     item_id
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${ma_dh_kv}   Catenate    DHSPE_${get_ma_dh_shopee}
    ${ma_kh}      Catenate    KHSPE${get_ma_dh_shopee} - ${ten_kh}
    ${ma_hd}      catenate    HDSPE_${get_ma_dh_shopee}
    set test variable   ${ma_dh}        ${get_ma_dh_shopee}
    set test variable   ${ma_dh_kv}     ${ma_dh_kv}
    set test variable   ${ma_hd}        ${ma_hd}
    set test variable   ${get_item_id}  ${item_id}
    set test variable   ${ma_kh}        ${ma_kh}
    set test variable   ${ten_kh}       ${ten_kh}
    set test variable   ${dien_thoai}   ${dien_thoai}
    set test variable   ${dia_chi}      ${dia_chi}
    set test variable   ${phuong_xa}    ${phuong_xa}
    log to console     Check mã đơn hàng ${ma_dh_kv}
    Call shopee webhook create order    ${get_ma_dh_shopee}    READY_TO_SHIP

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chuyển trạng thái hóa đơn
    [Arguments]    ${shopee_shop}  ${input_ma_dh}  ${input_order_status}    ${logistics_status}
    Update order status Shopee thr API              ${shopee_shop}   ${input_ma_dh}    ${input_order_status}   ${logistics_status}

Thay đổi trạng thái hóa đơn
    [Arguments]     ${shopee_shop}  ${input_ma_dh}  ${input_order_status}  ${logistics_status}
    Update logistics status Shopee thr API          ${input_ma_dh}    ${input_order_status}  ${logistics_status}

Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra trạng thái hóa đơn    ${ma_hd_kv}     ${trang_thai}

Kiểm tra trạng thái hóa đơn
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    ${response}    Lấy thông tin hóa đơn    ${ma_hd_kv}
    ${get_trang_thai}   get value from json      ${response.json()}     $..DeliveryDetail.Status
    ${get_trang_thai}   convert to string    ${get_trang_thai[0]}
    ${get_trang_thai}   get from dictionary      ${trang_thai_dic}      ${get_trang_thai}
    should be equal as strings    ${get_trangthai}     ${trang_thai}