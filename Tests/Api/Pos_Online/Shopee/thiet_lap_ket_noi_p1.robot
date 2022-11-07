*** Settings ***
Resource           ../../../../Tests/Api/Pos_Online/Shopee/Keyword/thiet_lap_ket_noi_kw.robot

Suite Setup        Login qua API
*** Variables ***
@{list_sku_san_pham}            shopee10002021z
@{list_sku_san_pham_2}          pos77484tyh
@{list_so_luong_san_pham}       1
@{list_gia_san_pham}            80000
${sku_sp_shopee_1}              shopee10002021z
${sku_sp_shopee_2}              pos77484tyh
${ma_hh_kv_1}                   shopee10002021zKVgsh
${ten_hh_kv_1}                  hàng test pos shopee liên kết 1 - 1
${ma_hh_lodate_1}               shopeePosOL78ED45
${ten_hh_lodate_1}              POS OL tạo đơn lỗi lodate shopeePosOL78ED45
${ma_hh_imei_1}                 shopeeIMEIpos748249hr7
${ten_hh_imei_1}                POS OL tạo đơn lỗi IMEI shopeeIMEIpos748249hr7
*** Test Cases ***
[Shopee] Kiểm tra liên kết hàng hóa tại từng kết nối 1-1
    [Tags]    KOL-14315     pos-api    system     dev      live    shopee
    Kiểm tra hàng hóa KV đã được tạo                        ${ma_hh_kv_1}           ${ten_hh_kv_1}
    Thay đổi tồn cho sản phẩm KV                            ${ma_hh_kv_1}
    Thay đổi giá cho sản phẩm KV                            ${ma_hh_kv_1}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}          ${sku_sp_shopee_1}
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}          ${sku_sp_shopee_1}     ${ma_hh_kv_1}
    Kiểm tra đồng bộ tồn kho trên Shopee thông qua API      ${sku_sp_shopee_1}      ${ton_kho}
    Kiểm tra đồng bộ giá theo thiết lập giá trên Shopee thông qua API               ${sku_sp_shopee_1}      ${gia_ban}
    [Teardown]     Hủy kết nối giữa hh sàn và Kv nếu có     ${sku_sp_shopee_1}

Kiểm tra danh sách đặt hàng lỗi với lỗi hàng hóa chưa liên kết
    [Tags]    KOL-14322     pos-api    system     dev       shopee
    Lấy thông tin hàng hóa sàn shopee                       ${sku_sp_shopee_1}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_1}
    Tạo đơn đặt hàng trên sàn shopee                        ${list_sku_san_pham}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
    Kiểm tra danh sách đơn hàng lỗi                         ${shopee_Shop}      ${ma_dh}
    ...     Hàng hóa ${ten_hh_san} - Item variation name (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Liên kết hàng hóa sàn và Kv pos bằng item id            ${shopee_Shop}      ${item_id}     ${ma_hh_kv_1}
    Đồng bộ lại đơn hàng lỗi                                ${ma_dh}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý                      ${ma_dh}

[Shopee] Kiểm tra bộ lọc Liên kết hàng hóa tại từng kết nối
    [Tags]    KOL-14318     pos-api    system     dev       live    shopee
    Kiểm tra bộ lọc hàng hóa Tất cả
    Kiểm tra bộ lọc hàng hóa Đã liên kết
    Kiểm tra bộ lọc hàng hóa Chưa liên kết

[Shopee] Kiểm tra DS đặt hàng lỗi với hàng hóa không đủ tồn
    [Tags]    KOL-14323     pos-api    system     dev       shopee
    Lấy thông tin hàng hóa sàn shopee                        ${sku_sp_shopee_2}
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho              false
    Kiểm tra hàng hóa KV đã được tạo                        POShhkoTON87w8      hh tạo đơn hàng khi không đủ tồn pos-api 1
    update product thr api                                  pro     POShhkoTON87w8    none     none      0
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_2}
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}      ${sku_sp_shopee_2}     POShhkoTON87w8
    Tạo đơn đặt hàng trên sàn shopee                        ${list_sku_san_pham_2}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
    Kiểm tra danh sách đơn hàng lỗi                         ${shopee_Shop}      ${ma_dh}
    ...    hh tạo đơn hàng khi không đủ tồn pos-api 1: Đặt hàng quá số lượng cho phép
    update product thr api                                  pro     POShhkoTON87w8    none     none      5
    Đồng bộ lại đơn hàng lỗi                                ${ma_dh}
    Chờ đến khi đơn hàng ra khỏi danh sách lỗi              ${ma_dh}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý                      ${ma_dh}

