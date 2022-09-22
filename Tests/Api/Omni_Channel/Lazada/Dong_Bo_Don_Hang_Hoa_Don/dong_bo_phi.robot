*** Settings ***
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    tao_hoa_don_hh_thuong_kw.robot
Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}

*** Variables ***
&{trang_thai_dic}                            1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công    4=Đang chuyển hoàn    5=Đã chuyển hoàn
@{ten_san_pham_tren_san}                     Xịt khoáng
@{ma_SKU_san_pham_tren_san}                  nhung00
@{list_ma_hang_tren_kv}                      12771feeLZD
@{list_ten_san_pham_tren_kv}                 Kiểm tra tạo phí lzd 1277xFeeLZD
@{list_so_luong_san_pham}                    1
@{list_don_gia_san_pham}                     89000

*** Test Cases ***
[Lazada] Kiểm tra luồng đơn mới + hóa đơn mới đối với các fee_type trong danh sách ignore
#    [Tags]     KOL-12771    lazada    smoke     dev   api    order
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san[0]}          ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san}             pending
    Post webhook Lazada                                             ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san}             ${list_don_gia_san_pham}            ready_to_ship
    Tạo phí cho đơn hàng                                            ${ma_dh}
    Post webhook Lazada                                             ${ma_dh_kv}
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý

*** Keywords ***
Tạo phí cho đơn hàng
    [Arguments]     ${ma_hd_kv}
    &{dict_1}    create dictionary     19=-30000    27=20000    49=-15000    1023=25000
    Tạo phí Lazada    ${ma_hd_kv}    &{dict_1}