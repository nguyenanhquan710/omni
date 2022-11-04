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

*** Test Cases ***
[Tiki] Đồng bộ đơn hàng theo option tạo hôm nay
    [Tags]    KOL-7698   order   tiki  api   #system    dev
    [Setup]    Kiểm tra hàng hóa KV đã được tạo                     ${list_ma_hang_KV_1[0]}           ${list_ten_sp_tren_san_1[0]}
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki    is_sync_order=${False}
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Bật/Tắt đồng bộ đơn hàng                                        tiki    is_sync_order=${True}    sync_order_formula_type=1    sync_order_formula=0
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

[Tiki] Đồng bộ đơn hàng theo option tạo sau khi thiết lập
    [Tags]    KOL-7699   order   tiki   api   #system    dev
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki    is_sync_order=${False}
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Bật/Tắt đồng bộ đơn hàng                                        tiki    is_sync_order=${True}    sync_order_formula_type=1     sync_order_formula=-1
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

[Tiki] Đồng bộ đơn hàng theo option tạo hoặc cập nhật kể từ hôm nay
    [Tags]    KOL-7700   order   tiki   api   #system    dev
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki    is_sync_order=${False}
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Bật/Tắt đồng bộ đơn hàng                                        tiki    is_sync_order=${True}    sync_order_formula_type=2    sync_order_formula=0
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

[Tiki] Đồng bộ đơn hàng theo option tạo hoặc cập nhật sau khi thiết lập
    [Tags]    KOL-7701   order   tiki   api   #system    dev
    Lấy thông tin cấu hình thiết lập                                tiki
    Bật/Tắt đồng bộ đơn hàng                                        tiki    is_sync_order=${False}
    Lấy item id của sản phẩm                                        ${list_SKU_sp_tren_san_1[0]}
    Mapping hàng hóa trên sàn                                       ${list_SKU_sp_tren_san_1[0]}  ${list_ma_hang_KV_1[0]}
    Tạo đơn đặt hàng trên sàn tiki                                  ${tiki_shop}       ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Bật/Tắt đồng bộ đơn hàng                                        tiki    is_sync_order=${True}    sync_order_formula_type=2     sync_order_formula=-1
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}