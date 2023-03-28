*** Settings ***
Resource           thiet_lap_ket_noi_kw.robot

Suite Setup        Login qua API

*** Variables ***
${ma_hh_imei_1}             14715posOLimei
${ten_hh_imei_1}            14715posOLimei Tạo đơn đặt hàng Imie lazada
@{list_gia_sp}              112000
${ma_hh_kv_1}               posol14d78ee114524
${ten_hh_kv_1}              hh 14524 posol14d78ee1 đồng bộ đơn
${sku_sp_lazada_1}          posol14d78ee1
@{list_sku_san_pham}        posol14d78ee1
${ma_hh_lodate_1}           14714posollazada
${ten_hh_lodate_1}          tên 14714posollazada check đơn lỗi lô date
*** Test Cases ***
[Lazada] Kiểm tra bộ lọc trên màn hình Liên kết hàng hóa theo trạng thái đồng bộ lỗi
    [Tags]     KOL-14710    pos-api    system     dev       lazada     config
    Kiểm tra danh sách hàng hóa lỗi    ${lazada_shop}

[Lazada] Kiểm tra bộ lọc Liên kết hàng hóa tại từng kết nối
    [Tags]     KOL-14708     pos-api    system     dev       lazada     config
    Kiểm tra bộ lọc hàng hóa Tất cả
    Kiểm tra bộ lọc hàng hóa Đã liên kết
    Kiểm tra bộ lọc hàng hóa Chưa liên kết

[Lazada] Kiểm tra danh sách đặt hàng lỗi với lỗi hàng hóa chưa liên kết
    [Documentation]
    [Tags]    KOL-14524    pos-api    system     dev       lazada     config
    Lấy thông tin cấu hình thiết lập                        lazada
    Bật/Tắt đồng bộ đơn hàng                                lazada
    Kiểm tra hàng hóa KV đã được tạo                        ${ma_hh_kv_1}                ${ten_hh_kv_1}
    Lấy thông tin hàng hóa sàn Lazada                       ${sku_sp_lazada_1}
    Hủy kết nối giữa hh sàn Lazada và Kv nếu có                    ${sku_sp_lazada_1}
    Tạo đơn đặt hàng sàn Lazada                             ${list_sku_san_pham}          pending
    Kiểm tra danh sách đơn hàng lỗi                             DHLZD_${ma_dh}
    ...     Hàng hóa  (${sku_sp_lazada_1}) chưa liên kết với hàng hóa nào trên KiotViet
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                ${sku_sp_lazada_1}     ${ma_hh_kv_1}
    Đồng bộ lại đơn hàng lỗi                                DHLZD_${ma_dh}
    Chờ đến khi đơn hàng không nằm trong danh sách lỗi                    DHLZD_${ma_dh}

