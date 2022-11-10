*** Settings ***
Resource           ../../../../Tests/Api/Pos_Online/Lazada/Keyword/thiet_lap_ket_noi_kw.robot

Suite Setup        Login qua API

*** Variables ***
${ma_hh_kv_1}               posol14d78ee114524
${ten_hh_kv_1}              hh 14524 posol14d78ee1 đồng bộ đơn
${sku_sp_lazada_1}          posol14d78ee1
@{list_sku_san_pham}        posol14d78ee1
*** Test Cases ***
[Lazada] Kiểm tra danh sách đặt hàng lỗi với lỗi hàng hóa chưa liên kết
    [Documentation]
    [Tags]    KOL-14524    pos-api    system     dev       lazada
    Kiểm tra hàng hóa KV đã được tạo                        ${ma_hh_kv_1}                ${ten_hh_kv_1}
    Lấy thông tin hàng hóa sàn Lazada                       ${sku_sp_lazada_1}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${sku_sp_lazada_1}
    Tạo đơn đặt hàng sàn Lazada                             ${list_sku_san_pham}          pending

    Kiểm tra danh sách đơn hàng lỗi                             ${ma_dh}
    ...     Hàng hóa  (${sku_sp_lazada_1}) chưa liên kết với hàng hóa nào trên KiotViet
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                ${sku_sp_lazada_1}     ${ma_hh_kv_1}
    Đồng bộ lại đơn hàng lỗi                                ${ma_dh}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi                     ${ma_dh}

[Lazada] Kiểm tra DS đặt hàng lỗi với hàng hóa không đủ tồn
    [Tags]     KOL-14607    pos-api    system     dev       lazada
    Lấy thông tin hàng hóa sàn Lazada                       ${sku_sp_lazada_1}
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho              ${False}
    Kiểm tra hàng hóa KV đã được tạo                        POShhkoTON14607     hh tạo đơn hàng khi không đủ tồn pos-api SÀN LAZADA
    update product thr api                                  pro     POShhkoTON14607    none     none      0
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${sku_sp_lazada_1}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                ${sku_sp_lazada_1}     POShhkoTON14607
    Tạo đơn đặt hàng sàn Lazada                             ${list_sku_san_pham}          pending
    Kiểm tra danh sách đơn hàng lỗi                         ${ma_dh}
    ...    hh tạo đơn hàng khi không đủ tồn pos-api SÀN LAZADA: Đặt hàng quá số lượng cho phép
    update product thr api                                  pro     POShhkoTON14607    none     none      500
    Đồng bộ lại đơn hàng lỗi                                ${ma_dh}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi              ${ma_dh}

[Lazada] Kiểm tra xóa đơn đặt hàng lỗi trong DS
    [Tags]     KOL-14616     pos-api    system     dev       lazada
    Kiểm tra hàng hóa KV đã được tạo                        ${ma_hh_kv_1}                ${ten_hh_kv_1}
    Lấy thông tin hàng hóa sàn Lazada                       ${sku_sp_lazada_1}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${sku_sp_lazada_1}
    Tạo đơn đặt hàng sàn Lazada                             ${list_sku_san_pham}          pending

    Kiểm tra danh sách đơn hàng lỗi                             ${ma_dh}
    ...     Hàng hóa  (${sku_sp_lazada_1}) chưa liên kết với hàng hóa nào trên KiotViet
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada                ${sku_sp_lazada_1}     ${ma_hh_kv_1}
    Đồng bộ lại đơn hàng lỗi                                ${ma_dh}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi              ${ma_dh}

[Lazada] Kiểm tra xóa đơn đặt hàng lỗi trong DS
    [Tags]    KOL-14616    pos-api    system     dev       shopee
    Lấy thông tin hàng hóa sàn Lazada                       ${sku_sp_lazada_1}
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${sku_sp_lazada_1}
    Tạo đơn đặt hàng sàn Lazada                            ${list_sku_san_pham}          pending
    Kiểm tra danh sách đơn hàng lỗi                         ${ma_dh}
    ...     Hàng hóa ${ten_hh_san} - Item variation name (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Xóa đơn hàng lỗi ra khỏi Danh sách đơn đặt hàng lỗi     ${ma_dh}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi              ${ma_dh}
