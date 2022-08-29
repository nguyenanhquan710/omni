*** Settings ***
Resource    dong_bo_don_hang_hoa_don_kw.robot
Suite Setup        Login qua API

*** Variables ***
@{list_SKU_sp_tren_san_1}                   TEST01
@{list_ten_sp_tren_san_1}                   Gấu bông Pokemon Gấu Trúc Nekkoala
@{list_gia_sp_1}                            10000
@{list_so_luong_sp_1}                       1
@{list_ten_sp_KV_1}                         Auto Tiki Tạo đơn hàng và hoá đơn hàng lô date loại 2344
@{list_ma_hang_KV_1}                        AutoLodateTikiInvoice7885
@{thanh_tien_1}                             20000

*** Test Cases ***
[Tiki] Đồng bộ tất cả hoá đơn qua danh sách lỗi hàng lô date
    [Documentation]
    [Tags]    KOL-1826   order   tiki   API   system    dev
    [Setup]    Kiểm tra hàng hóa lodate KV đã được tạo              ${list_ma_hang_KV_1[0]}           ${list_ten_sp_tren_san_1[0]}
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki    auto_sync_batch_expire=${False}
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}    ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}     ready_to_ship
    Log mã hóa đơn                                                  ma_hd_kv_1     ${ma_hd_kv}
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv_1}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}     ready_to_ship
    Log mã hóa đơn                                                  ma_hd_kv_2      ${ma_hd_kv}
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv_2}
    Đồng bộ tất cả 2 hóa đơn bao gồm 1 đơn đã thêm lodate           ${ma_hd_kv_1}   ${list_so_luong_sp_1[0]}   ${ma_hd_kv_2}
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv_1}   Đã lấy hàng
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv_2}
