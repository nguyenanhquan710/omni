*** Settings ***
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    tao_hoa_don_hh_thuong_kw.robot
Suite Setup        run keywords     Login qua API

*** Variables ***
&{trang_thai_dic}                                   1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công    4=Đang chuyển hoàn    5=Đã chuyển hoàn
@{ten_san_pham_tren_san_case1}                      auto LZD CREATE ODER Bộ mỹ phẩm 04
@{ma_SKU_san_pham_tren_san_case1}                   BSH
@{list_ma_hang_tren_kv}                             GHDCB002
@{list_ten_san_pham_tren_kv}                        auto LZD CREATE ODER Bộ mỹ phẩm 0423
@{list_so_luong_san_pham}                           1
@{list_don_gia_san_pham}                            90000

&{trang_thai_dic}                                   1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công    4=Đang chuyển hoàn    5=Đã chuyển hoàn
@{ten_sp_tren_san_lodate}                           Kem nền xinh
@{ma_SKU_sp_tren_san_lodate}                        68477287
@{ten_sp_tren_KV_lodate}                            auto đồng bộ đơn hàng lô date
@{ma_sp_KV_lodate}                                  autotestlodate
@{so_luong_sp_lodate}                               1
@{so_tien_lodate}                                   20000

*** Test Cases ***
[Lazada] Kiểm tra thời gian đồng bộ hóa đơn bằng thời gian xác nhận đơn trên sàn
    [Tags]    KOL-15923    lazada    smoke    system   dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada     sync_order_sale_time_type=1
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}    ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}       pending
    Tạo event time cho đơn hàng lazada qua API                      ${ma_dh}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Lấy thông tin đơn đặt hàng                                      ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}        ready_to_ship
    Lấy thông tin event time                                        ${ma_dh}
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Chờ xử lý
    Lấy thông tin hóa đơn                                           ${ma_hd_kv}
    kiểm tra event time với purchase_date hóa đơn                   ${ma_hd_kv}         ${event_time}

[Lazada] Kiểm tra thời gian đồng bộ hóa đơn bằng thời gian xác nhận đơn trên sàn khi qua danh sách hóa đơn lỗi
    [Tags]    KOL-19398    lazada    smoke    system   dev   api    order
    Kiểm tra hàng hóa lodate KV đã được tạo                         ${ma_sp_KV_lodate[0]}   ${ten_sp_tren_KV_lodate[0]}       ten_lo=lô A
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada     sync_order_sale_time_type=1
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_sp_tren_san_lodate[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_sp_tren_san_lodate[0]}         ${ma_sp_KV_lodate[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_sp_tren_san_lodate}            pending
    Tạo event time cho đơn hàng lazada qua API                      ${ma_dh}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_sp_tren_san_lodate}            ${so_tien_lodate}            ready_to_ship
    Lấy thông tin event time                                        ${ma_dh}
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv}
    Đồng bộ lại hóa đơn lodate lỗi                                  ${ma_hd_kv}                             ${so_luong_sp_lodate}
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Chờ xử lý
    Lấy thông tin hóa đơn                                           ${ma_hd_kv}
    kiểm tra event time với purchase_date hóa đơn                   ${ma_hd_kv}         ${event_time}

*** Keywords ***
Lấy thông tin event time
    [Arguments]      ${ma_dh}
     ${event_time}    Tạo event time cho đơn hàng lazada qua API                  ${ma_dh}
     set test variable    ${event_time}     ${event_time}

kiểm tra event time với purchase_date hóa đơn
    [Arguments]          ${ma_hd_kv}      ${event_time}
    ${purchase_date}     get purchase_date hóa đơn         ${ma_hd_kv}
    ${event_date}   set variable    ${event_time}
    ${value}   evaluate    ${purchase_date}*1000 - ${event_date}
    should be true    ${value}<30000