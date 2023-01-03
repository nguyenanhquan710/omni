*** Settings ***
Resource            xu_ly_don_tiktok_kw.robot
Test Setup          Set bearer token cho testcase mobile
*** Variables ***
${ma_hh_kv}                     15329TIKTOK368DH
${sku_hh_san}                   14289POSolsjqqqq45

*** Test Cases ***
[Tiktok] Tab xử lý đơn - Chưa xử lý - Đơn Tiktok (hàng mapping kv) - Xác nhận đơn - Hãng vận chuyển đến lấy hàng - xác nhận
    [Tags]     KOL-15329     smoke    api-mobile    dev    tiktok
    Kiểm tra hàng hóa KV đã được tạo                            15329TIKTOK368DH đơn hàng mobile TIKTOK        ${ma_hh_kv}
    Kiểm tra hàng hóa đã mapping đúng sản phẩm                  ${ma_hh_kv}                 ${sku_hh_san}
    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn       ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok mobile                              ${ma_hh_kv}
    Chờ đến khi đơn hàng về theo tab                            ${order_id}                 unprocessed
    Kiểm tra chi tiết đơn hàng                                  ${order_id}       unprocessed       "PosOnlineStatus":1
    Click xác nhận đơn cho đơn hàng Tiktok tại tab chưa xử lý   ${tiktok_shop}    ${order_id}     pick_up_type=1      #Hãng vận chuyển đến lấy hàng
    Chờ đến khi đơn hàng về theo tab                            ${order_id}       processed
    #### Đang gặp lỗi không chuyển được đơn qua tab đã xử lý

[Tiktok] Tab xử lý đơn - Chưa xử lý - Đơn Tiktok (hàng mapping kv) - Xác nhận đơn - Tự mang hàng đến bưu cục - xác nhận
    [Tags]     KOL-15327    smoke    api-mobile    dev    tiktok
    Kiểm tra hàng hóa KV đã được tạo                            15329TIKTOK368DH đơn hàng mobile TIKTOK        ${ma_hh_kv}
    Kiểm tra hàng hóa đã mapping đúng sản phẩm                  ${ma_hh_kv}                             ${sku_hh_san}
    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn       ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok mobile                              ${ma_hh_kv}
    Chờ đến khi đơn hàng về theo tab                            ${order_id}       unprocessed
    Kiểm tra chi tiết đơn hàng                                  ${order_id}       unprocessed           "PosOnlineStatus":1
    Click xác nhận đơn cho đơn hàng Tiktok tại tab chưa xử lý   ${tiktok_shop}    ${order_id}           pick_up_type=2    #Tự mang hàng đến bưu cục
    Chờ đến khi đơn hàng về theo tab                            ${order_id}       processed
    #### Đang gặp lỗi không chuyển được đơn qua tab đã xử lý

[Tiktok] Tab xử lý đơn - Đã xử lý - Đơn tiktok - Sẵn sàng giao
    [Tags]     KOL-KOL-15103    smoke    api-mobile    dev    tiktok
    Kiểm tra hàng hóa KV đã được tạo                            15329TIKTOK368DH đơn hàng mobile TIKTOK        ${ma_hh_kv}
    Kiểm tra hàng hóa đã mapping đúng sản phẩm                  ${ma_hh_kv}                             ${sku_hh_san}
    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn       ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok mobile                              ${ma_hh_kv}
    Cập nhật đơn đặt hàng tiktok qua API                        ${tiktok_shop}          ${ma_hh_kv}       ${order_id}     order_status=112
    Chờ đến khi đơn hàng về theo tab                            ${order_id}       processed
    Kiểm tra chi tiết đơn hàng                                  ${order_id}       processed       "PosOnlineStatus":1     #trạng thái chưa sẵn sàng giao
    Click Sẵn sàng giao cho đơn hàng Tiktok tại tab đã xử lý    ${order_id}
    Kiểm tra chi tiết đơn hàng                                  ${order_id}       processed       "OrderProcess":2    #trạng thái sẵn sàng giao

[Tiktok] tab xử lý đơn - đã giao - chi tiết đơn hàng tiktok
    [Tags]    KOL-15250     smoke    api-mobile    dev    tiktok
    Kiểm tra hàng hóa KV đã được tạo                            15329TIKTOK368DH đơn hàng mobile TIKTOK        ${ma_hh_kv}
    Kiểm tra hàng hóa đã mapping đúng sản phẩm                  ${ma_hh_kv}                             ${sku_hh_san}
    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn       ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok mobile                              ${ma_hh_kv}
    Cập nhật đơn đặt hàng tiktok qua API                        ${tiktok_shop}          ${ma_hh_kv}       ${order_id}     order_status=112
    Chờ đến khi đơn hàng về theo tab                            ${order_id}         processed
    Cập nhật đơn đặt hàng tiktok qua API                        ${tiktok_shop}          ${ma_hh_kv}       ${order_id}     order_status=121
    Call webhook tiktok                                         ${order_id}             ${tiktok_shop}
    #Tab đang giao
    Chờ đến khi đơn hàng về theo tab                            ${order_id}         shipping
    Kiểm tra chi tiết đơn hàng                                  ${order_id}         shipping    "Status":"IN_TRANSIT"
    # tab đã giao
    Cập nhật đơn đặt hàng tiktok qua API                        ${tiktok_shop}          ${ma_hh_kv}       ${order_id}       order_status=122
    Call webhook tiktok                                         ${order_id}             ${tiktok_shop}
    Kiểm tra chi tiết đơn hàng                                  ${order_id}         shipped   "Status":"DELIVERED"

[Tiktok] tab xử lý đơn - đã hủy - chi tiết đơn hàng Tiktok
    [Tags]     KOL-15218     smoke    api-mobile    dev    tiktok
    Kiểm tra hàng hóa KV đã được tạo                            15329TIKTOK368DH đơn hàng mobile TIKTOK        ${ma_hh_kv}
    Kiểm tra hàng hóa đã mapping đúng sản phẩm                  ${ma_hh_kv}                             ${sku_hh_san}
    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn       ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok mobile                              ${ma_hh_kv}
    Chờ đến khi đơn hàng về theo tab                            ${order_id}         unprocessed
    Kiểm tra chi tiết đơn hàng                                  ${order_id}         unprocessed        "Status":"AWAITING_SHIPMENT"
    # Tab đã hủy
    Cập nhật đơn đặt hàng tiktok qua API                        ${tiktok_shop}          ${ma_hh_kv}       ${order_id}       order_status=140
    Call webhook tiktok                                         ${order_id}             ${tiktok_shop}
    Chờ đến khi đơn hàng về theo tab                            ${order_id}         to-cancel
    Kiểm tra chi tiết đơn hàng                                  ${order_id}         to-cancel   "Status":"CANCELLED"