*** Settings ***
Resource           ../../../Api/Mobile/api_lazada.robot
Resource           ../../../Api/Mobile/api_don_hang.robot
Resource           ../../../Common/Lib/common_keywords.robot

*** Variables ***
*** Keywords ***
Kiểm tra lại thông tin đơn hàng
    [Arguments]     ${ma_don_hang}     ${tab_name}     @{check_msg_list}
    ${resp}    Tìm kiếm đơn hàng theo tab     ${ma_don_hang}     ${tab_name}
    should contains     ${resp.text}     @{check_msg_list}

Kiểm tra đơn hàng tại tab chưa xử lý
    [Arguments]    ${ma_don_hang}    @{check_msg_list}
    wait until keyword succeeds      ${retry}x     ${retry_interval}     Tìm kiếm đơn hàng theo tab     ${ma_don_hang}     unprocessed
    ${resp}    Tìm kiếm đơn hàng theo tab     ${ma_don_hang}     unprocessed
    should contains     ${resp.text}     @{check_msg_list}

Kiểm tra đơn hàng tại tab đã xử lý
    [Arguments]    ${ma_don_hang}    @{check_msg_list}
    wait until keyword succeeds      ${retry}x     ${retry_interval}     Tìm kiếm đơn hàng theo tab     ${ma_don_hang}     processed
    ${resp}    Tìm kiếm đơn hàng theo tab     ${ma_don_hang}     processed
    should contains     ${resp.text}     @{check_msg_list}

Kiểm tra hàng hóa đã mapping đúng sản phẩm
    [Arguments]    ${ma_hh_kv}     ${sku_hh_san}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    ${check}    run keyword and return status     should contain     ${resp.text}     "ProductChannelSku":"${sku_hh_san}"
    run keyword if     '${check}'=='False'    Mapping hàng hóa 1 -1 sàn lazada     ${lazada_shop}    ${sku_hh_san}     ${ma_hh_kv}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    ${check}    run keyword and return status     should contain     ${resp.text}     "ProductChannelSku":"${sku_hh_san}"
    run keyword if     '${check}'=='False'    xóa maping hàng hóa 1-1 bằng sản phẩm kv     ${ma_hh_kv}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    should contain     ${resp.text}     "ProductChannelSku":"${sku_hh_san}"

Kiểm tra hàng hóa KV đã được tạo
    [Arguments]      ${ma_hh}     ${ten_hang_hoa}
    Kiểm tra nhóm hàng KV đã được tạo       auto_test
    ${id_hang_hoa}    Get ID hàng hóa KV theo mã hàng hóa    ${ma_hh}
    ${resp}     run keyword if    '${id_hang_hoa}'=='0'    Tạo hàng hóa trên app    ${ten_hang_hoa}    auto_test    ${ma_hh}
    ${id_hang_hoa}    Get ID hàng hóa KV theo mã hàng hóa   ${ma_hh}
    ${resp}    Get thông tin hàng hóa trên app    ${id_hang_hoa}
    [Return]     ${resp}

Kiểm tra nhóm hàng KV đã được tạo
    [Arguments]    ${ten_nhom_hang}
    ${id_nhom_hang}    Get ID nhóm hàng theo tên    ${ten_nhom_hang}
    run keyword if    '${id_nhom_hang}'=='0'    Tạo nhóm hàng     ${ten_nhom_hang}

Set bearer token cho testcase mobile
    ${bearer}    get bearer token from app     ${retailer}     ${user_name}     ${password}
    set test variable    ${bearer}     ${bearer}

Tạo đơn đặt hàng trên sàn Lazada
    [Arguments]    ${ma_hh_kv}    ${oder_status}
    ${info}     ${resp}     Tạo đơn đặt hàng Lazada qua API     ${ma_hh_kv}    ${oder_status}
    ${order_number}     get from dictionary    ${info}     ma_dh_lazada
    set test variable     ${order_number}       ${order_number}
    log to console       check mã đơn hàng ${order_number}