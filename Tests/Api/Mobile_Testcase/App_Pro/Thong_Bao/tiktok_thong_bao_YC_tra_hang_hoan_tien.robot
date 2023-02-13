*** Settings ***
Resource                        ../../../../../Tests/Api/Pos_Online/Tiktok/tao_don_dat_hang_kw.robot
Suite Setup         Login qua API


*** Variables ***
${ma_hh_kv}                     taodhtiktok473re3r1
${ten_hh_kv}                    taodhtiktok473re3r1 Tạo đơn đặt hàng sàn tiktok
@{list_sku_san_pham}            SP9555557636

*** Test Cases ***
Check thông báo hiển thị ở app
    [Tags]    KOL-17540   smoke    system    mobile-api    pro    dev
    Kiểm tra hàng hóa KV đã được tạo                                        ${ma_hh_kv}     ${ten_hh_kv}
    Lấy thông tin cấu hình thiết lập                                        tiktok
    Bật đồng bộ tồn                                                         tiktok       1
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok                ${tiktok_shop}     ${list_sku_san_pham}[0]     ${ma_hh_kv}
    Tạo đơn đặt hàng Tiktok                                                 ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                                    ${list_sku_san_pham}    ${tiktok_shop}          ${order_id}     order_status=112
    Call webhook tiktok                                                     ${order_id}             ${tiktok_shop}
    Kiểm tra đơn hàng tiktok trong DS đã xử lý                              ${order_id}
    Tạo đơn trả hàng hoàn tiền sàn Tiktok                                   ${order_id}             1


*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}