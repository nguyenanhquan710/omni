*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           thiet_lap_ket_noi_kw.robot
Resource           tao_don_dat_hang_kw.robot
Resource           ../../../../Api/import.robot

Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}         ${ten_san_pham_tren_kv}

*** Variables ***

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

*** Test Cases ***
Kiểm tra đồng bộ đơn hàng khi thiết lập trên màn hình Pos Online
    [Tags]    KOL-14304
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok       sync_order_formula=0
    Mapping hàng hóa trên Pos online                           ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}       ${ma_sp_kv}
    Tạo đơn đặt hàng tiktok                                    ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                       ${sp_emei_san}          ${tiktok_shop}            ${order_id}     order_status=112
    Call webhook tiktok                                        ${order_id}             ${tiktok_shop}            112
    Chờ đến khi đơn hàng tạo thành công                        ${order_id}
    Kiểm tra Lịch sử đồng bộ

Kiểm tra đồng bộ đơn hàng khi tắt thiết lập đồng bộ đơn hàng trên màn hình Pos
    [Tags]    KOL-14305
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok       False
    Mapping hàng hóa trên Pos online                           ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}       ${ma_sp_kv}
    Tạo đơn đặt hàng tiktok                                    ${list_sku_san_pham}
    Kiểm tra đơn hàng không tồn tại trong danh sách đặt hàng   ${order_id}

Kiểm tra thiết lập BẬT " Tự động chọn lô date khi tạo hóa đơn " khi thao tác trên màn hình POS
    [Tags]    KOL-14306
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_sp_lo_date_kv}       ${sp_lo_date_kv}
    Lấy thông tin cấu hình thiết lập                        tiktok
    Bật/Tắt đồng bộ đơn hàng                                tiktok                  auto_sync_batch_expire=${True}
    Tạo đơn đặt hàng tiktok                                 ${sp_lo_date_san}
#    Cập nhật đơn đặt hàng tiktok qua API                       ${sp_emei_san}          ${tiktok_shop}            ${order_id}     order_status=112
#    Call webhook tiktok                                        ${order_id}             ${tiktok_shop}            112
