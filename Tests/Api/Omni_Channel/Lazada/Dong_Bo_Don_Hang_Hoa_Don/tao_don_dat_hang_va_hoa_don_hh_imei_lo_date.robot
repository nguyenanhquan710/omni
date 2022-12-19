*** Settings ***
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    tao_hoa_don_hh_thuong_kw.robot

Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa imei KV đã được tạo        ${list_ma_hang_tren_kv_case_Imei[0]}         ${list_ten_san_pham_tren_kv_case_Imei[0]}
...                AND              Kiểm tra hàng hóa lodate KV đã được tạo           ${ma_sp_KV_lodate[0]}              ${ten_sp_tren_KV_lodate[0]}

*** Variables ***
&{trang_thai_dic}                                   1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công    4=Đang chuyển hoàn    5=Đã chuyển hoàn
@{ten_sp_tren_san_lodate}                           Kem nền xinh
@{ma_SKU_sp_tren_san_lodate}                        68477287
@{ten_sp_tren_KV_lodate}                            Auto đồng bộ hoá đơn lỗi hàng loạt xgbdgw
@{ma_sp_KV_lodate}                                  AutoInvocedError45772
@{so_luong_sp_lodate}                               1
@{so_tien_lodate}                                   20000
#  => NOTE: nếu kiểm tra thấy đơn hàng về trong đơn hàng lỗi, kiểm tra số lượng tồn kho
# => chạy sản phẩm mới tao, thêm mới SKU trên tool https://kvpos.com:55023/    (admin 123)
@{ten_san_pham_tren_san_case_Imei}                              kem nền 2
@{ma_SKU_san_pham_tren_san_case_Imei}                           SPKNPLTN123
@{list_ma_hang_tren_kv_case_Imei}                               ImeiLZDcreatedInvoice14
@{list_ten_san_pham_tren_kv_case_Imei}                          Auto tạo hoá đơn với hàngImei
@{list_so_luong_san_pham}                                       1
@{list_don_gia_san_pham}                                        20000

*** Test Cases ***
[Lazada] Tạo hoá đơn Imei ready_to_ship - shipped -shipped_back_success
    [Tags]     KOL-1715    lazada     system   dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                                ${ma_SKU_san_pham_tren_san_case_Imei[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case_Imei[0]}      ${list_ma_hang_tren_kv_case_Imei[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case_Imei}         pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case_Imei}         ${list_don_gia_san_pham}            ready_to_ship
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv}
    Đồng bộ lại hóa đơn imei lỗi                                    ${ma_hd_kv}
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                                   Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                                   Chờ xử lý
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case_Imei}                  ${list_don_gia_san_pham}            shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                                   Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                                   Đang giao hàng
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case_Imei}                  ${list_don_gia_san_pham}            shipped_back_success
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                                   Hoàn thành
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                                   Đã chuyển hoàn

[Lazada] Tạo hoá đơn hàng Lô date ready_to_ship - shipped - shipped_back_success case tắt tự động chọn hàng lô date
    [Tags]     KOL-1716    lazada     system   dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_sp_tren_san_lodate[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_sp_tren_san_lodate[0]}         ${ma_sp_KV_lodate[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_sp_tren_san_lodate}            pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_sp_tren_san_lodate}            ${so_tien_lodate}            ready_to_ship
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv}
    Đồng bộ lại hóa đơn lodate lỗi                                  ${ma_hd_kv}                             ${so_luong_sp_lodate}
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Chờ xử lý
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_sp_tren_san_lodate}            ${so_tien_lodate}            shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang giao hàng
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_sp_tren_san_lodate}            ${so_tien_lodate}            shipped_back_success
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Hoàn thành
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đã chuyển hoàn

[Lazada] Tạo hoá đơn hàng Lô date ready_to_ship - shipped - shipped_back_success case Bật tự động chọn hàng lô date
    [Tags]     KOL-1717    lazada     system   dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada                                  auto_sync_batch_expire=${True}
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                          ${ma_SKU_sp_tren_san_lodate[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_sp_tren_san_lodate[0]}         ${ma_sp_KV_lodate[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_sp_tren_san_lodate}            pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_sp_tren_san_lodate}            ${so_tien_lodate}            ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Chờ xử lý
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_sp_tren_san_lodate}            ${so_tien_lodate}            shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang giao hàng
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_sp_tren_san_lodate}            ${so_tien_lodate}            shipped_back_success
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Hoàn thành
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đã chuyển hoàn