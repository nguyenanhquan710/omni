*** Settings ***
Resource    dong_bo_don_hang_hoa_don_kw.robot
Suite Setup        Login qua API
*** Variables ***
@{list_ten_sp_tren_san_1}                   Gấu bông sư tử nằm nhồi bông size 70cm
@{list_SKU_sp_tren_san_1}                   TMDT02
@{list_ma_hang_KV_1}                        18941hheeyiqtiki
${ten_hh_kv}                                18941 tiki kiểm tra thông tin KH
@{list_gia_sp_1}                            87000
@{list_so_luong_sp_1}                       1
*** Test Cases ***
[Tiki] Đồng bộ thông tin khách hàng khi tắt thông tin KH
    [Tags]    KOL-18941     system    tiki      dev   api   order
    Kiểm tra hàng hóa KV đã được tạo                                ${list_ma_hang_KV_1}[0]     ${ten_hh_kv}    gia_ban=${list_gia_sp_1}[0]
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki
    Đồng bộ thông tin khách hàng                                    tiki                  ${False}
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}     ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}       ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng sau khi tắt thông tin KH            ${ma_dh_kv}     "CustomerId"     "Code":"KHLZD${get_ma_dh_tiki}"    "Name":"${ten_kh} "    "ContactNumber":"${ten_kh}"
    Kiểm tra thông tin đơn hàng                                     ${get_ma_dh_tiki}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     picking
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     packaging
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     finished_packing
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đã lấy hàng
    Kiểm tra thông tin hóa đơn sau khi tắt thông tin KH             ${ma_hd_kv}      "CustomerId"     "Code":"KHLZD${get_ma_dh_tiki}"    "Name":"${ten_kh} "    "ContactNumber":"${ten_kh}"
    [Teardown]    Đồng bộ thông tin khách hàng                                    tiki                  ${true}
