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
[Tiki] Đồng bộ đơn hàng có chứa hàng hóa ngừng kinh doanh
    [Tags]    KOL-17269    order    tiki    api   system   dev
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_sp_kv_nkd}                       ${ten_sp_kv_nkd}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}          ${ma_sp_kv_nkd}
    Ngừng kinh doanh hàng hóa                                       ${ma_sp_kv_nkd}
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                            ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    [Teardown]  Xoá hàng hoá KV qua API                             ${ma_sp_kv_nkd}

[Tiki] Đồng bộ đơn hàng có chứa hàng hóa không bán trực tiếp
    [Tags]      KOL-17270    order    tiki    api   system   dev
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_sp_kv_nkd}                       ${ten_sp_kv_nkd}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}          ${ma_sp_kv_nkd}
    Cập nhật hàng hóa theo API                                      pro                                   ${ma_sp_kv_nkd}       none  none   none      ban_truc_tiep=false
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}                          ${list_SKU_sp_tren_san_1}                   ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}               ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    [Teardown]  Xoá hàng hoá KV qua API                             ${ma_sp_kv_nkd}

[Tiki] Tạo đơn đặt hàng trên KV trạng thái processing
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV
    [Tags]     KOL-7750    order    tiki    api   system   smoke   dev
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                     ${list_ma_hang_KV_1[0]}           ${list_ten_sp_tren_san_1[0]}
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}     processing
    Kiểm tra trạng thái đơn hàng                                    ${ma_dh_kv}           Phiếu tạm

[Tiki] Tạo đơn đặt hàng trên KV trạng thái queueing
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV
    [Tags]    KOL-7751   order    tiki    system    api   dev
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}     queueing
    Kiểm tra trạng thái đơn hàng                                    ${ma_dh_kv}           Phiếu tạm

[Tiki] Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready_to_ship - shipping - successful_delivery -complete
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV. Đây là TC tạo đơn hàng với trạng thái canceled
    [Tags]     KOL-7753    tiki    smoke    dev   api   order    system
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}       ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng                                     ${get_ma_dh_tiki}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     picking
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang lấy hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     packaging
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     finished_packing
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đã lấy hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     shipping
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang giao hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     successful_delivery
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Giao thành công
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     complete
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Giao thành công