[Lazada] Kiểm tra DS đặt hàng lỗi với hàng hóa không đủ tồn
    [Tags]     KOL-14607    pos-api    system     dev       lazada    config
    Lấy thông tin cấu hình thiết lập                        lazada
    Bật/Tắt đồng bộ đơn hàng                                lazada
    Lấy thông tin hàng hóa sàn Lazada                       ${sku_sp_lazada_1}
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho              ${False}
    Kiểm tra hàng hóa KV đã được tạo                        POShhkoTON14607     hh tạo đơn hàng khi không đủ tồn pos-api SÀN LAZADA
    update product thr api                                  pro     POShhkoTON14607    none     none      0
    Hủy kết nối giữa hh sàn Lazada và Kv nếu có                    ${sku_sp_lazada_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                ${sku_sp_lazada_1}     POShhkoTON14607
    Tạo đơn đặt hàng sàn Lazada                             ${list_sku_san_pham}          pending
    Kiểm tra danh sách đơn hàng lỗi                         DHLZD_${ma_dh}
    ...    hh tạo đơn hàng khi không đủ tồn pos-api SÀN LAZADA: Đặt hàng quá số lượng cho phép
    update product thr api                                  pro     POShhkoTON14607    none     none      500
    Đồng bộ lại đơn hàng lỗi                                DHLZD_${ma_dh}
    Chờ đến khi đơn hàng không nằm trong danh sách lỗi              DHLZD_${ma_dh}

[Lazada] Kiểm tra xóa đơn đặt hàng lỗi trong DS
    [Tags]    KOL-14616    pos-api    system     dev       lazada    config
    Lấy thông tin cấu hình thiết lập                        lazada
    Bật/Tắt đồng bộ đơn hàng                                lazada
    Lấy thông tin hàng hóa sàn Lazada                       ${sku_sp_lazada_1}
    Hủy kết nối giữa hh sàn Lazada và Kv nếu có                    ${sku_sp_lazada_1}
    Tạo đơn đặt hàng sàn Lazada                            ${list_sku_san_pham}          pending
    Kiểm tra danh sách đơn hàng lỗi                         DHLZD_${ma_dh}
    ...     Hàng hóa  (${sku_sp_lazada_1}) chưa liên kết với hàng hóa nào trên KiotViet;
    Xóa đơn hàng lỗi ra khỏi Danh sách đơn đặt hàng lỗi     ${ma_dh}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi              ${ma_dh}

[Lazada] Kiểm tra DS hóa đơn lỗi với hàng hóa lô date
    [Tags]      KOL-14714     pos-api    system     dev       lazada    config
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_hh_lodate_1}       ${ten_hh_lodate_1}
    Lấy thông tin cấu hình thiết lập                        lazada
    # Tắt tự động chọn lodate khi tạo hóa đơn đối với hàng lodate    auto_sync_batch_expire=${False}
    Bật/Tắt đồng bộ đơn hàng                                lazada       auto_sync_batch_expire=${False}
    Hủy kết nối giữa hh sàn Lazada và Kv nếu có                    ${sku_sp_lazada_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                ${sku_sp_lazada_1}     ${ma_hh_lodate_1}
    Tạo đơn đặt hàng sàn Lazada                             ${list_sku_san_pham}          pending
#    Chờ đến khi đơn hàng tạo thành công                     ${ma_dh}
    Chuyển Trạng thái đơn hàng Lazada                       ${ma_dh}     ready_to_ship
    Kiểm tra danh sách hóa đơn lỗi                          HDLZD_${ma_dh}     ${ma_hh_lodate_1}: chưa xác định Lô/date để tạo hóa đơn;
    Đồng bộ lại hóa đơn lodate lỗi                          HDLZD_${ma_dh}.1     1
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               HDLZD_${ma_dh}

[Lazada] Kiểm tra DS hóa đơn lỗi với hàng hóa imei
    [Tags]    KOL-14715    pos-api    system     dev       lazada    config
    Kiểm tra hàng hóa imei KV đã được tạo                   ${ma_hh_imei_1}     ${ten_hh_imei_1}
    Lấy thông tin cấu hình thiết lập                        lazada
    # Tắt tự động chọn lodate khi tạo hóa đơn đối với hàng lodate    auto_sync_batch_expire=${False}
    Bật/Tắt đồng bộ đơn hàng                                lazada       auto_sync_batch_expire=${False}
    Hủy kết nối giữa hh sàn Lazada và Kv nếu có                    ${sku_sp_lazada_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                ${sku_sp_lazada_1}     ${ma_hh_imei_1}
    Tạo đơn đặt hàng sàn Lazada                             ${list_sku_san_pham}          pending
#    Chờ đến khi đơn hàng tạo thành công                     ${ma_dh}
    Chuyển Trạng thái đơn hàng Lazada                       ${ma_dh}     ready_to_ship
    Kiểm tra danh sách hóa đơn lỗi                          HDLZD_${ma_dh}.1     ${ma_hh_imei_1}: chưa được chọn Serial/IMEI để tạo hóa đơn
    Đồng bộ lại hóa đơn imei lỗi                            HDLZD_${ma_dh}.1
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               HDLZD_${ma_dh}.1

[Lazada] Kiểm tra hóa đơn lỗi với hàng hóa không đủ tồn
    [Tags]    KOL-14716    pos-api    system     dev       lazada    config
    Kiểm tra nhà cung cấp đã được tạo      Rau sạch vietgab
    Bật Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho        ${False}
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho              AllowOrderWhenOutStock=${True}     AllowSellWhenOrderOutStock=${False}
    Kiểm tra hàng hóa KV đã được tạo                        14716NOstock      hh 14716NOstock không đủ tồn pos-api 1 lzd
    update product thr api                                  pro     14716NOstock    none     none      10
    Hủy kết nối giữa hh sàn Lazada và Kv nếu có                    ${sku_sp_lazada_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                    ${sku_sp_lazada_1}     14716NOstock
    Tạo đơn đặt hàng sàn Lazada                             ${list_sku_san_pham}          pending
    Chờ đến khi đơn hàng tạo thành công                     DHLZD_${ma_dh}
    update product thr api                                  pro     14716NOstock    none     none      0
    Chuyển Trạng thái đơn hàng Lazada                       ${ma_dh}     ready_to_ship

    Kiểm tra danh sách hóa đơn lỗi                          ${ma_dh}
    ...     Không đủ số lượng tồn kho cho sản phẩm hh 14716NOstock không đủ tồn pos-api 1 lzd
    Nhập hàng cho sản phẩm KV                               14716NOstock     Rau sạch vietgab    8
    Đồng bộ lại danh sách hóa đơn lỗi                       HDSPE_${ma_dh}
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               ${ma_dh}
    [Teardown]      run keywords    run keyword and ignore error            Delete purchase receipt code      ${ma_phieu_nhap}
        ...         AND     Bật Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho        True

[Lazada] Kiểm tra hóa đơn lỗi với hàng hóa chưa liên kết
    [Tags]    KOL-14717    pos-api    system     dev       lazada    config
    Lấy thông tin hàng hóa sàn Lazada                       ${sku_sp_lazada_1}
    Kiểm tra hàng hóa KV đã được tạo                        ${ma_hh_kv_1}                ${ten_hh_kv_1}
    Hủy kết nối giữa hh sàn Lazada và Kv nếu có                    ${sku_sp_lazada_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                            ${sku_sp_lazada_1}     ${ma_hh_kv_1}
    Tạo đơn đặt hàng sàn Lazada                             ${list_sku_san_pham}          pending
    Chờ đến khi đơn hàng tạo thành công                     DHLZD_${ma_dh}
    Hủy kết nối giữa hh sàn Lazada và Kv nếu có                    ${sku_sp_lazada_1}
    Chuyển Trạng thái đơn hàng Lazada                       ${ma_dh}     ready_to_ship
    Kiểm tra danh sách hóa đơn lỗi                          ${ma_dh}
    ...      Hàng hóa  (${sku_sp_lazada_1}) chưa liên kết với hàng hóa nào trên KiotViet
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                            ${sku_sp_lazada_1}     ${ma_hh_kv_1}
    Đồng bộ lại danh sách hóa đơn lỗi                       HDLZD_${ma_dh}
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               ${ma_dh}

[Lazada] Kiểm tra xóa hóa đơn lỗi
    [Tags]    KOL-14718    pos-api    system     dev       lazada    config
    Kiểm tra hàng hóa imei KV đã được tạo                   ${ma_hh_imei_1}     ${ten_hh_imei_1}
    Hủy kết nối giữa hh sàn Lazada và Kv nếu có                    ${sku_sp_lazada_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                    ${sku_sp_lazada_1}     ${ma_hh_imei_1}
    Tạo đơn đặt hàng sàn Lazada                             ${list_sku_san_pham}         pending
    Chuyển Trạng thái đơn hàng Lazada                       ${ma_dh}            ready_to_ship
    Kiểm tra danh sách hóa đơn lỗi                          ${ma_dh}     ${ma_hh_imei_1}: chưa được chọn Serial/IMEI để tạo hóa đơn;
    Xóa hóa đơn ra khỏi Danh sách hóa đơn lỗi               ${ma_dh}
    Kiểm tra hóa đơn không nằm trong danh sách lỗi          ${ma_dh}

Xóa danh sách hàng hóa liên kết kv
    [Tags]    prepare
    Lấy thông tin cấu hình thiết lập                        lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                      lazada              auto_mapping_product=${True}
    Xóa hàng hóa đã liên kết trên kv