[Shopee] Kiểm tra xóa đơn đặt hàng lỗi trong DS
    [Tags]    KOL-14324     pos-api    system     dev       shopee
    Lấy thông tin hàng hóa sàn shopee                       ${sku_sp_shopee_1}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_1}
    Tạo đơn đặt hàng trên sàn shopee                        ${list_sku_san_pham}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
    Kiểm tra danh sách đơn hàng lỗi                         ${shopee_Shop}      ${ma_dh}
    ...     Hàng hóa ${ten_hh_san} - Item variation name (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Xóa đơn hàng lỗi ra khỏi Danh sách đơn đặt hàng lỗi     ${shopee_shop}      ${ma_dh}
    Chờ đến khi đơn hàng ra khỏi danh sách lỗi              ${ma_dh}

[Shopee] Kiểm tra DS hóa đơn lỗi với hàng hóa lô date
    [Tags]    KOL-14325     pos-api    system     dev       shopee
    Kiểm tra hàng hóa lodate KV đã được tạo                 ${ma_hh_lodate_1}       ${ten_hh_lodate_1}
    Lấy thông tin cấu hình thiết lập                        shopee
    # Bật tự động chọn lodate khi tạo hóa đơn đối với hàng lodate    auto_sync_batch_expire=${False}
    Bật/Tắt đồng bộ đơn hàng                                shopee       auto_sync_batch_expire=${False}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_1}
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}      ${sku_sp_shopee_1}     ${ma_hh_lodate_1}
    Tạo đơn đặt hàng trên sàn shopee                        ${list_sku_san_pham}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý                      ${ma_dh}
    Update trạng thái hóa đơn                               ${ma_dh}            READY_TO_SHIP
    Kiểm tra danh sách hóa đơn lỗi                          ${shopee_shop}      ${ma_dh}     ${ma_hh_lodate_1}: chưa xác định Lô/date để tạo hóa đơn;
    Đồng bộ lại hóa đơn lodate lỗi                          HDSPE_${ma_dh}     1
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               ${ma_dh}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý                      ${ma_dh}

[Shopee] Kiểm tra DS hóa đơn lỗi với hàng hóa imei
    [Tags]    KOL-14326     pos-api    system     dev       shopee
    Kiểm tra hàng hóa imei KV đã được tạo                   ${ma_hh_imei_1}       ${ten_hh_imei_1}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_1}
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}      ${sku_sp_shopee_1}     ${ma_hh_imei_1}
    Tạo đơn đặt hàng trên sàn shopee                        ${list_sku_san_pham}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý                      ${ma_dh}
    Update trạng thái hóa đơn                               ${ma_dh}            READY_TO_SHIP
    Kiểm tra danh sách hóa đơn lỗi                          ${shopee_shop}      ${ma_dh}     ${ma_hh_imei_1}: chưa được chọn Serial/IMEI để tạo hóa đơn;
    Đồng bộ lại hóa đơn imei lỗi                            HDSPE_${ma_dh}
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               ${ma_dh}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý                      ${ma_dh}

[Shopee] Kiểm tra hóa đơn lỗi với hàng hóa không đủ tồn
    [Documentation]     Để tạo đơn đặt hàng thành công nhưng hóa đơn lỗi với hàng hóa không đủ tồn thì Tại "Thiết lập quản lý" >>
     ...    chọn Giao dịch >> Đặt hàng: Bật cho phép đặt hàng khi hết tồn kho, Tắt Bán hàng, Chuyển hàng khi sản phẩm đã được Đặt hàn
     ...     tắt chức năng "Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho"
    [Tags]    KOL-14327     pos-api    system     dev       shopee
    Kiểm tra nhà cung cấp đã được tạo      Rau sạch vietgab
    Bật Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho        False
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho              AllowOrderWhenOutStock=true     AllowSellWhenOrderOutStock=false
    Kiểm tra hàng hóa KV đã được tạo                        POShhkoTON87w8      hh tạo đơn hàng khi không đủ tồn pos-api 1
    update product thr api                                  pro     POShhkoTON87w8    none     none      10
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_2}
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}      ${sku_sp_shopee_2}     POShhkoTON87w8
    Tạo đơn đặt hàng trên sàn shopee để tạo hóa đơn lỗi     ${list_sku_san_pham_2}     ${list_so_luong_san_pham}   ${list_gia_san_pham}
    update product thr api                                  pro     POShhkoTON87w8    none     none      0
    Update trạng thái hóa đơn                               ${ma_dh}            READY_TO_SHIP
    Kiểm tra đơn hàng trong DS đã xử lý                     ${ma_dh}
    Kiểm tra danh sách hóa đơn lỗi                          ${shopee_shop}      ${ma_dh}
    ...     Không đủ số lượng tồn kho cho sản phẩm hh tạo đơn hàng khi không đủ tồn pos-api 1
    Nhập hàng cho sản phẩm KV                               POShhkoTON87w8     Rau sạch vietgab    8
    Đồng bộ lại danh sách hóa đơn lỗi                       HDSPE_${ma_dh}
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               ${ma_dh}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý                      ${ma_dh}
    [Teardown]      run keywords    run keyword and ignore error            Delete purchase receipt code      ${ma_phieu_nhap}
        ...         AND     Bật Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho        True

[Shopee] Kiểm tra hóa đơn lỗi với hàng hóa chưa liên kết
    [Tags]    KOL-14328     pos-api    system     dev       shopee
    Lấy thông tin hàng hóa sàn shopee                       ${sku_sp_shopee_2}
    Kiểm tra hàng hóa KV đã được tạo                        POShhkoTON87w8      hh tạo đơn hàng khi không đủ tồn pos-api 1
    update product thr api                                  pro     POShhkoTON87w8    none     none      10
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_2}
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}      ${sku_sp_shopee_2}     POShhkoTON87w8
    Tạo đơn đặt hàng trên sàn shopee để tạo hóa đơn lỗi     ${list_sku_san_pham_2}     ${list_so_luong_san_pham}   ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                     ${ma_dh}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_2}
    Update trạng thái hóa đơn                               ${ma_dh}            READY_TO_SHIP
    Kiểm tra danh sách hóa đơn lỗi                          ${shopee_shop}      ${ma_dh}
    ...      Hàng hóa ${ten_hh_san} - Item variation name (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}      ${sku_sp_shopee_2}     POShhkoTON87w8
    Đồng bộ lại danh sách hóa đơn lỗi                       HDSPE_${ma_dh}
    Chờ đến khi hóa đơn ra khỏi danh sách lỗi               ${ma_dh}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý                      ${ma_dh}
