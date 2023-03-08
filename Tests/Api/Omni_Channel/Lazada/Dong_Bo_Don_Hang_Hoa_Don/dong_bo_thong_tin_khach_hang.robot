*** Settings ***
Resource                                tao_hoa_don_hh_thuong_kw.robot
Suite Setup                             Login qua API
*** Variables ***
@{lst_sku_hh_san}                       SP37964503
@{list_don_gia_san_pham}                112000
${ma_hh_kv}                             18866order848rhh
${ten_hh_kv}                            18866 Tắt đồng bộ tt kh lazada
*** Test Cases ***
[Lazada] Đồng bộ thông tin khách hàng khi tắt thông tin KH
    [Tags]     KOL-18866    lazada     system     dev   api    order
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}             ${ten_hh_kv}                gia_ban=${list_don_gia_san_pham}[0]
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Đồng bộ thông tin khách hàng                                    lazada                  ${False}
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                                      ${lst_sku_hh_san[0]}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                          ${lst_sku_hh_san[0]}        ${ma_hh_kv}
    Tạo đơn đặt hàng trên sàn lazada                                ${lst_sku_hh_san}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng sau khi tắt thông tin KH            ${ma_dh_kv}     "CustomerId"     "Code":"KHLZD${ma_dh}"    "Name":"${ten_kh} "    "ContactNumber":"${ten_kh}"
    Chuyển trạng thái đơn hàng                                      ${lst_sku_hh_san}       ${list_don_gia_san_pham}     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}             Đang xử lý
    Kiểm tra thông tin hóa đơn sau khi tắt thông tin KH             ${ma_hd_kv}      "CustomerId"     "Code":"KHLZD${ma_dh}"    "Name":"${ten_kh} "    "ContactNumber":"${ten_kh}"
    [Teardown]     Đồng bộ thông tin khách hàng                                    lazada                  ${True}

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship
    [Tags]     	KOL-1653  lazada     smoke     dev   api    order    system
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_kv}             ${ten_hh_kv}                gia_ban=${list_don_gia_san_pham}[0]
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Đồng bộ thông tin khách hàng                                    lazada                  ${True}
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                                      ${lst_sku_hh_san[0]}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                          ${lst_sku_hh_san[0]}        ${ma_hh_kv}
    Tạo đơn đặt hàng trên sàn lazada                                ${lst_sku_hh_san}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${lst_sku_hh_san}       ${list_don_gia_san_pham}     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}             Đang xử lý
    Kiểm tra thông tin hóa đơn                                      ${ma_hd_kv}
    [Teardown]     Đồng bộ thông tin khách hàng                                    lazada                  ${True}