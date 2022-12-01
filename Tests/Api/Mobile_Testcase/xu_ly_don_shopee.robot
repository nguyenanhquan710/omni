*** Settings ***
Resource      xu_ly_don_kw.robot

Test Setup     Set bearer token cho testcase mobile
*** Test Cases ***
[Shopee] Tab xử lý đơn - Chưa xử lý - Đơn Shopee - hủy đơn - Hết hàng - Chọn tất cả hh - xác nhận
    [Tags]    KOL-15264

    Tạo đơn đặt hàng sàn shopee trạng thái chưa xử lý   ${shopee_shop}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    READY_TO_SHIP
    Chờ đến khi đơn hàng về tab chưa xử lý    ${order_sn}
    Click hủy đơn hàng shopee tại tab chưa xử lý    ${order_sn}



