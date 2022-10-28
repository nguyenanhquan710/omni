*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           thiet_lap_ket_noi_kw.robot

Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}         ${ten_san_pham_tren_kv}
*** Variables ***
${ten_san_pham_tren_san}                      bánh bích quy - tím - Standard
${ma_SKU_san_pham_tren_san}                   SP9555557633
${ma_sp_kv}                                   SP9555557756
${ten_san_pham_tren_kv}                       auto_tittok_pos
${gia_sp_kv}                                  1000

*** Test Cases ***
Kiểm tra icon "Thiết lập tính năng"
    [Tags]    KOL-13935
    Lấy thông tin cấu hình thiết lập tính năng tiktok posonline
    Bật/Tắt đồng bộ đơn hàng tiktok posonline       tiktok    ${False}    ${False}    ${False}
    Kiểm tra hiển thị đúng các setting đã thiết lập ở bên Pos        tiktok

Kiểm tra liên kết hàng hóa tại từng kết nối 1-1
    [Tags]    KOL-13936
    Mapping hàng hóa trên Pos online                                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}     ${ma_sp_kv}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết      ${ma_SKU_san_pham_tren_san}    ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên tiktok thông qua API                      ${tiktok_shop}      ${gia_sp_kv}    ${ma_SKU_san_pham_tren_san}
    Thay đổi tồn của sản phẩm                                           ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên tiktok thông qua API                  ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}
    Kiểm tra Lịch sử đồng bộ                                            ${ma_sp_kv} thành công: SL sẵn bán: ${ton_moi}