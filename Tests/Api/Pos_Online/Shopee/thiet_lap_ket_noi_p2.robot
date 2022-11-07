*** Settings ***
Resource           ../../../../Tests/Api/Pos_Online/Shopee/Keyword/thiet_lap_ket_noi_kw.robot

Suite Setup        Login qua API
*** Variables ***
${ma_hh_imei_1}                     14329posAPIimei
${ten_hh_imei_1}                    14329posAPIimei hóa đơn POS - API
${sku_sp_shopee_1}                  pos997524227u
@{list_sku_san_pham}                pos997524227u
@{list_so_luong_san_pham}           1
@{list_gia_san_pham}                98000
*** Test Cases ***
Kiểm tra bộ lọc trên màn hình Liên kết hàng hóa theo trạng thái " đồng bộ lỗi "
    [Tags]     KOL-14320    pos-api    system     dev       shopee
    Kiểm tra danh sách hàng hóa lỗi    ${shopee_shop}

Kiểm tra xóa hóa đơn lỗi
    [Tags]    KOL-14329    pos-api    system     dev       shopee
    Kiểm tra hàng hóa imei KV đã được tạo                   ${ma_hh_imei_1}       ${ten_hh_imei_1}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_1}
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}      ${sku_sp_shopee_1}     ${ma_hh_imei_1}
    Tạo đơn đặt hàng trên sàn shopee                        ${list_sku_san_pham}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý                      ${ma_dh}
    Update trạng thái hóa đơn                               ${ma_dh}            READY_TO_SHIP
    Kiểm tra danh sách hóa đơn lỗi                          ${shopee_shop}      ${ma_dh}     ${ma_hh_imei_1}: chưa được chọn Serial/IMEI để tạo hóa đơn;
    Xóa hóa đơn ra khỏi Danh sách hóa đơn lỗi               ${shopee_shop}     ${ma_dh}
    Kiểm tra hóa đơn không nằm trong danh sách lỗi          ${ma_dh}

Kiểm tra đồng bộ đơn hàng khi tắt thiết lập đồng bộ đơn hàng trên màn hình Pos
    [Tags]       #KOL-14331    pos-api    system     dev       shopee
    ####### Bỏ = luồng này đang chờ update
    Lấy thông tin cấu hình thiết lập                                shopee
    Bật/Tắt đồng bộ đơn hàng                                        shopee                      is_sync_order=${False}
    Tạo đơn đặt hàng trên sàn shopee                                ${list_sku_san_pham}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
    Kiểm tra đơn hàng không đồng bộ về tab Đã xử lý                 ${ma_dh}


Kiểm tra bật Phân bổ số lượng bán với hàng nhiều liên kết
    [Tags]    KOL-14337    pos-api    system     dev       shopee
    Kiểm tra hàng hóa KV đã được tạo                        pos1vsNposAPI274           phân bổ tồn 1 N shopee pos ol pos1vsNposAPI274
    Lấy thông tin cấu hình thiết lập                                                    shopee
    Bật đồng bộ tồn                                                                     shopee          distribute_multimapping=True
    Thay đổi tồn cho sản phẩm KV                           pos1vsNposAPI274
    Kiểm tra hàng hóa đã mapping đúng sản phẩm qua item id                          19557157161         pos1vsNposAPI274
    Kiểm tra hàng hóa đã mapping đúng sản phẩm qua item id                          20957156206         pos1vsNposAPI274
    Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn                              ${ton_kho}
    Kiểm tra đồng bộ Tồn trên Shopee với liên kết 1 vs N khi mapping trùng SKU      posABC14785

Kiểm tra Tắt Phân bổ số lượng bán với hàng nhiều liên kết
    [Tags]
    Kiểm tra hàng hóa KV đã được tạo                        pos1vsNposAPI274        phân bổ tồn 1 N shopee pos ol pos1vsNposAPI274
    Kiểm tra hàng hóa đã mapping đúng sản phẩm qua item id                          19557157161         pos1vsNposAPI274
    Kiểm tra hàng hóa đã mapping đúng sản phẩm qua item id                          20957156206         pos1vsNposAPI274
    Lấy thông tin cấu hình thiết lập                        shopee
    Bật đồng bộ tồn                                         shopee                  distribute_multimapping=false
    Thay đổi tồn cho sản phẩm KV                            pos1vsNposAPI274
    Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn                              ${ton_kho}
    Kiểm tra Không bộ Tồn trên Shopee với liên kết 1 vs N khi mapping trùng SKU      posABC14785

Kiểm tra thao tác bật "Xác nhận vận đơn chuyển hoàn" khi thao tác Trên màn hình POS
    [Documentation]    "1: Màn hình Pos Online => Thiết lập => kênh bán Shopee  => Bật "" Xác nhận vận đơn chuyển hoàn ""
            ...    2: Tạo đơn hàng trên sàn => Chuyển trang thái ready - to ship => Shipped => To confirm recive => Giao hàng thất bại
            ...    3: Kiểm tra trạng thái hóa đơn / vận đơn  của đơn hàng "" =>>   1: Đơn hàng đồng bộ trạng thái hóa đơn/ vận đơn : đang xử lý / đang chuyển hoàn
            ...     Màn hình ds kết nối Omni : Kết nối Shopee hiển thị Bật "" xác nhận vận đơn chuyển hoàn "" "
    [Tags]    # Luồng này đang chờ update, TC này bên luồng omni đã có rồi
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    #
    Update trạng thái hóa đơn                                       ${ma_dh}           READY_TO_SHIP
    Chờ đến khi hóa đơn tạo thành công                              ${ma_dh}
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        1
    #
    Update order status thr API                                     ${shopee_shop}   ${ma_dh}    TO_CONFIRM_RECEIVE
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_READY
    Call shopee webhook create order                                ${ma_dh}           TO_CONFIRM_RECEIVE
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        2
    #
    Update order status thr API                                     ${shopee_shop}      ${ma_dh}           CANCELLED
    Cập nhật trạng thái logistic                                    ${ma_dh}     LOGISTICS_DELIVERY_FAILED
    Call shopee webhook create order                                ${ma_dh}     CANCELLED
    Kiêm tra Status Value hóa đơn                                   ${ma_dh}     "StatusValue":"Đang xử lý"
    Kiểm tra thông tin giao hàng                                    ${ma_dh}        4     #Đang chuyển hoàn

Kiểm tra đồng bộ tồn kho + giá bán hàng hóa khi thiết lập trên màn hình Pos
    [Documentation]     Màn hình Pos Online => Thiết lập => kênh bán Shopee  => Bật đồng bộ tồn kho với CT= tồn kho - đặt hàng    2: Bật đồng bộ giá bán =  bảng giá chung
    ...    2: Liên kết hàng hóa     3: Kiểm tra đồng bộ tồn , giá lên sàn
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho              false
    Kiểm tra hàng hóa KV đã được tạo                        POShhkoTON87w8      hh tạo đơn hàng khi không đủ tồn pos-api 1
    update product thr api                                  pro     POShhkoTON87w8    none     none      0
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${shopee_shop}      ${sku_sp_shopee_2}
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}      ${sku_sp_shopee_2}     POShhkoTON87w8
    Tạo đơn đặt hàng trên sàn shopee                        ${list_sku_san_pham_2}         ${list_so_luong_san_pham}      ${list_gia_san_pham}      READY_TO_SHIP
    Kiểm tra danh sách đơn hàng lỗi                         ${shopee_Shop}      ${ma_dh}
