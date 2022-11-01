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

#case liên kết 1-n
${ten_san_pham_tren_san_1}                    búp bê cute - màu trắng
${ma_SKU_san_pham_tren_san_1}                 ZINZIN03

*** Test Cases ***
Kiểm tra icon "Thiết lập tính năng"
    [Tags]    KOL-13935
    Lấy thông tin cấu hình thiết lập tính năng tiktok posonline
    Bật/Tắt đồng bộ đơn hàng tiktok posonline                        tiktok    ${False}    ${False}    ${False}
    Kiểm tra hiển thị đúng các setting đã thiết lập ở bên Pos        tiktok

Kiểm tra liên kết hàng hóa tại từng kết nối 1-1
    [Tags]    KOL-13936
    Lấy thông tin cấu hình thiết lập tính năng tiktok posonline
    Bật/Tắt đồng bộ đơn hàng tiktok posonline                           tiktok    ${False}    ${False}    ${False}
    Mapping hàng hóa trên Pos online                                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}     ${ma_sp_kv}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết      ${ma_SKU_san_pham_tren_san}    ${ma_sp_kv}
    Check liên kết 1 - n tại thông tin liên kết kênh bán tại danh mục hàng hóa          ${ma_hh_kv}         "ProductName":"${ten_san_pham_tren_san}"
    Kiểm tra đồng bộ giá trên tiktok thông qua API                      ${tiktok_shop}      ${gia_sp_kv}    ${ma_SKU_san_pham_tren_san}
    Thay đổi tồn của sản phẩm                                           ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên tiktok thông qua API                  ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}
    Kiểm tra Lịch sử đồng bộ                                            ${ma_sp_kv} thành công: SL sẵn bán: ${ton_moi}

Kiểm tra liên kết hàng hóa tại từng kết nối 1-n
    [Tags]    KOL-12345
#    Lấy thông tin cấu hình thiết lập tính năng tiktok posonline
#    Bật/Tắt đồng bộ đơn hàng tiktok posonline                           tiktok    ${False}    ${False}    ${False}
    Tạo biến hàng hóa cho sp trùng sku và sp KV                         ${ma_SKU_san_pham_tren_san}     ${ma_sp_kv}         ${ten_san_pham_tren_kv}
#    Mapping hàng hóa trên Pos online                                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}     ${ma_sp_kv}
#    Mapping hàng hóa trên Pos online                                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san_1}     ${ma_sp_kv}
#    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết      ${ma_SKU_san_pham_tren_san}    ${ma_sp_kv}
#    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết      ${ma_SKU_san_pham_tren_san_1}    ${ma_sp_kv}
#check liên kết 1-n trên danh mục hh đang lỗi ko hiển thị, đang chờ dev build trên staging
#    Check liên kết 1 - n tại thông tin liên kết kênh bán tại danh mục hàng hóa          ${ma_sp_kv}         "ProductName":"${ten_san_pham_tren_san}"    "ProductName":"${ten_san_pham_tren_san_1}"
    #check đồng bộ hh_san_1
#    Kiểm tra đồng bộ giá trên tiktok thông qua API                      ${tiktok_shop}      ${gia_sp_kv}    ${ma_SKU_san_pham_tren_san}
#    Lấy tồn kho HH KV                                                   ${ma_sp_kv}
#    #check đồng bộ hh_san_2
#    Kiểm tra đồng bộ giá trên tiktok thông qua API                      ${tiktok_shop}      ${gia_sp_kv}    ${ma_SKU_san_pham_tren_san_1}
#    Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn                  ${ton_kho}
#    Lấy Item ID của sản phẩm                                            ${sku_hh_san}
#    Lấy Item ID của sản phẩm                                            ${sku_hh_san}
#    Kiểm tra đồng bộ Tồn trên Tiktok bằng parent item id                ${tiktok_shop}      ${sl_ton}    ${parent_item_id_1}    ${parent_item_id_2}