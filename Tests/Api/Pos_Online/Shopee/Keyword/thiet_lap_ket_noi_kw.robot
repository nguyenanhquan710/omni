*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Api/Pos_Online/api_shopee.robot
Resource           ../../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../../Api/api_shopee.robot
Resource           ../../../../../Api/api_dathang.robot
Library            DateTime

*** Variables ***
@{list_sku_san_pham}            shopee10002021z
@{list_sku_san_pham_2}          pos77484tyh
@{list_so_luong_san_pham}       1
@{list_gia_san_pham}            80000
${sku_sp_shopee_1}              shopee10002021z
${sku_sp_shopee_2}              pos77484tyh
${ma_hh_kv_1}                   shopee10002021zKVgsh
${ten_hh_kv_1}                  hàng test pos shopee liên kết 1 - 1
${ma_hh_lodate_1}               shopeePosOL78ED45
${ten_hh_lodate_1}              POS OL tạo đơn lỗi lodate shopeePosOL78ED45
*** Keywords ***
Kiểm tra bộ lọc hàng hóa Tất cả
    ${resp1}    Lọc hàng hóa theo trạng thái     ${shopee_shop}    all
    should contain regexp matches in string     ${resp1.text}     "KvProductId":0        KvProductSku":"\\w+"    KvProductSku":""

Kiểm tra bộ lọc hàng hóa Đã liên kết
    ${resp1}    Lọc hàng hóa theo trạng thái     ${shopee_shop}    true
    should not contain regexp matches in string     ${resp1.text}    KvProductSku":""     "KvProductId":0

Kiểm tra bộ lọc hàng hóa Chưa liên kết
    ${resp1}    Lọc hàng hóa theo trạng thái     ${shopee_shop}    false
    should not contain regexp matches in string     ${resp1.text}     KvProductSku":"\\w+"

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