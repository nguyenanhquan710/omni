*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Api/Pos_Online/api_shopee.robot
Resource           ../../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../../Api/api_shopee.robot
Resource           ../../../../../Api/api_dathang.robot
Library            DateTime

*** Variables ***
@{list_sku_san_pham}            shopee10002021z
@{list_so_luong_san_pham}       1
@{list_gia_san_pham}            80000

*** Keywords ***
Kiểm tra đơn hàng không nằm trong danh sách lỗi
    [Arguments]     ${ma_dh}
    ${stt}    ${resp}    run keyword and ignore error     Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi     ${shopee_Shop}      ${ma_dh}
    should be equal as strings     ${stt}    FAIL
    should contain      ${resp}    does not contain '"Code":"DHSPE_${ma_dh}"'

Lấy thông tin hàng hóa sàn shopee
    [Arguments]    ${sku_hh}
    ${resp}    Lấy thông tin hàng hóa sàn shopee tại KV      ${shopee_shop}    ${sku_hh}
    set test variable     ${ten_hh_san}     ${resp.json()['Data'][0]['ItemName']}
    set test variable     ${item_id}     ${resp.json()['Data'][0]['ItemId']}

Kiểm tra danh sách đơn hàng lỗi
    [Arguments]     ${shopee_Shop}      ${ma_dh}    @{check_msg}
    ${res}        Chờ đến khi đơn hàng xuất hiện trên danh sách lỗi        ${shopee_Shop}      ${ma_dh}
    ${res}    Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi     ${shopee_Shop}      ${ma_dh}
    should contains      ${res.text}    @{check_msg}

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   ${identity_id}    Get shopee channel id and identitykey id thr API      ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Tạo đơn đặt hàng trên sàn shopee
    [Arguments]        ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     #${giam_gia}=0
    ${info}    create order Shopee     ${shopee_shop}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     # ${giam_gia}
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
    log to console     Check mã đơn hàng ${ma_dh}
    Tạo thông tin giao hàng                                         ${shopee_shop}     ${ma_dh}
    Call shopee webhook create order                                ${ma_dh}           READY_TO_SHIP

Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos
    [Arguments]       ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online      ${shopee_shop}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    123456
    ${order_sn}     get from dictionary                 ${info}     ma_dh_shopee
    set test variable                                   ${order_sn}         ${order_sn}
    log to console      ${order_sn}

Tạo đơn đặt hàng sàn shopee trên KV pos
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online      ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    tracking_No=${EMPTY}
    ${order_sn}     get from dictionary                 ${info}     ma_dh_shopee
    set test variable                                   ${order_sn}         ${order_sn}
    log to console      ${order_sn}
