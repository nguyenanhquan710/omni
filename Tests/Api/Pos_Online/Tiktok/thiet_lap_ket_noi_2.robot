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
[Tiktok] Kiểm tra danh sách đặt hàng lỗi với lỗi hàng hóa chưa liên kết
    [Tags]    KOL-14296    pos-api    system     dev       tiktok
    Lấy thông tin cấu hình thiết lập                        tiktok
    Bật/Tắt đồng bộ đơn hàng                                tiktok
    Lấy thông tin hàng hóa sàn Tiktok                   1729443314904434925
    Kiểm tra và hủy liên kết hh đối với sp trên sàn     ${ma_SKU_san_pham_tren_san}
    Tạo đơn đặt hàng tiktok                             ${list_sku_san_pham}
    Kiểm tra đơn hàng trong danh sách lỗi Pos Online    ${order_id}      Hàng hóa ${ten_hh_san} - ${ma_SKU_san_pham_tren_san} (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Mapping hàng hóa trên Pos online                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}       ${ma_sp_kv}
    Đồng bộ lại đơn hàng lỗi                            ${order_id}
    Chờ đến khi đơn hàng tạo thành công                 ${order_id}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi Pos Online     ${order_id}

[Tiktok] Kiểm tra DS đặt hàng lỗi với hàng hóa không đủ tồn
    [Tags]    KOL-14297    pos-api    system     dev       tiktok
    Lấy thông tin cấu hình thiết lập                        tiktok
    Bật/Tắt đồng bộ đơn hàng                                tiktok
    Kiểm tra nhà cung cấp đã được tạo                   Rau sạch vietgab
    Mapping hàng hóa trên Pos online                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}       ${ma_sp_kv}
    Thay đổi tồn của sản phẩm Pos Online                ${ma_sp_kv}     0
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho          ${false}
    Tạo đơn đặt hàng tiktok                             ${list_sku_san_pham}
    Kiểm tra đơn hàng trong danh sách lỗi Pos Online    ${order_id}      ${ten_san_pham_tren_kv}: Đặt hàng quá số lượng cho phép
    Tính số lượng hàng cần nhập theo số lượng khách đã đặt hàng         ${ma_sp_kv}
    Nhập hàng cho sản phẩm KV                           ${ma_sp_kv}     Rau sạch vietgab    ${so_luong_can_nhap}
    Đồng bộ lại đơn hàng lỗi                            ${order_id}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi Pos Online          ${order_id}

[Tiktok] Kiểm tra xóa đơn đặt hàng lỗi trong DS
    [Tags]    KOL-14298    pos-api    system     dev       tiktok
    Lấy thông tin cấu hình thiết lập                        tiktok
    Bật/Tắt đồng bộ đơn hàng                                tiktok
    Kiểm tra và hủy liên kết hh đối với sp trên sàn             ${ma_SKU_san_pham_tren_san}
    Tạo đơn đặt hàng tiktok                                     ${list_sku_san_pham}
    Kiểm tra đơn hàng trong danh sách lỗi Pos Online            ${order_id}
    Xóa đơn hàng lỗi ra khỏi Danh sách đơn đặt hàng lỗi         ${order_id}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi Pos Online  ${order_id}
    Kiểm tra Lịch sử đồng bộ                                    Xóa đơn hàng: DHTTS_${order_id} của gian hàng ${RETAILER_NAME} trên sàn An95 Store khỏi danh sách đồng bộ đặt hàng lỗi.

[Tiktok] Kiểm tra DS hóa đơn lỗi với hàng hóa lô date
    [Tags]    KOL-14299    pos-api    system     dev       tiktok
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_sp_lo_date_kv}       ${sp_lo_date_kv}
    Lấy thông tin cấu hình thiết lập                        tiktok
    Bật/Tắt đồng bộ đơn hàng                                tiktok                  auto_sync_batch_expire=${False}
    Mapping hàng hóa trên Pos online                        ${tiktok_shop}          ${sp_lo_date_san}[0]       ${ma_sp_lo_date_kv}
    Tạo đơn đặt hàng tiktok                                 ${sp_lo_date_san}
    Cập nhật đơn đặt hàng tiktok qua API                    ${sp_lo_date_san}       ${tiktok_shop}            ${order_id}     order_status=112
    Call webhook tiktok                                     ${order_id}             ${tiktok_shop}          112
    Chờ đến khi hóa đơn xuất hiện trên danh sách lỗi        HDTTS_${order_id}       ${ma_sp_lo_date_kv}: chưa xác định Lô/date để tạo hóa đơn;
    Lấy thông tin cấu hình thiết lập                        tiktok
    Bật/Tắt đồng bộ đơn hàng                                tiktok                  auto_sync_batch_expire=${True}
    Đồng bộ lại hóa đơn lodate lỗi                          HDTTS_${order_id}       1
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               ${order_id}

