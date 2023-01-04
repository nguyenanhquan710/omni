*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Variables ***
${SUITE_DOCUMENTATION}    ...     Key: 1, Value: "Chờ xử lý"                           Key: 6, Value: "Đã hủy"
                    ...    Key: 7, Value: "Đang lấy hàng",                      Key: 3, Value: "Giao thành công"
                    ...    Key: 8, Value: "Chờ lấy lại"                         Key: 11, Value: "Chờ chuyển hoàn"
                    ...    Key: 9, Value: "Đã lấy hàng"                         Key: 4, Value: "Đang chuyển hoàn"
                    ...    Key: 2, Value: "Đang giao hàng"                      Key: 12, Value: "Chờ chuyển hoàn lại"
                    ...    Key: 10, Value: "Chờ giao lại"                       Key: 5, Value: "Đã chuyển hoàn"
*** Test Cases ***
[Shopee] Tạo đơn đặt hàng và hóa đơn với hàng hóa ngừng kinh doanh
    [Tags]    KOL-17262    shopee   system   dev   system   api   order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     shopee365894sa                    hhNgungKDshopee     Tạo đơn shopee với hh ngừng KD
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      2
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           98000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}      ${ten_hh_KV}
    Bật/Tắt Ngừng kinh doanh hàng hóa                               ${ma_hh_KV}      ngung_kinh_doanh_stt=false      #kiểm tra hàng hóa này được phép bật Kinh doanh
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                              ${sku_hh_san}    ${ma_hh_KV}
    Bật/Tắt Ngừng kinh doanh hàng hóa                               ${ma_hh_KV}      ngung_kinh_doanh_stt=true      #Ngừng Kinh doanh hàng hóa
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}
    Update trạng thái hóa đơn                                       ${ma_dh}           READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        1
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           SHIPPED
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        2

[Shopee] Tạo đơn đặt hàng và hóa đơn với hàng hóa Không bán trực tiếp
    [Tags]    KOL-17263    shopee   system   dev   system   api   order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     posABC14785                    shopeehhNOdjjdhf     Tạo đơn shopee với hh không bán trực tiếp
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      2
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           98000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}      ${ten_hh_KV}
    Update Product Thr API                                          pro    ${ma_hh_KV}      none    none      none    ban_truc_tiep=false
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                              ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}
    Update trạng thái hóa đơn                                       ${ma_dh}           READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        1
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           SHIPPED
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        2

[Shopee] Tạo đơn đặt hàng và Hủy đơn cho hàng hóa thường
    [Tags]      KOL-1646   shopee   smoke   dev   system   api   order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP003563                    KOL1646OrderShopee     KOL-1646 Tạo đơn đặt hàng thường shopee
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      2
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           98000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                              ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}
    #########Kiểm tra Lịch sử đồng bộ
#    ###TC 2 Hủy đơn đặt hàng
    Hủy đơn đặt hàng trên sàn shopee                                ${ma_dh}

[Shopee] Tạo hóa đơn cho hàng hóa thường có trạng thái CANCELLED
    [Documentation]     Status trạng thái giao hàng
                    ...     Key: 1, Value: "Chờ xử lý"                           Key: 6, Value: "Đã hủy"
                    ...    Key: 7, Value: "Đang lấy hàng",                      Key: 3, Value: "Giao thành công"
                    ...    Key: 8, Value: "Chờ lấy lại"                         Key: 11, Value: "Chờ chuyển hoàn"
                    ...    Key: 9, Value: "Đã lấy hàng"                         Key: 4, Value: "Đang chuyển hoàn"
                    ...    Key: 2, Value: "Đang giao hàng"                      Key: 12, Value: "Chờ chuyển hoàn lại"
                    ...    Key: 10, Value: "Chờ giao lại"                       Key: 5, Value: "Đã chuyển hoàn"
    [Tags]      KOL-11980  shopee   smoke   dev   system   api   order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP003563                    KOL1646OrderShopee     KOL-1646 Tạo đơn đặt hàng thường shopee
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           98000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                              ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}
#    Kiểm tra Lịch sử đồng bộ
    #TC 2 Hủy đơn đặt hàng
    Update trạng thái hóa đơn                                       ${ma_dh}           READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        1
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           SHIPPED
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        2
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           CANCELLED
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đã hủy"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        6
    Kiểm tra thông tin hóa đơn                                      ${ma_dh}

