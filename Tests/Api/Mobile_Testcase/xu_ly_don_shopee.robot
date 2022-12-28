*** Settings ***
Resource      xu_ly_don_shopee_kw.robot

Test Setup     Set bearer token cho testcase mobile
*** Test Cases ***
[Shopee] Tab xử lý đơn - Chưa xử lý- Đơn Shopee- hủy đơn - Lý do khu vực ko giao đc hàng - xác nhận
    [Tags]    KOL-15262    smoke     dev     api-mobile    shopee
    Kiểm tra hàng hóa KV đã được tạo                        15264shopee đơn hàng mobile         15264shopee6qw84
    Kiểm tra hàng hóa đã mapping đúng sản phẩm              ${ma_hh_kv}                         ${sku_hh_san}
    Tạo đơn đặt hàng sàn shopee mobile                      ${shopee_shop}    ${ma_hh_kv}       ${so_luong_san_pham}        ${gia_san_pham}     READY_TO_SHIP
    Chờ đến khi đơn hàng về theo tab                        ${order_sn}       unprocessed
    Kiểm tra chi tiết đơn hàng                              ${order_sn}       unprocessed       "PosOnlineStatus":1
    Click hủy đơn hàng shopee tại tab chưa xử lý            ${order_sn}    cancelReason=UNDELIVERABLE_AREA

[Shopee] Tab xử lý đơn - Chưa xử lý - Đơn Shopee - hủy đơn - Hết hàng - Chọn tất cả hh - xác nhận
    [Tags]    KOL-15264    smoke     dev     api-mobile    shopee
    Kiểm tra hàng hóa KV đã được tạo                        15264shopee đơn hàng mobile         15264shopee6qw84
    Kiểm tra hàng hóa đã mapping đúng sản phẩm              ${ma_hh_kv}                         ${sku_hh_san}
    Tạo đơn đặt hàng sàn shopee mobile                      ${shopee_shop}    ${ma_hh_kv}       ${so_luong_san_pham}        ${gia_san_pham}     READY_TO_SHIP
    Chờ đến khi đơn hàng về theo tab                        ${order_sn}       unprocessed
    Kiểm tra chi tiết đơn hàng                              ${order_sn}       unprocessed       "PosOnlineStatus":1
    Click hủy đơn hàng shopee tại tab chưa xử lý            ${order_sn}    cancelReason=OUT_OF_STOCK
    #### Đang gặp lỗi hủy đơn hàng trên app free

[Shopee] Tab xử lý đơn - Đã xử lý - Đơn Shopee - Sẵn sàng giao
    [Tags]        KOL-15092    smoke     dev     api-mobile    shopee
    Kiểm tra hàng hóa KV đã được tạo                        15264shopee đơn hàng mobile     15264shopee6qw84
    Kiểm tra hàng hóa đã mapping đúng sản phẩm              ${ma_hh_kv}                     ${sku_hh_san}
    Tạo đơn đặt hàng sàn shopee mobile                      ${shopee_shop}    ${ma_hh_kv}       ${so_luong_san_pham}       ${gia_san_pham}    READY_TO_SHIP     tracking_No=78845
    Chờ đến khi đơn hàng về theo tab                        ${order_sn}     processed
    Kiểm tra chi tiết đơn hàng                              ${order_sn}     processed     "OrderProcess":1    #trạng thái Chưa sẵn sàng giao
    ...    "PosOnlineStatus":1      # đơn hàng ở tab Đã xử lý
    Click sẵn sàng giao cho đơn hàng shopee tại tab đã xứ lý                ${order_sn}
    Kiểm tra chi tiết đơn hàng                              ${order_sn}     processed      "OrderProcess":2    #trạng thái sẵn sàng giao
    ...    "PosOnlineStatus":1      # đơn hàng ở tab Đã xử lý

[Shopee] tab xử lý đơn - đã giao - chi tiết đơn hàng shopee
    [Tags]     KOL-15252    smoke     dev     api-mobile    shopee
    Tạo đơn đặt hàng sàn shopee mobile                      ${shopee_shop}    ${ma_hh_kv}       ${so_luong_san_pham}       ${gia_san_pham}    READY_TO_SHIP     tracking_No=78845
    #tab đã xử lý
    Chờ đến khi đơn hàng về theo tab                        ${order_sn}     processed
    Cập nhật trạng thái đơn hàng                                    ${order_sn}         SHIPPED
    Post Webhook trạng thái đơn                                     ${shopee_shop}      ${order_sn}          READY_TO_SHIP
    Chờ đến khi đơn hàng về theo tab                        ${order_sn}     shipping
    Cập nhật trạng thái đơn hàng                                    ${order_sn}         COMPLETED
    Tạo thông tin giao hàng shopee logistics                        ${order_sn}         LOGISTICS_NOT_START
    Cập nhật trạng thái logistic                                    ${order_sn}         LOGISTICS_DELIVERY_DONE
    Post Webhook trạng thái đơn                                     ${shopee_shop}      ${order_sn}          COMPLETED
    Chờ đến khi đơn hàng về theo tab                        ${order_sn}     shipped
    Kiểm tra chi tiết đơn hàng                              ${order_sn}     "OrderProcess":1     "PosOnlineStatus":6

[Shopee] tab xử lý đơn - đã hủy - chi tiết đơn hàng shopee
    [Tags]     KOL-15220    smoke     dev     api-mobile    shopee
    Tạo đơn trả hàng hoàn tiền sàn shopee    ${ma_hh_kv}       ${so_luong_san_pham}       ${gia_san_pham}        # tracking_No=78845