[Tiktok] Kiểm tra DS hóa đơn lỗi với hàng hóa imei
    [Tags]    KOL-14300    pos-api    system     dev       tiktok
    Lấy thông tin cấu hình thiết lập                        tiktok
    Bật/Tắt đồng bộ đơn hàng                                tiktok
    Kiểm tra hàng hóa imei KV đã được tạo                   ${ma_sp_emei_kv}      ${sp_imei_kv}           auto_test         10000
    Mapping hàng hóa trên Pos online                        ${tiktok_shop}        ${sp_emei_san}[0]       ${ma_sp_emei_kv}
    Tạo đơn đặt hàng tiktok                                 ${sp_emei_san}
    Cập nhật đơn đặt hàng tiktok qua API                    ${sp_emei_san}         ${tiktok_shop}            ${order_id}     order_status=112
    Call webhook tiktok                                     ${order_id}            ${tiktok_shop}              112
    Chờ đến khi hóa đơn xuất hiện trên danh sách lỗi        ${order_id}            ${ma_sp_emei_kv}: chưa được chọn Serial/IMEI để tạo hóa đơn;
    Đồng bộ lại hóa đơn imei lỗi                            HDTTS_${order_id}
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               ${order_id}

[Tiktok] Kiểm tra hóa đơn lỗi với hàng hóa không đủ tồn
    [Tags]    KOL-14301    pos-api    system     dev       tiktok
    Kiểm tra nhà cung cấp đã được tạo                   Rau sạch vietgab
    Bật Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho        ${False}
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho          AllowOrderWhenOutStock=${True}     AllowSellWhenOrderOutStock=${False}
    #
    Kiểm tra hàng hóa KV đã được tạo                    14301POSnoStock      14301 đơn lỗi với hh ko tồn tiktok
    Thay đổi tồn của sản phẩm Pos Online                14301POSnoStock     1000
    Mapping hàng hóa trên Pos online                    ${tiktok_shop}                      ${ma_SKU_san_pham_tren_san_02}       14301POSnoStock
    #
    Tạo đơn đặt hàng tiktok                             ${list_sku_san_pham_02}
    Chờ đến khi đơn hàng tạo thành công                 DHTTS_${order_id}
    Thay đổi tồn của sản phẩm Pos Online                14301POSnoStock     0
    Cập nhật đơn đặt hàng tiktok qua API                ${list_sku_san_pham_02}          ${tiktok_shop}            ${order_id}     order_status=112
    Call webhook tiktok                                 ${order_id}                          ${tiktok_shop}             112
    Chờ đến khi hóa đơn xuất hiện trên danh sách lỗi    ${order_id}                     Không đủ số lượng tồn kho cho sản phẩm 14301 đơn lỗi với hh ko tồn tiktok
    Tính số lượng hàng cần nhập theo số lượng khách đã đặt hàng                         14301POSnoStock
    Nhập hàng cho sản phẩm KV                           14301POSnoStock     Rau sạch vietgab    ${so_luong_can_nhap}
    Đồng bộ lại danh sách hóa đơn lỗi                   HDTTS_${order_id}
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi           ${order_id}
    [Teardown]     run keyword and ignore error         Bật Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho        ${True}

[Tiktok] Kiểm tra hóa đơn lỗi với hàng hóa chưa liên kết
    [Tags]    KOL-14302    pos-api    system     dev       tiktok
    Lấy thông tin hàng hóa sàn Tiktok                   ${ma_SKU_san_pham_tren_san}
    Mapping hàng hóa trên Pos online                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}       ${ma_sp_kv}
    Tạo đơn đặt hàng tiktok                             ${list_sku_san_pham}
    Chờ đến khi đơn hàng tạo thành công                 ${order_id}
    Kiểm tra và hủy liên kết hh đối với sp trên sàn     ${ma_SKU_san_pham_tren_san}
    Cập nhật đơn đặt hàng tiktok qua API                ${list_sku_san_pham}          ${tiktok_shop}            ${order_id}     order_status=112
    Call webhook tiktok                                 ${order_id}                          ${tiktok_shop}             112
    Chờ đến khi hóa đơn xuất hiện trên danh sách lỗi    ${order_id}
    ...    Hàng hóa ${ten_hh_san} - ${ma_SKU_san_pham_tren_san} (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Thay đổi tồn của sản phẩm Pos Online                ${ma_sp_kv}     1000
    Mapping hàng hóa trên Pos online                    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}       ${ma_sp_kv}
    Đồng bộ lại danh sách hóa đơn lỗi                   HDTTS_${order_id}
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi           ${order_id}

[Tiktok] Kiểm tra xóa hóa đơn lỗi
    [Tags]    KOL-14303    pos-api    system     dev       tiktok
    Kiểm tra hàng hóa imei KV đã được tạo                   ${ma_sp_emei_kv}      ${sp_imei_kv}           auto_test         10000
    Mapping hàng hóa trên Pos online                        ${tiktok_shop}        ${sp_emei_san}[0]       ${ma_sp_emei_kv}
    Tạo đơn đặt hàng tiktok                                 ${sp_emei_san}
    Cập nhật đơn đặt hàng tiktok qua API                    ${sp_emei_san}          ${tiktok_shop}            ${order_id}     order_status=112
    Call webhook tiktok                                     ${order_id}             ${tiktok_shop}          112
    Chờ đến khi hóa đơn xuất hiện trên danh sách lỗi        ${order_id}
    Xóa hóa đơn ra khỏi Danh sách hóa đơn lỗi               ${order_id}
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               ${order_id}
    Kiểm tra Lịch sử đồng bộ                                Xóa đơn hàng: DHTTS_${order_id} của gian hàng ${RETAILER_NAME} trên sàn An95 Store khỏi danh sách đồng bộ đặt hàng lỗi.
