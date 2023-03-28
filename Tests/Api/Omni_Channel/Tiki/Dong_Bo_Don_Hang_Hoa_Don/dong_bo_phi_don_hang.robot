*** Settings ***
Resource            dong_bo_don_hang_hoa_don_kw.robot
Suite Setup         Login qua API
*** Variables ***
@{list_SKU_sp_tren_san_1}                   12111800
@{list_ten_sp_tren_san_1}                   Gấu Bông Gối Ôm Hình Hải Cẩu Dễ Thương Vải 3D Siêu Mịn 50cm Quà Tặng Độc Lạ
@{list_gia_sp_1}                            46000
@{list_so_luong_sp_1}                       2
@{list_ten_sp_KV_1}                         Auto create oder Tiki Bút bi
@{list_ma_hang_KV_1}                        ATtikicreateODERcase1
@{thanh_tien_1}                             12000
# phí cho đơn lỗi
${ma_sp_kv_lodate}                          ma_sp_lodate_13842
${ten_sp_kv_lodate}                         sản phẩm test đồng bộ phí sàn Tiki
@{list_sku_hh_lodate}                       2kkk
@{list_ten_hh_lodate}                       Gấu Bông Bò Chăm Chỉ (Cao 100 Cm) Gb02 - 1m5 siêu to (2 lớp)
*** Test Cases ***
[Tiki] Kiểm tra đồng bộ phí đơn hàng tiki
    [Tags]      KOL-18401    order     tiki   api    system     dev
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Lấy thông tin phí trước khi tạo đơn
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
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đã lấy hàng
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     shipping
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang giao hàng
    Kiểm tra phí trả đối tác giao hàng sau khi tạo hóa đơn          ${dtgh_fee_before}
    Kiểm tra thông tin phí trả ĐTGH tại Đối tác                     ${ma_hd_kv}
    Kiểm tra thông tin lịch sử giao hàng tại Đối tác                ${ma_hd_kv}    'StatusName': 'Đang giao hàng'

[Tiki] Kiểm tra đồng bộ phí đơn hàng Tiki khi đồng bộ qua DS hóa đơn lỗi
    [Tags]    KOL-18502    order     tiki   api    system     dev
    [Setup]    Kiểm tra hàng hóa lodate KV đã được tạo              ${ma_sp_kv_lodate}           ${ten_sp_kv_lodate}
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki    auto_sync_batch_expire=${False}
    Lấy item id của sản phẩm                                        ${list_sku_hh_lodate[0]}
    Mapping hàng hóa trên sàn                                       ${list_sku_hh_lodate[0]}    ${ma_sp_kv_lodate}
    Lấy thông tin phí trước khi tạo đơn
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_sku_hh_lodate}       ${list_ten_hh_lodate}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}     ready_to_ship
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv}
    ...     ${ma_sp_kv_lodate}: chưa xác định Lô/date để tạo hóa đơn;
    Đồng bộ lại hóa đơn lodate lỗi                                  ${ma_hd_kv}     1
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}   Đã lấy hàng
    Kiểm tra thông tin phí trả ĐTGH tại hóa đơn                     ${ma_hd_kv}                           "TikiFee\\",\\"Value\\":30000    "CompareDPrice":30000
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     packaging
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     finished_packing
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     ready_to_ship
    Kiểm tra phí trả đối tác giao hàng sau khi tạo hóa đơn          ${dtgh_fee_before}
    Kiểm tra thông tin phí trả ĐTGH tại Đối tác                     ${ma_hd_kv}
    Kiểm tra thông tin lịch sử giao hàng tại Đối tác                ${ma_hd_kv}    'StatusName': 'Đang giao hàng'