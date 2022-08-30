*** Settings ***
Resource    dong_bo_don_hang_hoa_don_kw.robot
Suite Setup        Run keywords     Login qua API
...                         AND     Kiểm tra hàng hóa imei KV đã được tạo               ${ma_hang_KV[0]}   ${ten_sp_KV[0]}
...                         AND     Tạo Imei ngẫu nhiên cho Hàng hoá Imei qua API       ${ma_hang_KV[0]}   1

*** Variables ***
@{SKU_sp_tren_san}                   TMDT02
@{ten_sp_tren_san}                   Gấu bông sư tử nằm nhồi bông size 70cm
@{ten_sp_KV}                         Auto Tạo đơn hàng hoá đơn Imei Tiki
@{ma_hang_KV}                        AutoTikiTaoImeiInvoce145
@{gia_sp}                            10000
@{so_luong_sp}                       1

*** Test Cases ***
[Tiki] Imei Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - successful_delivery
    [Documentation]    NOTE: bật tự động chọn lô date khi tạo hoá đơn
    [Tags]    KOL-1831   order    tiki   API   system   dev
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki
    Lấy item id của sản phẩm                                        ${SKU_sp_tren_san[0]}
    Mapping hàng hóa trên sàn                                       ${SKU_sp_tren_san[0]}       ${ma_hang_KV[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}                ${SKU_sp_tren_san}      ${ten_sp_tren_san[0]}
                                                                    ...    ${gia_sp[0]}         ${so_luong_sp[0]}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           picking
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv}
    Đồng bộ lại hóa đơn imei lỗi                                    ${ma_hd_kv}
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                 Đang lấy hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           packaging
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           finished_packing
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                 Đã lấy hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           shipping
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                 Đang giao hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           successful_delivery
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                 Giao thành công

[Tiki] Imei Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - returned
    [Documentation]    NOTE: bật tự động chọn lô date khi tạo hoá đơn
    [Tags]    KOL-1832   order   tiki   api   system   dev
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki
    Lấy item id của sản phẩm                                        ${SKU_sp_tren_san[0]}
    Mapping hàng hóa trên sàn                                       ${SKU_sp_tren_san[0]}       ${ma_hang_KV[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}                ${SKU_sp_tren_san}      ${ten_sp_tren_san[0]}
                                                                    ...    ${gia_sp[0]}         ${so_luong_sp[0]}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           picking
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv}
    Đồng bộ lại hóa đơn imei lỗi                                    ${ma_hd_kv}
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                 Đang lấy hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           packaging
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           finished_packing
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                 Đã lấy hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           shipping
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                 Đang giao hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}           returned
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                 Đang chuyển hoàn