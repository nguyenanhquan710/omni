*** Settings ***
Resource            dong_bo_don_hang_hoa_don_kw.robot
Suite Setup         Login qua API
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
[Tiki] Kiểm tra đồng bộ phí đơn hàng tiki
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh_kv}
    Kiểm tra thông tin phí trả ĐTGH tại đơn đặt hàng                                ${ma_dh_kv}    "TikiFee\\",\\"Value\\":30000    "CompareDPrice":30000
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     picking
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang lấy hàng
    Kiểm tra thông tin phí trả ĐTGH tại hóa đơn                     ${ma_hd_kv}                           "TikiFee\\",\\"Value\\":30000    "CompareDPrice":30000
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     packaging
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     finished_packing
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     ready_to_ship
#    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đã lấy hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     shipping
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang giao hàng
    Lấy thông tin phí cần trả đối tác giao hàng sàn tiki theo mã hóa đơn                     ${ma_hd_kv}
    Lấy thông tin lịch sử giao hàng của đối tác Tiki theo mã hóa đơn     ${ma_hd_kv}

#    Kiểm tra hóa


djdjdk
    Kiểm tra thông tin phí trả ĐTGH tại hóa đơn     HDTIKI_8396

