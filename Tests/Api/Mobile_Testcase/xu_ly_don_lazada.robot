*** Settings ***
Resource                xu_ly_don_lazada_kw.robot

Test Setup     Set bearer token cho testcase mobile
*** Variables ***
${sku_hh_san}                   11026164
${ma_hh_kv}                     47d5dhlazada
${ten_hh_kv}                    Tạo đơn mobile lazada ${ma_hh_kv}
*** Test Cases ***
[Lazada] Tab xử lý đơn - Đã xử lý - Đơn Lazada - chi tiết đơn - sẵn sàng giao
    [Tags]     KOL-15125    dev     api-mobile    lazada    smoke    system
    Kiểm tra hàng hóa KV đã được tạo                        ${ma_hh_kv}             Tạo đơn mobile lazada ${ma_hh_kv}
    Kiểm tra hàng hóa đã mapping đúng sản phẩm              ${ma_hh_kv}             ${sku_hh_san}
    Tạo đơn đặt hàng trên sàn Lazada                        ${ma_hh_kv}             pending
    Kiểm tra đơn hàng tại tab chưa xử lý                    ${order_number}
    Click Xác nhận đơn Lazada chưa xử lý                    ${order_number}
    Kiểm tra đơn hàng tại tab đã xử lý                      ${order_number}         "PosOnlineStatus":1
    Click sẵn sàng giao cho đơn hàng lazada tại tab đã xứ lý                        ${order_number}
    Kiểm tra lại thông tin đơn hàng                         ${order_number}         processed           "PrintedAirwayBill":true

[Lazada] Tab xử lý đơn - Đã xử lý - Đơn Lazada - Sẵn sàng giao
    [Tags]     KOL-15119    dev     api-mobile    lazada    smoke    system
    Kiểm tra hàng hóa KV đã được tạo                        ${ma_hh_kv}             Tạo đơn mobile lazada ${ma_hh_kv}
    Kiểm tra hàng hóa đã mapping đúng sản phẩm              ${ma_hh_kv}             ${sku_hh_san}
    Tạo đơn đặt hàng trên sàn Lazada                        ${ma_hh_kv}             repacked
    Kiểm tra đơn hàng tại tab đã xử lý                      ${order_number}
#    Click Xác nhận đơn Lazada chưa xử lý                    ${order_number}
#    Kiểm tra đơn hàng tại tab đã xử lý                      ${order_number}         "PosOnlineStatus":1
#    Click sẵn sàng giao cho đơn hàng lazada tại tab đã xứ lý                        ${order_number}
#    Kiểm tra lại thông tin đơn hàng                         ${order_number}         processed           "PrintedAirwayBill":true

[Lazada] tab xử lý đơn - đã hủy - chi tiết đơn hàng lazada
    [Tags]     KOL-15119    dev     api-mobile    lazada    smoke    system

[Lazada] tab xử lý đơn - trả hàng/hoàn tiền - chi tiết đơn hàng lazada
    [Tags]    KOL-15215     dev     api-mobile    lazada    smoke    system
    Tạo đơn hàng trả hàng hoàn tiền      ${ma_hh_kv}     REQUEST_INITIATE
#    ${info}     ${resp}    Tạo đơn đặt hàng Lazada qua API     ${ma_hh_kv}       ready_to_ship