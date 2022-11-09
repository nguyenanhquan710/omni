*** Settings ***
Resource           thiet_lap_ket_noi_kw.robot
Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_kv}         ${ten_sp_kv}

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiki
    ${channel_id}     Get tiki channel id thr API      ${tiki_shop}
    set suite variable    ${channel_id}     ${channel_id}

*** Test Cases ***
Kiểm tra bộ lọc " Liên kết hàng hóa " tại từng kết nối
    [Tags]    KOL-14662
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki              ${SKU_sp_tren_san_tiki}     ${ma_sp_kv}
    Lấy danh sách đã liên kết hàng hóa Tiki
    Kiểm tra hàng hóa nằm trong danh sách đã liên kết hàng hóa          ${ma_sp_kv}
    Lấy danh sách chưa liên kết hàng hóa Tiki
    Kiểm tra hàng hóa không nằm trong danh sách chưa liên kết hàng hóa  ${ma_sp_kv}

Kiểm tra danh sách đặt hàng lỗi với lỗi hàng hóa chưa liên kết
    [Tags]    KOL-14665
    Kiểm tra chưa có liên kết hh đối với sp trên sàn              ${SKU_sp_tren_san_tiki}
    Tạo đơn hàng tiki trên posonline            ${tiki_shop}      ${List_SKU_sp_tren_san_tiki}    ${list_ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}     dropship      queueing
    Kiểm tra đơn hàng trong danh sách lỗi       ${order_sn}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki        ${SKU_sp_tren_san_tiki}     ${ma_sp_kv}
    Đồng bộ lại đơn hàng lỗi                                      ${order_sn}
    Chờ đến khi đơn hàng tạo thành công                           ${order_sn}

Kiểm tra DS đặt hàng lỗi với hàng hóa không đủ tồn
    [Tags]    KOL-14666
    Kiểm tra nhà cung cấp đã được tạo                   Rau sạch vietgab
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Tiki              ${SKU_sp_tren_san_tiki}     ${ma_sp_kv}
    Thay đổi tồn của sản phẩm Pos Online                ${ma_sp_kv}     0
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho          ${false}
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}    ${List_SKU_sp_tren_san_tiki}    ${list_ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}     dropship      queueing
    Kiểm tra đơn hàng trong danh sách lỗi               ${order_sn}
    Tính số lượng hàng cần nhập theo số lượng khách đã đặt hàng         ${ma_sp_kv}
    Nhập hàng cho sản phẩm KV                           ${ma_sp_kv}     Rau sạch vietgab    ${so_luong_can_nhap}
    Đồng bộ lại đơn hàng lỗi                            ${order_sn}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi Pos Online          ${order_sn}

Kiểm tra xóa đơn đặt hàng lỗi trong DS
    [Tags]    KOL-14667
    Kiểm tra chưa có liên kết hh đối với sp trên sàn    ${SKU_sp_tren_san_tiki}
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}    ${List_SKU_sp_tren_san_tiki}    ${list_ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}     dropship      queueing
    Kiểm tra đơn hàng trong danh sách lỗi               ${order_sn}
    Xóa đơn hàng lỗi ra khỏi Danh sách đơn đặt hàng lỗi         ${tiki_shop}      ${order_sn}
    Kiểm tra đơn hàng không nằm trong danh sách lỗi Pos Online  ${order_sn}
    Kiểm tra Lịch sử đồng bộ                            Xóa đơn hàng: DHTIKI_${order_sn} của gian hàng ${RETAILER_NAME} trên sàn An95 Store khỏi danh sách đồng bộ đặt hàng lỗi.
