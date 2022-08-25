*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup  Login qua API
*** Variables ***
@{ma_sp_kv}           AUTOinventoryCaseTIKTOK
@{ten_sp_kv}          AUTOinventoryCaseTIKTOK
@{ma_Sku_sp_san}      AUTOinventoryCase

*** Test Cases ***
[Tiktok] Check đồng bộ đặt hàng với trạng thái AWAITING_SHIPMENT = 111 = Đang giao - Đang chờ vận chuyển
     [Tags]  KOL-7712  tikotk   smoke   dev   system   api   order
     Lấy thông tin cấu hình thiết lập          tiktok
     Bật/Tắt đồng bộ đơn hàng                  tiktok
     Kiểm tra hàng hóa KV đã được tạo          ${ma_sp_kv[0]}          ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok                   ${ma_Sku_sp_san}     ${tiktok_shop}
     Chờ đến khi đơn hàng tạo thành công       ${ma_dh_kv}

[Tiktok] Check đồng bộ hóa đơn -vận đơn với trạng thái AWAITING_COLLECTION = 112 = Đang giao - Đang chờ lấy hàng
     [Tags]  KOL-7715  tikotk   smoke   dev   system   api   order
     Lấy thông tin cấu hình thiết lập          tiktok
     Bật/Tắt đồng bộ đơn hàng                  tiktok
     Kiểm tra hàng hóa KV đã được tạo          ${ma_sp_kv[0]}          ${ten_sp_kv[0]}
     Mapping hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san[0]}    ${ma_sp_kv[0]}
     Tạo đơn đặt hàng tiktok                   ${ma_Sku_sp_san}     ${tiktok_shop}
     Cập nhật đơn hàng thành hóa đơn           ${ma_Sku_sp_san}     ${tiktok_shop}         ${get_order_id}
     Chờ đến khi hóa đơn tạo thành công        ${ma_hd_kv}
*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]     ${input_tiktok}       ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error          Delete product mapping Tiktok thr API        ${input_tiktok}     ${ma_Sku_sp_san}    ${ma_hh_KV}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok       ${input_tiktok}     ${ma_Sku_sp_san}     ${ma_hh_KV}

Tạo đơn đặt hàng tiktok
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}
    ${get_order_id}           Tạo đơn đặt hàng tiktok qua API       ${list_sku_san_pham}      ${input_tiktok}
    Call webhook tiktok       ${get_order_id}          ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${get_order_id}      ${get_order_id}
    set test variable   ${ma_dh_kv}          ${ma_dh_kv}
    set test variable   ${ma_hd_kv}          ${ma_hd_kv}

Cập nhật đơn hàng thành hóa đơn
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}       ${order_id}
    Cập nhật đơn đặt hàng tiktok qua API         ${list_sku_san_pham}      ${input_tiktok}      ${order_id}
    Call webhook tiktok      ${order_id}         ${input_tiktok}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chờ đến khi hóa đơn tạo thành công
    [Arguments]     ${ma_hd_kv}
    wait until keyword succeeds    ${retry}x    ${retry_interval}     Get invoice id       ${ma_hd_kv}

