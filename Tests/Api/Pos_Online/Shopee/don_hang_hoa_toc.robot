*** Settings ***
Resource           tao_don_dat_hang_kw.robot

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
*** Test Cases ***
[Shopee] Xác nhận đơn hủy
    [Documentation]    Hủy đơn hàng -> đơn hàng ra khỏi DS 'chưa xử lý'-> hiển thị trong tab 'đã hủy' trên sàn shopee
    [Tags]       KOL-17973      dev    pos-api    system     shopee
    Tạo đơn đặt hàng Hỏa tốc                                ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Kiểm tra đơn hàng trong DS chưa xử lý                   ${order_sn}
    Click xác nhận đơn hỏa tốc tại tab chưa xử lý           ${order_sn}
    Kiểm tra đơn hàng trong DS đã xử lý                     ${order_sn}
    Kiểm tra nội dung đồng bộ trên lịch sử thao tác         Xác nhận lại đơn hàng hỏa tốc ${order_sn} của gian hàng ${shopee_shop} trên sàn Shopee