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
Kiểm tra hóa đơn lỗi với hàng hóa không đủ tồn
    [Tags]    KOL-14670     pos-api    system     dev     tiki
    Kiểm tra nhà cung cấp đã được tạo                   Rau sạch vietgab
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      False
    Bật Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho       False
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki      ${SKU_sp_tren_san_tiki}        ${ma_sp_kv}
    Tạo đơn đặt hàng trên sàn Tiki                      ${tiki_shop}    ${List_SKU_sp_tren_san_tiki}     ${list_ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Chờ đến khi đơn hàng tạo thành công                 ${ma_dh_kv}
    Thay đổi tồn của sản phẩm Pos Online                ${ma_sp_kv}     0
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho          ${false}
    Chuyển trạng thái đơn hàng                          ${get_ma_dh_tiki}                      picking
    Kiểm tra hóa đơn trong danh sách lỗi                ${ma_hd_Kv}      Không đủ số lượng tồn kho cho sản phẩm ${ten_sp_kv}
    Tính số lượng hàng cần nhập theo số lượng khách đã đặt hàng         ${ma_sp_kv}
    Nhập hàng cho sản phẩm KV                           ${ma_sp_kv}     Rau sạch vietgab       ${so_luong_can_nhap}
    Đồng bộ lại danh sách hóa đơn lỗi                   ${ma_hd_Kv}
    Chờ đến khi hóa đơn tạo thành công                  ${ma_hd_Kv}

Kiểm tra hóa đơn lỗi với hàng hóa chưa liên kết
    [Tags]    KOL-14671     pos-api    system     dev     tiki
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki              ${SKU_sp_tren_san_tiki}     ${ma_sp_kv}
    Tạo đơn đặt hàng trên sàn Tiki                      ${tiki_shop}    ${List_SKU_sp_tren_san_tiki}     ${list_ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Chờ đến khi đơn hàng tạo thành công                 ${ma_dh_kv}
    Xóa mapping HH Tiki bằng sản phẩm trên sàn          ${tiki_shop}    ${SKU_sp_tren_san_tiki}
    Chuyển trạng thái đơn hàng                          ${get_ma_dh_tiki}                           ready_to_ship
    Kiểm tra hóa đơn trong danh sách lỗi                ${ma_hd_Kv}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki              ${SKU_sp_tren_san_tiki}     ${ma_sp_kv}
    Đồng bộ lại danh sách hóa đơn lỗi                   ${ma_hd_Kv}

Kiểm tra xóa hóa đơn lỗi
    [Tags]    KOL-14672     pos-api    system     dev     tiki
    Kiểm tra hàng hóa imei KV đã được tạo                   ${ma_sp_emei_kv}[0]      ${sp_imei_kv}[0]           auto_test         10000
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki  ${SKU_sp_emei_san}[0]       ${ma_sp_emei_kv}[0]
    Tạo đơn đặt hàng trên sàn Tiki                          ${tiki_shop}    ${SKU_sp_emei_san}     ${ten_sp_emei_san}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Chuyển trạng thái đơn hàng                              ${get_ma_dh_tiki}                     ready_to_ship
    Kiểm tra hóa đơn trong danh sách lỗi                    ${ma_hd_Kv}
    Xóa hóa đơn ra khỏi Danh sách hóa đơn lỗi               ${ma_hd_Kv}
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               ${ma_hd_Kv}
    Kiểm tra Lịch sử đồng bộ                                Xóa đơn hàng: ${ma_hd_Kv} của gian hàng ${RETAILER_NAME} trên sàn An95 Store khỏi danh sách đồng bộ đặt hàng lỗi.

Kiểm tra đồng bộ đơn hàng khi thiết lập trên màn hình Pos Online
    [Tags]    KOL-14673     pos-api    system     dev     tiki
    Lấy thông tin cấu hình thiết lập                           tiki
    Bật/Tắt đồng bộ đơn hàng                                   tiki       sync_order_formula=0
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki     ${SKU_sp_tren_san_tiki}     ${ma_sp_kv}
    Tạo đơn đặt hàng trên sàn Tiki                             ${tiki_shop}    ${List_SKU_sp_tren_san_tiki}     ${list_ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Chuyển trạng thái đơn hàng                                 ${get_ma_dh_tiki}                      picking
    Chờ đến khi hóa đơn tạo thành công                         ${get_ma_dh_tiki}
    Kiểm tra Lịch sử đồng bộ                                   Tạo hóa đơn ${ma_hd_Kv}

Kiểm tra đồng bộ đơn hàng khi tắt thiết lập đồng bộ đơn hàng trên màn hình Pos
    [Tags]    KOL-14674     pos-api    system     dev     tiki
    Lấy thông tin cấu hình thiết lập                           tiki
    Bật/Tắt đồng bộ đơn hàng                                   tiki       false
    Tạo đơn đặt hàng trên sàn Tiki                             ${tiki_shop}    ${List_SKU_sp_tren_san_tiki}     ${list_ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Kiểm tra đơn hàng không đồng bộ về danh sách đặt hàng      ${get_ma_dh_tiki}

Kiểm tra thiết lập BẬT "Tự động chọn lô date khi tạo hóa đơn" khi thao tác trên màn hình POS
    [Tags]    KOL-14675     pos-api    system     dev     tiki
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_sp_lo_date_kv}[0]       ${sp_lo_date_kv}[0]
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật/Tắt đồng bộ đơn hàng                                tiki                         auto_sync_batch_expire=${True}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki  ${SKU_sp_lo_date_san}[0]     ${ma_sp_lo_date_kv}[0]
    Tạo đơn đặt hàng trên sàn Tiki                          ${tiki_shop}    ${SKU_sp_lo_date_san}     ${ten_sp_lo_date_san}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Chuyển trạng thái đơn hàng                              ${get_ma_dh_tiki}                     picking
    Chờ đến khi hóa đơn tạo thành công                      ${get_ma_dh_tiki}
    Kiểm tra Lịch sử đồng bộ                                Tạo hóa đơn ${ma_hd_Kv}

Kiểm tra thiết lập TẮT "Tự động chọn lô date khi tạo hóa đơn" khi thao tác trên màn hình POS
    [Tags]    KOL-14676     pos-api    system     dev     tiki
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_sp_lo_date_kv}[0]       ${sp_lo_date_kv}[0]
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật/Tắt đồng bộ đơn hàng                                tiki                         auto_sync_batch_expire=${False}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki  ${SKU_sp_lo_date_san}[0]     ${ma_sp_lo_date_kv}[0]
    Tạo đơn đặt hàng trên sàn Tiki                          ${tiki_shop}    ${SKU_sp_lo_date_san}     ${ten_sp_lo_date_san}    ${gia_san_pham}    ${so_luong_sp_tiki}
    Chuyển trạng thái đơn hàng                              ${get_ma_dh_tiki}                     picking
    Kiểm tra hóa đơn trong danh sách lỗi                    ${ma_hd_Kv}
    Đồng bộ lại hóa đơn lodate lỗi                          ${ma_hd_Kv}       1

Kiểm tra đồng bộ tồn kho + giá bán hàng hóa khi thiết lập trên màn hình Pos
    [Tags]    KOL-14677     pos-api    system     dev     tiki
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ tồn                                         tiki    2
    Lấy thông tin cấu hình thiết lập                        tiki
    Bật đồng bộ giá                                         tiki
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki  ${SKU_sp_tren_san_tiki}     ${ma_sp_kv}
    Lấy item id của sản phẩm trên tiki                      ${tiki_shop}                ${SKU_sp_tren_san_tiki}
    Thay đổi tồn của sản phẩm                               ${ma_sp_kv}
    Kiểm tra đồng bộ tồn kho trên Tiki thông qua API        ${SKU_sp_tren_san_tiki}     ${ma_sp_kv}     ${ton_moi}
    Kiểm tra Lịch sử đồng bộ                                                    Đồng bộ thông tin số lượng hàng hóa sẵn bán: Tiki shop: ${tiki_shop}
    ...                                                                         Số lượng sẵn bán: = Tồn kho - Đặt hàng - ${ma_sp_kv} thành công: SL sẵn bán: ${so_luong}
    Thay đổi giá của sản phẩm                               ${ma_sp_kv}
    Kiểm tra đồng bộ giá trên Tiki thông qua API            ${item_id}
    Kiểm tra Lịch sử đồng bộ                                                    Đồng bộ thông tin giá bán hàng hóa: Tiki shop: ${tiki_shop}, Bảng giá bán:
    ...                                                                         - ${ma_sp_kv} thành công: Giá bán: ${gia_moi}