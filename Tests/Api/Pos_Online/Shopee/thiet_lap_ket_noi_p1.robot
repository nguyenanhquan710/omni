*** Settings ***
Resource           ../../../../Tests/Api/Pos_Online/Shopee/Keyword/thiet_lap_ket_noi_kw.robot

Suite Setup        Login qua API

*** Test Cases ***
[Shopee] Kiểm tra liên kết hàng hóa tại từng kết nối 1-1
    [Tags]
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}          ${sku_sp_shopee_1}
    Kiểm tra hàng hóa KV đã được tạo                        ${ma_hh_kv_1}           ${ten_hh_kv_1}
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}          ${sku_sp_shopee_1}     ${ma_hh_kv_1}
    [Teardown]     Hủy kết nối giữa hh sàn và Kv nếu có     ${sku_sp_shopee_1}

Kiểm tra danh sách đặt hàng lỗi với lỗi hàng hóa chưa liên kết
    [Tags]
    Lấy thông tin hàng hóa sàn shopee                       ${sku_sp_shopee_1}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_1}
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos                       ${list_sku_san_pham}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
    Kiểm tra danh sách đơn hàng lỗi                         ${shopee_Shop}      ${ma_dh}
    ...     Hàng hóa ${ten_hh_san} - Item variation name (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Liên kết hàng hóa sàn và Kv pos bằng item id            ${shopee_Shop}     ${item_id}     ${ma_hh_kv_1}
    Đồng bộ lại đơn hàng lỗi                                ${ma_dh}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi         ${ma_dh}

[Shopee] Kiểm tra bộ lọc Liên kết hàng hóa tại từng kết nối
    [Tags]
    Kiểm tra bộ lọc hàng hóa Tất cả
    Kiểm tra bộ lọc hàng hóa Đã liên kết
    Kiểm tra bộ lọc hàng hóa Chưa liên kết

[Shopee] Kiểm tra DS đặt hàng lỗi với hàng hóa không đủ tồn
    [Tags]
    Kiểm tra hàng hóa KV đã được tạo                        POShhkoTON87w8      hh tạo đơn hàng khi không đủ tồn pos-api 1
    update product thr api                                  pro     POShhkoTON87w8    none     none      0
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_2}
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}      ${sku_sp_shopee_2}     POShhkoTON87w8
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos                       ${list_sku_san_pham_2}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
    Kiểm tra danh sách đơn hàng lỗi                         ${shopee_Shop}      ${ma_dh}
    update product thr api                                  pro     POShhkoTON87w8    none     none      5
    Đồng bộ lại đơn hàng lỗi                                ${ma_dh}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi         ${ma_dh}

[Shopee] Kiểm tra xóa đơn đặt hàng lỗi trong DS
    [Tags]
    Lấy thông tin hàng hóa sàn shopee                       ${sku_sp_shopee_1}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_1}
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos                       ${list_sku_san_pham}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
    Kiểm tra danh sách đơn hàng lỗi                         ${shopee_Shop}      ${ma_dh}
    ...     Hàng hóa ${ten_hh_san} - Item variation name (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Xóa đơn hàng lỗi ra khỏi Danh sách đơn đặt hàng lỗi     ${shopee_shop}      ${ma_dh}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi         ${ma_dh}

[Shopee] Kiểm tra DS hóa đơn lỗi với hàng hóa lô date
    [Tags]
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_hh_lodate_1}       ${ten_hh_lodate_1}
    Lấy thông tin cấu hình thiết lập                        shopee
    # Bật tự động chọn lodate khi tạo hóa đơn đối với hàng lodate    auto_sync_batch_expire=${False}
    Bật/Tắt đồng bộ đơn hàng                                shopee       auto_sync_batch_expire=${False}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_1}
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}      ${sku_sp_shopee_1}     ${ma_hh_lodate_1}
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos                        ${list_sku_san_pham}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
