*** Settings ***
Resource    ../../../../../../Api/api_tiktok.robot
Resource    ../../../../../../Api/api_quan_ly_don_tu_san.robot
*** Variables ***
*** Keywords ***
Kiểm tra đơn hàng tại màn hình đối soát
    [Arguments]    ${ma_hd_kv}    @{check_msg}
    ${resp}    Lấy thông tin đơn hàng tại màn hình đối soát    ${ma_hd_kv}
    should contains    ${resp}    @{check_msg}

Chờ đến khi hóa đơn tạo thành công
    [Arguments]     ${ma_hd_kv}
    wait until keyword succeeds    ${retry}x    ${retry_interval}     Get invoice id       ${ma_hd_kv}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]     ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Lấy thông tin hàng hóa sàn Tiktok
    [Arguments]    ${sku_hh}
    ${resp}    api get thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_hh}
    set test variable     ${ten_hh_san}     ${resp.json()['Data'][0]['ItemName']}
    set test variable     ${item_id}     ${resp.json()['Data'][0]['ItemId']}

Tạo đơn đặt hàng tiktok
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}
#    ${none}    ${price}    get product name and price frm api      ${list_sku_san_pham}[0]
    ${get_order_id}      Tạo đơn đặt hàng tiktok qua API        ${list_sku_san_pham}    ${input_tiktok}    sub_total=0
#    Tạo order settlements cho đơn tiktok                        ${get_order_id}         ${tiktok_shop}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}          ${get_order_id}
    set test variable   ${ma_dh_kv}          ${ma_dh_kv}
    set test variable   ${ma_hd_kv}          ${ma_hd_kv}