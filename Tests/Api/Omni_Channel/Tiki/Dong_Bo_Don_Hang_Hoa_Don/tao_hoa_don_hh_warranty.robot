*** Settings ***
Resource    dong_bo_don_hang_hoa_don_kw.robot
Suite Setup        Login qua API

*** Variables ***
@{list_SKU_sp_tren_san_1}                   12111800
@{list_ten_sp_tren_san_1}                   Gấu Bông Gối Ôm Hình Hải Cẩu Dễ Thương Vải 3D Siêu Mịn 50cm Quà Tặng Độc Lạ
@{list_gia_sp_1}                            6000
@{list_so_luong_sp_1}                       2
@{list_ten_sp_KV_1}                         Auto create oder Tiki Bút bi
@{list_ma_hang_KV_1}                        ATtikicreateODERcase1
@{thanh_tien_1}                             12000

${ma_sp_kv_nkd}                             ma_sp_kv_ngung_kinh_doanh
${ten_sp_kv_nkd}                            sản phẩm test đơn hh ngừng kinh doanh
*** Test Cases ***
Đồng bộ hóa đơn Tiki chứa hàng hóa thường có bảo hành bảo trì
    [Tags]     KOL-19644    tiki     dev   api   order    system
    Kiểm tra hàng hóa KV đã được tạo                                ${list_ma_hang_KV_1[0]}           ${list_ten_sp_tren_san_1[0]}
    Kiểm tra hàng hóa tồn tại bảo hành bảo trì                      ${list_ma_hang_KV_1[0]}
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}       ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     picking
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang lấy hàng
    Kiểm tra hóa đơn tồn tại bảo hành bảo trì                       ${ma_hd_kv}