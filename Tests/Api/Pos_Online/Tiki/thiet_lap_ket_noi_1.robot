*** Settings ***
Resource           thiet_lap_ket_noi_kw.robot
Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}              ${ten_sp_kv}

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiki
    ${channel_id}     Get tiki channel id thr API      ${tiki_shop}
    set suite variable    ${channel_id}     ${channel_id}

*** Test Cases ***
Kiểm tra bộ lọc " Liên kết hàng hóa " tại từng kết nối
    [Tags]    KOL-14662     pos-api    system     dev     tiki
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki              ${SKU_sp_tren_san_tiki}     ${ma_sp_kv}
    Lấy danh sách đã liên kết hàng hóa Tiki
    Kiểm tra hàng hóa nằm trong danh sách đã liên kết hàng hóa          ${ma_sp_kv}
    Lấy danh sách chưa liên kết hàng hóa Tiki
    Kiểm tra hàng hóa không nằm trong danh sách chưa liên kết hàng hóa  ${ma_sp_kv}

Kiểm tra danh sách đặt hàng lỗi với lỗi hàng hóa chưa liên kết
    [Tags]    KOL-14665     pos-api    system     dev     tiki
    Kiểm tra chưa có liên kết hh đối với sp trên sàn              ${SKU_sp_tren_san_tiki}
    Tạo đơn đặt hàng trên sàn Tiki                                ${tiki_shop}    ${List_SKU_sp_tren_san_tiki}     ${list_ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Kiểm tra đơn hàng tiki trong danh sách lỗi                    ${ma_dh_kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki        ${SKU_sp_tren_san_tiki}     ${ma_sp_kv}
    Chờ và đồng bộ lại đơn hàng lỗi                               ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                           ${ma_dh_kv}

Kiểm tra DS đặt hàng lỗi với hàng hóa không đủ tồn
    [Tags]    KOL-14666     pos-api    system     dev     tiki
    Kiểm tra nhà cung cấp đã được tạo                                   Rau sạch vietgab
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki              ${SKU_sp_tren_san_tiki}     ${ma_sp_kv}
    Thay đổi tồn của sản phẩm Pos Online                                ${ma_sp_kv}     0
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                          ${false}
    Tạo đơn đặt hàng trên sàn Tiki                                      ${tiki_shop}    ${List_SKU_sp_tren_san_tiki}     ${list_ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Kiểm tra đơn hàng tiki trong danh sách lỗi                          ${ma_dh_kv}
    Tính số lượng hàng cần nhập theo số lượng khách đã đặt hàng         ${ma_sp_kv}
    Nhập hàng cho sản phẩm KV                                           ${ma_sp_kv}     Rau sạch vietgab    ${so_luong_can_nhap}
    Chờ và đồng bộ lại đơn hàng lỗi                                     ${ma_dh_kv}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi Pos Online          ${ma_dh_kv}

Kiểm tra xóa đơn đặt hàng lỗi trong DS
    [Tags]    KOL-14667     pos-api    system     dev     tiki
    Kiểm tra chưa có liên kết hh đối với sp trên sàn              ${SKU_sp_tren_san_tiki}
    Tạo đơn đặt hàng trên sàn Tiki                                ${tiki_shop}    ${List_SKU_sp_tren_san_tiki}     ${list_ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Kiểm tra đơn hàng tiki trong danh sách lỗi                    ${ma_dh_kv}
    Xóa đơn hàng lỗi ra khỏi Danh sách đơn đặt hàng lỗi           ${ma_dh_kv}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi Pos Online    ${ma_dh_kv}
#    Kiểm tra Lịch sử đồng bộ                                      Xóa đơn hàng: ${ma_dh_kv} của gian hàng ${RETAILER_NAME} trên sàn An95 Store khỏi danh sách đồng bộ đặt hàng lỗi.

Kiểm tra DS hóa đơn lỗi với hàng hóa lô date
    [Tags]    KOL-14668     pos-api    system     dev     tiki
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_sp_lo_date_kv}[0]       ${sp_lo_date_kv}[0]
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật/Tắt đồng bộ đơn hàng                                tiki                         auto_sync_batch_expire=${False}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki  ${SKU_sp_lo_date_san}[0]     ${ma_sp_lo_date_kv}[0]
    Tạo đơn đặt hàng trên sàn Tiki                          ${tiki_shop}    ${SKU_sp_lo_date_san}     ${ten_sp_lo_date_san}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Chuyển trạng thái đơn hàng                              ${get_ma_dh_tiki}                     picking
    Kiểm tra hóa đơn trong danh sách lỗi                    ${ma_hd_Kv}
    Lấy thông tin cấu hình thiết lập                        tiktok
    Bật/Tắt đồng bộ đơn hàng                                tiktok                  auto_sync_batch_expire=${True}
    Đồng bộ lại hóa đơn lodate lỗi                          ${ma_hd_Kv}       1

Kiểm tra DS hóa đơn lỗi với hàng hóa imei
    [Tags]    KOL-14669     pos-api    system     dev     tiki
    Kiểm tra hàng hóa imei KV đã được tạo                   ${ma_sp_emei_kv}[0]      ${sp_imei_kv}[0]           auto_test         10000
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki  ${SKU_sp_emei_san}[0]       ${ma_sp_emei_kv}[0]
    Tạo đơn đặt hàng trên sàn Tiki                          ${tiki_shop}    ${SKU_sp_emei_san}     ${ten_sp_emei_san}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Chuyển trạng thái đơn hàng                              ${get_ma_dh_tiki}                     picking
    Kiểm tra hóa đơn trong danh sách lỗi                    ${ma_hd_Kv}
    Đồng bộ lại hóa đơn imei lỗi                            ${ma_hd_Kv}