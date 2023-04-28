*** Settings ***
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    tao_hoa_don_hh_thuong_kw.robot

Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}

*** Variables ***
@{ma_SKU_san_pham_tren_san_case1}                   bepnuong31171
@{list_ma_hang_tren_kv}                             hanghoathuongwarrantylzd
@{list_ten_san_pham_tren_kv}                        hanghoathuongwarrantylzd
@{list_don_gia_san_pham}                            90000

*** Test Cases ***
Đồng bộ hóa đơn Lazada chứa hàng hóa thường có bảo hành bảo trì
    [Tags]    KOL-19643     lazada     system     dev   api    order
    Kiểm tra hàng hóa KV đã được tạo                                ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}
    Kiểm tra hàng hóa tồn tại bảo hành bảo trì                      ${list_ma_hang_tren_kv[0]}
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}    ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     packed
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     ready_to_ship_pending
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Chờ xử lý
    Kiểm tra hóa đơn tồn tại bảo hành bảo trì                       ${ma_hd_kv}
