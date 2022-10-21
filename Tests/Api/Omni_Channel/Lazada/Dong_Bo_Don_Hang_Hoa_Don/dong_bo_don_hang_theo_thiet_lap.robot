*** Settings ***
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    tao_hoa_don_hh_thuong_kw.robot

Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}

*** Variables ***
&{trang_thai_dic}                                   1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công    4=Đang chuyển hoàn    5=Đã chuyển hoàn
@{ten_san_pham_tren_san_case1}                      auto LZD CREATE ODER Bộ mỹ phẩm 04
@{ma_SKU_san_pham_tren_san_case1}                   BSH
@{list_ma_hang_tren_kv}                             GHDCB002
@{list_ten_san_pham_tren_kv}                        auto LZD CREATE ODER Bộ mỹ phẩm 0423
@{list_so_luong_san_pham}                           1
@{list_don_gia_san_pham}                            90000

*** Test Cases ***
[Lazada] Đồng bộ đơn hàng theo option tạo hôm nay
    [Tags]     KOL-7679    lazada     api
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada    is_sync_order=${False}
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}      ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}         ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}            pending
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada    is_sync_order=${True}              sync_order_formula_type=1    sync_order_formula=0
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

[Lazada] Đồng bộ đơn hàng theo option tạo sau khi thiết lập
    [Tags]     KOL-7680    lazada     api
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada    is_sync_order=${False}
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}      ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}         ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}            pending
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada    is_sync_order=${True}              sync_order_formula_type=1      sync_order_formula=-1
    Kiểm tra đơn hàng không tồn tại trong danh sách đặt hàng        ${ma_dh_kv}

[Lazada] Đồng bộ đơn hàng theo option tạo hoặc cập nhật từ hôm nay
    [Tags]     KOL-7681    lazada     api
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada    is_sync_order=${False}
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}      ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}         ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}            pending
    Bật/Tắt đồng bộ đơn hàng                                        lazada    is_sync_order=${True}              sync_order_formula_type=2    sync_order_formula=0
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

[Lazada] Đồng bộ đơn hàng theo option tạo hoặc cập nhật sau khi thiết lập
    [Tags]     KOL-7682    lazada     api
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada    is_sync_order=${False}
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}      ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}         ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}            pending
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada    is_sync_order=${True}              sync_order_formula_type=2      sync_order_formula=-1
    Kiểm tra đơn hàng không tồn tại trong danh sách đặt hàng        ${ma_dh_kv}