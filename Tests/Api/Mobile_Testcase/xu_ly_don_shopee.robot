*** Settings ***
Resource      xu_ly_don_kw.robot

Test Setup     Set bearer token cho testcase mobile
*** Test Cases ***
[Shopee] Tab xử lý đơn - Chưa xử lý- Đơn Shopee- hủy đơn - Lý do khu vực ko giao đc hàng - xác nhận
    [Tags]    KOL-15262    dev     api-mobile
    Kiểm tra hàng hóa KV đã được tạo                        15264shopee đơn hàng mobile         15264shopee6qw84
    Kiểm tra hàng hóa đã mapping đúng sản phẩm              ${ma_hh_kv}                         ${sku_hh_san}
    Tạo đơn đặt hàng sàn shopee mobile                      ${shopee_shop}    ${ma_hh_kv}       ${so_luong_san_pham}        ${gia_san_pham}     READY_TO_SHIP
    Chờ đến khi đơn hàng về theo tab                        ${order_sn}       unprocessed
    Kiểm tra chi tiết đơn hàng                              ${order_sn}
    Click hủy đơn hàng shopee tại tab chưa xử lý            ${order_sn}    cancelReason=UNDELIVERABLE_AREA

[Shopee] Tab xử lý đơn - Chưa xử lý - Đơn Shopee - hủy đơn - Hết hàng - Chọn tất cả hh - xác nhận
    [Tags]    KOL-15264    dev     api-mobile
    Kiểm tra hàng hóa KV đã được tạo                        15264shopee đơn hàng mobile         15264shopee6qw84
    Kiểm tra hàng hóa đã mapping đúng sản phẩm              ${ma_hh_kv}                         ${sku_hh_san}
    Tạo đơn đặt hàng sàn shopee mobile                      ${shopee_shop}    ${ma_hh_kv}       ${so_luong_san_pham}        ${gia_san_pham}     READY_TO_SHIP
    Chờ đến khi đơn hàng về theo tab                        ${order_sn}       unprocessed
    Kiểm tra chi tiết đơn hàng                              ${order_sn}
    Click hủy đơn hàng shopee tại tab chưa xử lý            ${order_sn}    cancelReason=OUT_OF_STOCK
    #### Đang gặp lỗi hủy đơn hàng trên app free

[Shopee] Tab xử lý đơn - Đã xử lý - Đơn Shopee - Sẵn sàng giao
    [Tags]        KOL-15092    dev     api-mobile
    Kiểm tra hàng hóa KV đã được tạo                        15264shopee đơn hàng mobile     15264shopee6qw84
    Kiểm tra hàng hóa đã mapping đúng sản phẩm              ${ma_hh_kv}                     ${sku_hh_san}
    Tạo đơn đặt hàng sàn shopee mobile                      ${shopee_shop}    ${ma_hh_kv}       ${so_luong_san_pham}       ${gia_san_pham}    READY_TO_SHIP     tracking_No=78845
    Chờ đến khi đơn hàng về theo tab                        ${order_sn}     processed
    Kiểm tra chi tiết đơn hàng                              ${order_sn}     "OrderProcess":1    #trạng thái Chưa sẵn sàng giao
    ...    "PosOnlineStatus":1      # đơn hàng ở tab Đã xử lý
    Click sẵn sàng giao cho đơn hàng shopee tại tab đã xứ lý                ${order_sn}
    Kiểm tra chi tiết đơn hàng                              ${order_sn}     "OrderProcess":2    #trạng thái sẵn sàng giao
    ...    "PosOnlineStatus":1      # đơn hàng ở tab Đã xử lý

jueeiie
    Click sẵn sàng giao cho đơn hàng shopee tại tab đã xứ lý                KOL1670294357204


