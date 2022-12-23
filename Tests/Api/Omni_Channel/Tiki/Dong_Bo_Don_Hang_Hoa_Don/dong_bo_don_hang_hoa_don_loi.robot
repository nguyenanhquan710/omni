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
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_2[0]}  ${list_ma_hang_KV_2[0]}
    Đồng bộ lại đơn hàng lỗi                                        ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

[Tiki] Đồng bộ hóa đơn thành công qua danh sách lỗi khi không đủ tồn
    [Documentation]    TC này lỗi bên KV. đồng bộ đc cả 2 đơn và khiến tồn bị âm
    [Tags]    KOL-1825   order   tiki   api   system
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      False
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho       False
    Tăng tồn của sản phẩm so với đặt hàng                           ${list_ma_hang_KV_2[0]}       0
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_2[0]}  ${list_ma_hang_KV_2[0]}
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_2[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_2}       ${list_ten_sp_tren_san_2}
                                                                    ...    ${list_gia_sp_2}                 ${list_so_luong_sp_2}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     picking
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang lấy hàng
#    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     packaging
#    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     finished_packing
#    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     ready_to_ship
#    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đã lấy hàng
#    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}        ${list_SKU_sp_tren_san_2}       ${list_ten_sp_tren_san_2}
#                                                                    ...    ${list_gia_sp_2}                 ${list_so_luong_sp_2}
#    Log mã đơn hàng                                                 ma_dh_kv_2          ${ma_dh_kv}
#    Kiểm tra đơn hàng trong danh sách lỗi                           ${ma_dh_kv_2}
#    Tăng tồn của sản phẩm so với đặt hàng                           ${list_ma_hang_KV_2[0]}       1
#    Tạo danh sách đơn lỗi                                           ${ma_dh_kv_1}       ${ma_dh_kv_2}
#    Đồng bộ lại danh sách đơn hàng lỗi                              ${list_ma_dh_loi}
#    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv_1}
#    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv_2}
#    [Teardown]    Tăng tồn của sản phẩm so với đặt hàng             ${list_ma_hang_KV_2[0]}       100