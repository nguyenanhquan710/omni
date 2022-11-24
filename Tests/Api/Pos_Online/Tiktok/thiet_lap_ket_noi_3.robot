*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           Keyword/thiet_lap_ket_noi_kw.robot
Resource           Keyword/tao_don_dat_hang_kw.robot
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
    [Tags]    KOL-14304     pos-api    system     dev       tiktok
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok       sync_order_formula=0
    Mapping hàng hóa trên Pos online                           ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}       ${ma_sp_kv}
    Tạo đơn đặt hàng tiktok                                    ${list_sku_san_pham}
    Cập nhật đơn đặt hàng tiktok qua API                       ${list_sku_san_pham}          ${tiktok_shop}            ${order_id}     order_status=112
    Call webhook tiktok                                        ${order_id}             ${tiktok_shop}            112
    Chờ đến khi đơn hàng tạo thành công                        ${order_id}
    Kiểm tra Lịch sử đồng bộ                                   Tạo đơn đặt hàng: DHTTS_${order_id} từ đơn đặt hàng ${order_id} trên Tiktok

Kiểm tra đồng bộ đơn hàng khi tắt thiết lập đồng bộ đơn hàng trên màn hình Pos
    [Tags]    KOL-14305     pos-api    system     dev       tiktok
    Lấy thông tin cấu hình thiết lập                           tiktok
    Bật/Tắt đồng bộ đơn hàng                                   tiktok       False
    Mapping hàng hóa trên Pos online                           ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}       ${ma_sp_kv}
    Tạo đơn đặt hàng tiktok                                    ${list_sku_san_pham}
    Kiểm tra đơn hàng không tồn tại trong danh sách đặt hàng   ${order_id}

Kiểm tra thiết lập BẬT " Tự động chọn lô date khi tạo hóa đơn " khi thao tác trên màn hình POS
    [Tags]    KOL-14306     pos-api    system     dev       tiktok
    Kiểm tra hàng hóa lodate KV đã được tạo                     ${ma_sp_lo_date_kv}       ${sp_lo_date_kv}
    Mapping hàng hóa trên Pos online                            ${tiktok_shop}          ${sp_lo_date_san}[0]       ${ma_sp_lo_date_kv}
    Lấy thông tin cấu hình thiết lập                            tiktok
    Bật/Tắt đồng bộ đơn hàng                                    tiktok                  auto_sync_batch_expire=${True}
    Tạo đơn đặt hàng tiktok                                     ${sp_lo_date_san}
    Cập nhật đơn đặt hàng tiktok qua API                        ${sp_lo_date_san}       ${tiktok_shop}            ${order_id}     order_status=112
    Call webhook tiktok                                         ${order_id}             ${tiktok_shop}            112
    Chờ đến khi hóa đơn tạo thành công                          ${order_id}
    Kiểm tra Lịch sử đồng bộ                                    Tạo đơn đặt hàng: HDTTS_${order_id} (cho đơn đặt hàng DHTTS_${order_id})

Kiểm tra thiết lập TẮT "Tự động chọn lô date khi tạo hóa đơn" khi thao tác trên màn hình POS
    [Tags]    KOL-14307     pos-api    system     dev       tiktok
    Kiểm tra hàng hóa lodate KV đã được tạo                     ${ma_sp_lo_date_kv}     ${sp_lo_date_kv}
    Mapping hàng hóa trên Pos online                            ${tiktok_shop}          ${sp_lo_date_san}[0]       ${ma_sp_lo_date_kv}
    Lấy thông tin cấu hình thiết lập                            tiktok
    Bật/Tắt đồng bộ đơn hàng                                    tiktok                  auto_sync_batch_expire=${False}
    Tạo đơn đặt hàng tiktok                                     ${sp_lo_date_san}
    Cập nhật đơn đặt hàng tiktok qua API                        ${sp_lo_date_san}       ${tiktok_shop}            ${order_id}     order_status=112
    Call webhook tiktok                                         ${order_id}             ${tiktok_shop}            112
    Chờ đến khi hóa đơn xuất hiện trên danh sách lỗi            HDTTS_${order_id}       ${ma_sp_lo_date_kv}: chưa xác định Lô/date để tạo hóa đơn;
    Kiểm tra Lịch sử đồng bộ                                    Tạo hóa đơn KHÔNG thành công: HDTTS_${order_id} (cho đơn đặt hàng DHTTS_${order_id})

Kiểm tra đồng bộ tồn kho + giá bán hàng hóa khi thiết lập trên màn hình Pos
    [Tags]    KOL-14308     pos-api    system     dev       tiktok
    Lấy thông tin cấu hình thiết lập                            tiktok
    Bật đồng bộ tồn                                             tiktok    2
    Lấy thông tin cấu hình thiết lập                            tiktok
    Bật đồng bộ giá                                             tiktok
    Mapping hàng hóa trên Pos online                            ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}     ${ma_sp_kv}
    Thay đổi giá sản phẩm KV                                    ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên tiktok thông qua API              ${tiktok_shop}      ${gia_ban}       ${ma_SKU_san_pham_tren_san}
    Thay đổi tồn của sản phẩm Pos Online                        ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên tiktok qua API khi đồng bộ theo tồn kho - đặt hàng          ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}    ${ma_sp_kv}     ${ton_moi}