[Shopee] Tạo hóa đơn cho hàng hóa thường có trạng thái COMPLETED - LOGISTICS_DELIVERY_DONE
    [Tags]    KOL-1647   shopee   smoke   dev   system   api   order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP003563                    KOL1646OrderShopee     KOL-1646 Tạo đơn đặt hàng thường shopee
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                              ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        1
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           SHIPPED
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        2
    #
    Update order status thr API                                     ${shopee_shop}   ${ma_dh}    TO_CONFIRM_RECEIVE
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_READY
    Call shopee webhook create order                                ${ma_dh}           TO_CONFIRM_RECEIVE
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        2
    #
    Update order status thr API                                     ${shopee_shop}      ${ma_dh}           COMPLETED
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_DELIVERY_DONE
    Call shopee webhook create order                                ${ma_dh}           COMPLETED
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        3
    Kiểm tra thông tin hóa đơn                                      ${ma_dh}
    #    Kiểm tra Lịch sử đồng bộ

[Shopee] Tạo hóa đơn cho hàng hóa thường có trạng thái SHIPPED - LOGISTICS_DELIVERY_FAILED
    [Tags]         KOL-11981  shopee     dev   system   api   order
    Lấy thông tin cấu hình thiết lập                                shopee
    comment                                                         confirm_returning=${False}    Tắt xác nhận vận đơn chuyển hoàn
    Bật/Tắt đồng bộ đơn hàng                                        shopee        confirm_returning=${False}
    Tạo biến hàng hóa sàn và KV                                     SP003563                    KOL1646OrderShopee     KOL-1646 Tạo đơn đặt hàng thường shopee
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                              ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        1
    #
    Update order status thr API                                     ${shopee_shop}   ${ma_dh}    SHIPPED
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_DELIVERY_FAILED
    Call shopee webhook create order                                ${ma_dh}           SHIPPED
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        5     #Key: 5, Value: "Đã chuyển hoàn"

[Shopee] Tạo đơn khi Tắt tự động xác nhận vân đơn đã chuyển hoàn (trạng thái CANCELLED - LOGISTICS_DELIVERY_FAILED)
    [Tags]     KOL-1679  shopee     dev   system   api   order
    Lấy thông tin cấu hình thiết lập                                shopee
    comment                                                         confirm_returning=${False}    Tắt xác nhận vận đơn chuyển hoàn
    Bật/Tắt đồng bộ đơn hàng                                        shopee        confirm_returning=${False}
    Tạo biến hàng hóa sàn và KV                                     SP003563                    KOL1646OrderShopee     KOL-1646 Tạo đơn đặt hàng thường shopee
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                              ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        1
    #
    Update order status thr API                                     ${shopee_shop}   ${ma_dh}    TO_CONFIRM_RECEIVE
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_READY
    Call shopee webhook create order                                ${ma_dh}           TO_CONFIRM_RECEIVE
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        2
    #
    Update order status thr API                                     ${shopee_shop}     ${ma_dh}           CANCELLED
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_DELIVERY_FAILED
    Call shopee webhook create order                                ${ma_dh}        CANCELLED
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Hoàn thành"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        5     #Đã chuyển hoàn
    Kiểm tra thông tin hóa đơn                                      ${ma_dh}

[Shopee] Tạo hóa đơn cho hàng hóa thường có trạng thái TO_CONFIRM_RECEIVE - LOGISTICS_DELIVERY_DONE
    [Tags]    KOL-11983  shopee   system   dev   system   api   order
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee
    Tạo biến hàng hóa sàn và KV                                     SP003563                    KOL1646OrderShopee     KOL-1646 Tạo đơn đặt hàng thường shopee
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                              ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        1
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           SHIPPED
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        2
    #
    Update order status thr API                                     ${shopee_shop}   ${ma_dh}    TO_CONFIRM_RECEIVE
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_DELIVERY_DONE
    Call shopee webhook create order                                ${ma_dh}           TO_CONFIRM_RECEIVE
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        3

