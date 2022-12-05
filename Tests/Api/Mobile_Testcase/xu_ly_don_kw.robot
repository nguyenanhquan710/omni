*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api_shopee.robot
Resource      ../../../Api/Mobile/api_don_hang.robot

*** Variables ***
@{list_sku_san_pham}                shopee10006l2
@{list_so_luong_san_pham}           1
${list_gia_san_pham}                120000

*** Keywords ***
Chờ đến khi đơn hàng về tab chưa xử lý
    [Arguments]    ${ma_don_hang}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Tìm kiếm đơn hàng tại tab Chưa xử lý     ${ma_don_hang}

Kiểm tra nhóm hàng KV đã được tạo
    [Arguments]    ${ten_nhom_hang}
    ${id_nhom_hang}    Get ID nhóm hàng theo tên    ${ten_nhom_hang}
    run keyword if    '${id_nhom_hang}'=='0'    Tạo nhóm hàng     ${ten_nhom_hang}

Kiểm tra hàng hóa KV đã được tạo
    [Arguments]     ${ten_hang_hoa}    ${nhom_hang}=auto_test
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    ${resp}     run keyword if    '${id_hang_hoa}'=='0'    Tạo hàng hóa trên app    ${ten_hang_hoa}    ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    ${resp}    Get thông tin hàng hóa trên app    ${id_hang_hoa}
    set test variable    ${ma_hh_kv}     ${resp}
    [Return]     ${resp}

Tạo đơn đặt hàng sàn shopee trạng thái chưa xử lý
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn đặt hàng shopee với hàng hóa chưa có liên kết với KV    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    tracking_No=${EMPTY}
    ${order_sn}     get from dictionary                 ${info}     ma_dh_shopee
    set test variable                                   ${order_sn}         ${order_sn}
    log to console      ${order_sn}

Set bearer token cho testcase mobile
    ${bearer}    get bearer token from app     ${Retailer}     ${User_Name}     ${pass_word}
    set test variable    ${bearer}     ${bearer}