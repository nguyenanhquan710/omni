*** Settings ***
Resource           ../../../../Tests/Api/Pos_Online/Shopee/Keyword/thiet_lap_ket_noi_kw.robot

Suite Setup        Login qua API

*** Variables ***
${sku_sp_shopee_1}              shopee10002021z
${ma_hh_kv_1}                   shopee10002021zKVgsh
${ten_hh_kv_1}                  hàng test pos shopee liên kết 1 - 1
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
    Tạo đơn đặt hàng trên sàn shopee                        ${list_sku_san_pham}         ${list_so_luong_san_pham}      ${list_gia_san_pham}
    Kiểm tra danh sách đơn hàng lỗi                         ${shopee_Shop}      ${ma_dh}
    ...     Hàng hóa ${ten_hh_san} - Item variation name (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Liên kết hàng hóa sàn và Kv pos bằng item id            ${shopee_Shop}     ${item_id}     ${ma_hh_kv_1}
    Đồng bộ lại đơn hàng lỗi                                ${ma_dh}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi         ${ma_dh}