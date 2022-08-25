*** Settings ***
Resource    dong_bo_don_hang_hoa_don_kw.robot
Suite Setup        Login qua API

*** Variables ***
#case 3 Đồng bộ đơn hàng thành công qua danh sách đơn lỗi case chưa liên kết hàng hoá
@{list_SKU_sp_tren_san_2}                   TIKI1102
@{list_ten_sp_tren_san_2}                   GẤU BÔNG set 3 ANH EM NHÀ GẤU
@{list_gia_sp_2}                            14000
@{list_so_luong_sp_2}                       1
@{list_ten_sp_KV_2}                         Auto tạo đơn đặt hàng lỗi Tiki son môi
@{list_ma_hang_KV_2}                        ATtikicreateODERError123
@{thanh_tien_2}                             14000
#case hh thường ko đủ tồn
@{list_SKU_sp_tren_san_3}                   TIKI1301
@{list_ten_sp_tren_san_3}                   Thú Bông Gấu Trúc Panda Em Út Siêu Dễ Thương - 20cm
@{list_gia_sp_3}                            20000
@{list_so_luong_sp_3}                       1
@{list_ten_sp_KV_3}                         Auto Tiki tạo đơn hàng ko đủ tồn 41sf
@{list_ma_hang_KV_3}                        autoTiki234OderErr
@{thanh_tien_3}                             40000

*** Test Cases ***
[Tiki] Đồng bộ đơn hàng qua danh sách lỗi chưa liên kết hàng hoá với KV
    [Documentation]    CASE: Chưa có liên kết hàng hoá giữa hàng trên sàn TIKI và KiotViet
    [Tags]    KOL-1824   order    tiki     api    smoke    dev    system
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                     ${list_ma_hang_KV_2[0]}           ${list_ten_sp_tren_san_2[0]}
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_2[0]}
    Xóa mapping hàng hóa trên sàn                                   ${list_SKU_sp_tren_san_2[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_2}       ${list_ten_sp_tren_san_2}
                                                                    ...    ${list_gia_sp_2}                 ${list_so_luong_sp_2}
    Kiểm tra đơn hàng trong danh sách lỗi                           ${ma_dh_kv}
#    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_2[0]}  ${list_ma_hang_KV_2[0]}