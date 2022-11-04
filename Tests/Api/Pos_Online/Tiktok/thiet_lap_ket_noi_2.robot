*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           thiet_lap_ket_noi_kw.robot
Resource           tao_don_dat_hang_kw.robot

Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}         ${ten_san_pham_tren_kv}

*** Variables ***
${ten_san_pham_tren_san}                      bánh bích quy - tím - Standard
${ma_SKU_san_pham_tren_san}                   SP9555557633
${ma_sp_kv}                                   SP9555557756
${ten_san_pham_tren_kv}                       auto_tittok_pos
${gia_sp_kv}                                  1000
@{list_sku_san_pham}                          SP9555557633
#case liên kết 1-n
${ten_san_pham_tren_san_1}                    búp bê cute - màu trắng
${ma_SKU_san_pham_tren_san_1}                 ZINZIN03

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

*** Test Cases ***
Kiểm tra danh sách đặt hàng lỗi với lỗi hàng hóa chưa liên kết
    [Tags]    KOL-14296
#    Kiểm tra và hủy liên kết hh đối với sp trên sàn     ${ma_SKU_san_pham_tren_san}
    Tạo đơn đặt hàng tiktok                             ${list_sku_san_pham}
#    Kiểm tra đơn hàng trong danh sách lỗi Pos Online    ${order_id}
#    Mapping hàng hóa trên Pos online                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}       ${ma_sp_kv}
#    Đồng bộ lại đơn hàng lỗi                            ${ma_dh_kv}
#    ${product_name}                      Get product name in Tiktok by product code thr API           ${tiktok_shop}    ${ma_SKU_san_pham_tren_san}