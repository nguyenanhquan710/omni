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

@{list_SKU_sp_tren_san_2}                   TIKI1102
@{list_ten_sp_tren_san_2}                   GẤU BÔNG set 3 ANH EM NHÀ GẤU
@{list_gia_sp_2}                            14000
@{list_so_luong_sp_2}                       1
@{list_ten_sp_KV_2}                         Auto tạo đơn đặt hàng lỗi Tiki son môi
@{list_ma_hang_KV_2}                        ATtikicreateODERError123
@{thanh_tien_2}                             14000

*** Test Cases ***
[Tiki] Check thời gian ở hóa đơn khi thiết lập = thời gian tạo đơn trên sàn
    [Tags]     KOL-18999    tiki    smoke    dev   api   order    system
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki    sync_order_sale_time_type=1
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}       ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Lấy thời gian hiện tại
    Kiểm tra thông tin đơn hàng                                     ${get_ma_dh_tiki}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     picking
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang lấy hàng
    Kiểm tra thời gian đồng bộ hóa đơn                              ${ma_hd_kv}

[Tiki] Check thời gian ở hóa đơn khi thiết lập = thời gian xác nhận đơn trên sàn
    [Tags]     KOL-19002    tiki    smoke    dev   api   order    system
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki    sync_order_sale_time_type=2
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}       ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

    Kiểm tra thông tin đơn hàng                                     ${get_ma_dh_tiki}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     picking
    Lấy thời gian hiện tại
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang lấy hàng
    Kiểm tra thời gian đồng bộ hóa đơn                              ${ma_hd_kv}

[Tiki] Check đồng bộ lại hóa đơn lỗi khi thiết lập = thời gian tạo đơn trên sàn
    [Tags]    KOL-19004    lazada    smoke    system   dev   api    order
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki    sync_order_sale_time_type=1
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      False
    Bật Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho       False
    Update product thr API                                          none     ${list_ma_hang_KV_2[0]}  none  none   0
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_2[0]}  ${list_ma_hang_KV_2[0]}
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_2[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_2}       ${list_ten_sp_tren_san_2}
                                                                    ...    ${list_gia_sp_2}                 ${list_so_luong_sp_2}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${get_ma_dh_tiki}                     picking
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv}      Không đủ số lượng tồn kho cho sản phẩm ${list_ten_sp_tren_san_2}[0]
    Update product thr API                                          none     ${list_ma_hang_KV_2[0]}  none  none   1000
    Đồng bộ lại danh sách hóa đơn lỗi                               ${ma_hd_kv}
    Lấy thời gian hiện tại
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Đang lấy hàng
    Kiểm tra thời gian đồng bộ hóa đơn                              ${ma_hd_kv}

*** Keywords ***
Lấy thời gian hiện tại
    ${time}  get timestamp
    set test variable    ${time}    ${time}

Kiểm tra thời gian đồng bộ hóa đơn
    [Arguments]    ${ma_hd_kv}
    ${purchase_date}     get purchase_date hóa đơn         ${ma_hd_kv}
    ${value}   evaluate    ${purchase_date}*1000 - ${time}*1000
    should be true    ${value}<30000