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
@{list_hh_ngung_kd}                                 SKU111
${id_hh_ngung_kd}                                   10011443080
@{list_hh_khong_ban_tt}                             1162509
${ma_hh_ngung_kd_kv}                                47dw8lazada
${ten_hh_ngung_kd}                                  Tạo đơn lazada với hh ngừng KD
${ma_hh_ko_ban_tt_kv}                               478dh2u4ilazada
${ten_hh_ko_ban_tt_kv}                              Tạo đơn lazada với hh không bán trực tiếp
*** Test Cases ***
[Lazada] Tạo đơn đặt hàng và hóa đơn với hàng hóa Không bán trực tiếp
    [Tags]     	KOL-17264  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${list_hh_khong_ban_tt[0]}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_ko_ban_tt_kv}      ${ten_hh_ko_ban_tt_kv}
    Update Product Thr API                                          pro    ${ma_hh_ko_ban_tt_kv}      none    none      none    ban_truc_tiep=false
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                             ${list_hh_khong_ban_tt}[0]   ${ma_hh_ko_ban_tt_kv}
    Tạo đơn đặt hàng trên sàn lazada                                ${list_hh_khong_ban_tt}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${list_hh_khong_ban_tt}       ${list_don_gia_san_pham}     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Chờ xử lý
    Chuyển trạng thái đơn hàng                                      ${list_hh_khong_ban_tt}       ${list_don_gia_san_pham}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang giao hàng
    Chuyển trạng thái đơn hàng                                      ${list_hh_khong_ban_tt}       ${list_don_gia_san_pham}     delivered
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Giao thành công

[Lazada] Tạo đơn đặt hàng và hóa đơn với hàng hóa ngừng kinh doanh
    [Tags]     	KOL-17265  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${list_hh_ngung_kd[0]}
    Kiểm tra hàng hóa KV đã được tạo                                ${ma_hh_ngung_kd_kv}      ${ten_hh_ngung_kd}
    Bật/Tắt Ngừng kinh doanh hàng hóa                               ${ma_hh_ngung_kd_kv}      ngung_kinh_doanh_stt=false
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                            ${id_hh_ngung_kd}    ${ma_hh_ngung_kd_kv}
    Bật/Tắt Ngừng kinh doanh hàng hóa                               ${ma_hh_ngung_kd_kv}      ngung_kinh_doanh_stt=true
    Tạo đơn đặt hàng trên sàn lazada                                ${list_hh_ngung_kd}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${list_hh_ngung_kd}       ${list_don_gia_san_pham}     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Chờ xử lý
    Chuyển trạng thái đơn hàng                                      ${list_hh_ngung_kd}       ${list_don_gia_san_pham}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang giao hàng
    Chuyển trạng thái đơn hàng                                      ${list_hh_ngung_kd}       ${list_don_gia_san_pham}     delivered
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Giao thành công

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship
    [Tags]     	KOL-1653  lazada     smoke     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}    ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship_pending
    [Tags]     	KOL-1707  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}    ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     packed
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     ready_to_ship_pending
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Chờ xử lý

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship - shipped - delivered
    [Tags]     	KOL-1708  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}    ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Chờ xử lý
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang giao hàng
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     delivered
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Giao thành công

[Lazada] Tạo hoá đơn ready_to_ship - shipped - shipped_back_success
    [Tags]     	KOL-1709  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}    ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Chờ xử lý
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang giao hàng
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     shipped_back_success
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Hoàn thành
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đã chuyển hoàn

[Lazada] Tạo hoá đơn ready_to_ship - shipped- failed_delivery
    [Tags]     	KOL-1710  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}    ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Chờ xử lý
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang giao hàng
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     failed_delivery
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang chuyển hoàn