[Shopee] Tạo đơn khi bật xác nhận vân đơn đã chuyển hoàn (trạng thái CANCELLED - LOGISTICS_DELIVERY_FAILED)
    [Tags]       KOL-1672    shopee     dev   system   api   order
    Lấy thông tin cấu hình thiết lập                                shopee
    comment                                                         confirm_returning=${True}    Bật xác nhận vận đơn chuyển hoàn
    Bật/Tắt đồng bộ đơn hàng                                        shopee        confirm_returning=${True}
    Tạo biến hàng hóa sàn và KV                                     SP003563                    KOL1646OrderShopee     KOL-1646 Tạo đơn đặt hàng thường shopee
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                              ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        1
    #
    Update order status thr API                                     ${shopee_shop}   ${ma_dh}    TO_CONFIRM_RECEIVE
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_READY
    Call shopee webhook create order                                ${ma_dh}           TO_CONFIRM_RECEIVE
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        2
    #
    Update order status thr API                                     ${shopee_shop}      ${ma_dh}           CANCELLED
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_DELIVERY_FAILED
    Call shopee webhook create order                                ${ma_dh}     CANCELLED
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        4     #Đang chuyển hoàn
    Kiểm tra thông tin hóa đơn                                      ${ma_dh}
    [Teardown]      Bật/Tắt đồng bộ đơn hàng                                        shopee        confirm_returning=${False}

*** Keywords ***
Hủy đơn đặt hàng trên sàn shopee
    [Arguments]      ${ma_dh}
    Update order status cancelled Shopee thr API                    ${shopee_shop}      ${ma_dh}    CANCELLED
    Call shopee webhook create order                                ${ma_dh}            CANCELLED
    Kiểm tra đơn hàng shopee ở tab đã hủy                           ${ma_dh}

Kiểm tra thông tin hóa đơn
    [Documentation]     Keyword đi kèm tạo đơn đặt hàng, phải tạo các biến kiểm tra cho toàn TC trước khi sử dụng key
    [Arguments]     ${ma_hoa_don}
    ${resp}    Lấy thông tin hóa đơn    ${ma_hoa_don}
    #check thông tin kh
    should be equal as strings      ${resp.json()['Customer']['Name']}                              ${ten_kh}
    should be equal as strings      ${resp.json()['Customer']['ContactNumber']}                     ${dien_thoai}
    should be equal as strings      ${resp.json()['Customer']['Address']}                           ${dia_chi}_${phuong_xa}
    # check OrderDetails
    should be equal as strings      ${resp.json()['InvoiceDetails'][0]['Quantity']}                      ${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['InvoiceDetails'][0]['Price']}                         ${list_gia_san_pham}[0]
    should be equal as strings      ${resp.json()['InvoiceDetails'][0]['ProductCode']}                   ${ma_hh_KV}
    should be equal as strings      ${resp.json()['InvoiceDetails'][0]['ProductName']}                   ${ten_hh_KV}
    ${SubTotal}    evaluate         ${list_gia_san_pham}[0]*${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['InvoiceDetails'][0]['SubTotal']}                         ${SubTotal}
    #check DeliveryDetail
    should be equal as strings      ${resp.json()['InvoiceDelivery']['Receiver']}                    ${ten_kh}
    should be equal as strings      ${resp.json()['InvoiceDelivery']['Address']}                     ${dia_chi}_${phuong_xa}
    should be equal as strings      ${resp.json()['InvoiceDelivery']['ContactNumber']}               ${dien_thoai}

Kiểm tra thông tin giao hàng
    [Arguments]      ${ma_dh}     ${expect_key}    @{msg_check}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra trạng thái giao trong thông tin giao hàng    ${ma_dh}     ${expect_key}     @{msg_check}

Update trạng thái hóa đơn
    [Arguments]      ${ma_dh}    ${status}
    Update order status thr API                                     ${shopee_shop}   ${ma_dh}    ${status}
    Call shopee webhook create order                                ${ma_dh}           ${status}

Kiêm tra Status Value hóa đơn
    [Arguments]     ${ma_hoa_don}     @{msg}
    ${retry_1}    evaluate     ${retry}-1
    FOR     ${i}    IN RANGE     ${retry}
        ${resp}    Lấy thông tin hóa đơn   ${ma_hoa_don}
         ${check}    run keyword and return status      should contains     ${resp.text}     @{msg}
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'    sleep     ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL     sai Status Value
   END

Chờ đến khi hóa đơn tạo thành công
    [Arguments]     ${ma_hoa_don}
    ${retry_1}    evaluate     ${retry}-1
    FOR     ${i}    IN RANGE     ${retry}
        ${check}    run keyword and return status     Get invoice id   ${ma_hoa_don}
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'    sleep     ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL    Không tạo được đơn '${ma_hoa_don}'
   END

