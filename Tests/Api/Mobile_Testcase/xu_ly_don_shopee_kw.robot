*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../Common/Lib/common_keywords.robot
Resource      ../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api_shopee.robot
Resource      ../../../Api/Mobile/api_don_hang.robot

*** Variables ***
${sku_hh_san}                       shopee10009l2
${so_luong_san_pham}                1
${gia_san_pham}                     120000
${ma_hh_kv}                         15264shopee6qw84
*** Keywords ***
Tạo đơn trả hàng hoàn tiền sàn shopee
    [Arguments]     ${ma_hh_kv}    ${so_luong_san_pham}   ${gia_san_pham}    ${return_stt}=REQUESTED
    ${order_sn}    Tạo đơn hàng return sàn Shopee app free Mobile    ${shopee_shop}       ${ma_hh_kv}   ${so_luong_san_pham}   ${gia_san_pham}    REQUESTED   45584
#    ${res}    Lấy danh sách đơn hàng hoàn trả
#    should contain      ${res.text}    ${order_sn}
#    set test variable      ${returnsn}     ${res.json()['returns'][0]['returnsn']}
#    set test variable      ${order_sn}     ${order_sn}

Kiểm tra chi tiết đơn hàng
    [Arguments]     ${ma_don_hang}    ${ten_tab}    @{check_msg}
    ${resp}    Tìm kiếm đơn hàng theo tab    ${ma_don_hang}    ${ten_tab}
    should contains    ${resp.text}     @{check_msg}

Kiểm tra hàng hóa đã mapping đúng sản phẩm
    [Arguments]    ${ma_hh_kv}     ${sku_hh_san}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    ${check}    run keyword and return status     should contain     ${resp.text}     "ProductChannelSku":"${sku_hh_san}"
    run keyword if     '${check}'=='False'    Mapping hàng hóa 1 -1 sàn shopee     ${shopee_shop}    ${sku_hh_san}     ${ma_hh_kv}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    ${check}    run keyword and return status     should contain     ${resp.text}     "ProductChannelSku":"${sku_hh_san}"
    run keyword if     '${check}'=='False'    xóa maping hàng hóa 1-1 bằng sản phẩm kv     ${ma_hh_kv}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    should contain     ${resp.text}     "ProductChannelSku":"${sku_hh_san}"

Chờ đến khi đơn hàng về theo tab
    [Arguments]    ${ma_don_hang}    ${ten_tab}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Tìm kiếm đơn hàng theo tab    ${ma_don_hang}    ${ten_tab}

Kiểm tra nhóm hàng KV đã được tạo
    [Arguments]    ${ten_nhom_hang}
    ${id_nhom_hang}    Get ID nhóm hàng theo tên    ${ten_nhom_hang}
    run keyword if    '${id_nhom_hang}'=='0'    Tạo nhóm hàng     ${ten_nhom_hang}

Kiểm tra hàng hóa KV đã được tạo
    [Arguments]     ${ten_hang_hoa}      ${ma_hh}
    Kiểm tra nhóm hàng KV đã được tạo       auto_test
    ${id_hang_hoa}    Get ID hàng hóa KV theo mã hàng hóa    ${ma_hh}
    ${resp}     run keyword if    '${id_hang_hoa}'=='0'    Tạo hàng hóa trên app    ${ten_hang_hoa}    auto_test    ${ma_hh}
    ${id_hang_hoa}    Get ID hàng hóa KV theo mã hàng hóa   ${ma_hh}
    ${resp}    Get thông tin hàng hóa trên app    ${id_hang_hoa}
    [Return]     ${resp}

Tạo đơn đặt hàng sàn shopee mobile
    [Arguments]    ${input_shopee}    ${ma_hh_kv}      ${so_luong_san_pham}    ${gia_san_pham}    ${order_Status}    ${tracking_No}=${EMPTY}
    ${info}     Tạo đơn đặt hàng shopee với hàng hóa đã mapping với hàng hóa KV    ${input_shopee}    ${ma_hh_kv}      ${so_luong_san_pham}   ${gia_san_pham}    ${order_Status}    tracking_No=${tracking_No}
    ${order_sn}     get from dictionary                 ${info}     ma_dh_shopee
    set test variable                                   ${order_sn}         ${order_sn}
    log to console      ${order_sn}

Set bearer token cho testcase mobile
    ${bearer}    get bearer token from app     ${retailer}     ${user_name}     ${password}
    set test variable    ${bearer}     ${bearer}