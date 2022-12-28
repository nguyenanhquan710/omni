*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../Common/Lib/common_keywords.robot
Resource      ../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api_tiktok.robot
Resource      ../../../Api/Mobile/api_don_hang.robot

*** Variables ***
*** Keywords ***
Kiểm tra chi tiết đơn hàng
    [Arguments]     ${ma_don_hang}    ${ten_tab}    @{check_msg}
    ${fail_retry}    evaluate     ${retry}-1
    FOR    ${i}    IN RANGE    ${retry}
        ${resp}    Tìm kiếm đơn hàng theo tab    ${ma_don_hang}    ${ten_tab}
        ${check}    run keyword and return status     should contains    ${resp.text}     @{check_msg}
        exit for loop if    ${check}
        run keyword if    '${check}'=='False'    sleep    ${retry_interval}
        run keyword if     '${fail_retry}'=='${i}'    FAIL      Sai thông tin đơn
    END

Chờ đến khi đơn hàng về theo tab
    [Arguments]    ${ma_don_hang}    ${ten_tab}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Tìm kiếm đơn hàng theo tab    ${ma_don_hang}    ${ten_tab}

Kiểm tra hàng hóa đã mapping đúng sản phẩm
    [Arguments]    ${ma_hh_kv}     ${sku_hh_san}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    ${check}    run keyword and return status     should contain     ${resp.text}     "ProductChannelSku":"${sku_hh_san}"
    run keyword if     '${check}'=='False'    Mapping hàng hóa 1 -1 sàn Tiktok    ${tiktok_shop}    ${sku_hh_san}     ${ma_hh_kv}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    ${check}    run keyword and return status     should contain     ${resp.text}     "ProductChannelSku":"${sku_hh_san}"
    run keyword if     '${check}'=='False'    xóa maping hàng hóa 1-1 bằng sản phẩm kv     ${ma_hh_kv}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    should contain     ${resp.text}     "ProductChannelSku":"${sku_hh_san}"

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

Set bearer token cho testcase mobile
    ${bearer}    get bearer token from app     ${retailer}     ${user_name}     ${password}
    set test variable        ${bearer}     ${bearer}

Tạo đơn đặt hàng Tiktok mobile
    [Arguments]    ${ma_sp_kv}
    ${order_id}    Tạo đơn đặt hàng tiktok qua API     ${tiktok_shop}     ${ma_sp_kv}
    Tạo order settlements cho đơn tiktok            ${order_id}       ${tiktok_shop}
    Call webhook tiktok         ${order_id}         ${tiktok_shop}
    set test variable           ${order_id}         ${order_id}