Kiểm tra đơn hàng shopee ở tab đã hủy
    [Arguments]     ${ma_dh}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra đơn hàng ở tab đã hủy    ${ma_dh}

Kiểm tra Lịch sử đồng bộ
    [Arguments]     @{noi_dung}
    run keyword and warn on failure     Kiểm tra nội dung đồng bộ trên lịch sử thao tác    @{noi_dung}

Kiểm tra thông tin đơn hàng
    [Documentation]     Keyword đi kèm tạo đơn đặt hàng, phải tạo các biến kiểm tra cho toàn TC trước khi sử dụng key
    [Arguments]     ${ma_dh}
    ${resp}    Lấy thông tin đơn đặt hàng    ${ma_dh}
    #check thông tin kh
    should be equal as strings      ${resp.json()['Customer']['Name']}                              ${ten_kh}
    should be equal as strings      ${resp.json()['Customer']['ContactNumber']}                     ${dien_thoai}
    should be equal as strings      ${resp.json()['Customer']['Address']}                           ${dia_chi}_${phuong_xa}
    # check OrderDetails
    should be equal as strings      ${resp.json()['OrderDetails'][0]['Quantity']}                      ${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['OrderDetails'][0]['Price']}                         ${list_gia_san_pham}[0]
    should be equal as strings      ${resp.json()['OrderDetails'][0]['ProductCode']}                   ${ma_hh_KV}
    should be equal as strings      ${resp.json()['OrderDetails'][0]['ProductName']}                   ${ten_hh_KV}
    #check DeliveryDetail
    should be equal as strings      ${resp.json()['DeliveryDetail']['Receiver']}                    ${ten_kh}
    should be equal as strings      ${resp.json()['DeliveryDetail']['Address']}                     ${dia_chi}_${phuong_xa}
    should be equal as strings      ${resp.json()['DeliveryDetail']['ContactNumber']}               ${dien_thoai}

Tạo list biến đầu vào cho đơn hàng
    [Documentation]     Key này sẽ tạo cho ta 1 list gồm các giá trị truyền vào: ví dụ list1 = {1, 4, 8, d, f} để tạo biến cho toàn TC
    [Arguments]     ${ten_list}    @{gia_tri}
    ${list1}     create list     @{gia_tri}
    set test variable    ${${ten_list}}     ${list1}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    run keyword if     	'${check}' == 'False'     run keyword and ignore error     Xóa mapping HH Shopee bằng sản phẩm trên sàn      ${shopee_shop}    ${sku_sp_san}
    run keyword if     	'${check}' == 'False'     API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee      ${sku_sp_san}    ${ma_hh_KV}

Tạo biến hàng hóa sàn và KV
    [Arguments]     ${sku_hh_san}    ${ma_hh_KV}    ${ten_hh_KV}    ${ten_bien_sku}=sku_hh_san    ${ten_sp_san}=ten_hh_san
    set test variable     ${${ten_bien_sku}}    ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${sku_hh_san}
    ${ten_hh_san}    get value from json     ${resp.json()}     $.Data..ItemName
    set test variable     ${${ten_sp_san}}     ${ten_hh_san}[0]
    set test variable     ${ma_hh_KV}    ${ma_hh_KV}
    set test variable     ${ten_hh_KV}    ${ten_hh_KV}

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   ${identity_id}    Get shopee channel id and identitykey id thr API      ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_shopee}      ${shopee_product_sku}   ${kv_product_sku}
    Run keyword and ignore error    Delete product mapping shopee thr API            ${shopee_shop}   ${shopee_product_sku}
    Mapping product with shopee thr API              ${shopee_shop}   ${shopee_product_sku}  ${kv_product_sku}

Tạo đơn đặt hàng trên sàn shopee
    [Arguments]    ${input_shop_shopee}     ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     #${giam_gia}=0
    ${info}    create order Shopee     ${input_shop_shopee}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     # ${giam_gia}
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

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chuyển trạng thái hóa đơn
    [Arguments]    ${shopee_shop}  ${input_ma_dh}  ${input_order_status}    ${logistics_status}
    Update order status Shopee thr API              ${shopee_shop}   ${input_ma_dh}    ${input_order_status}   ${logistics_status}

Thay đổi trạng thái hóa đơn
    [Arguments]     ${shopee_shop}  ${input_ma_dh}  ${input_order_status}  ${logistics_status}
    Update logistics status Shopee thr API          ${input_ma_dh}    ${input_order_status}  ${logistics_status}