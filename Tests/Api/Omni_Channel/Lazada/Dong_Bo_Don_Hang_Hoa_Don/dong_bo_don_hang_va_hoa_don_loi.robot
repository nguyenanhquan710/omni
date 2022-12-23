*** Settings ***
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    tao_hoa_don_hh_thuong_kw.robot

Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${ma_sp_KV_lodate[0]}              ${ten_sp_tren_KV_lodate[0]}
*** Variables ***
&{trang_thai_dic}                                   1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công    4=Đang chuyển hoàn    5=Đã chuyển hoàn
@{ten_san_pham_tren_san_case1}                      Dầu gội jasdi
@{ma_SKU_san_pham_tren_san_case1}                   Jasdi01
@{list_ma_hang_tren_kv}                             LzdOr01
@{list_ten_san_pham_tren_kv}                        Xà bông jasdi
@{list_so_luong_san_pham}                           1
@{list_don_gia_san_pham}                            90000
@{ten_sp_tren_san_lodate}                           Kem nền 4
@{ma_SKU_sp_tren_san_lodate}                        222222222
@{ten_sp_tren_KV_lodate}                            Auto đồng bộ hoá đơn lỗi hàng loạt xgbdgw
@{ma_sp_KV_lodate}                                  AutoInvocedError45772
@{so_luong_sp_lodate}                               1
@{so_tien_lodate}                                   20000

*** Test Cases ***
[Lazada] Đồng bộ đơn hàng thành công qua danh sách lỗi khi chưa liên kết hh giữa sàn và KV
    [Tags]     KOL-1651    lazada    smoke    system   dev   api    order
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}    ${ma_SKU_san_pham_tren_san_case1[0]}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                ${ma_SKU_san_pham_tren_san_case1}[0]
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}     pending
    Kiểm tra đơn hàng trong danh sách lỗi                           ${ma_dh_kv}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}  ${list_ma_hang_tren_kv[0]}
    Đồng bộ lại đơn hàng lỗi                                        ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

[Lazada] Đồng bộ hóa đơn thành công qua danh sách lỗi khi không đủ tồn
    [Tags]     	KOL-1700  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật đồng bộ tồn                                                 lazada
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      false
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho       False
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}    ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}        ${list_ma_hang_tren_kv[0]}
    Thay đổi số lượng tồn kho của sản phẩm                          ${list_ma_hang_tren_kv[0]}                  0
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}           pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}           ${list_don_gia_san_pham}            ready_to_ship
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv}      Không đủ số lượng tồn kho cho sản phẩm ${list_ten_san_pham_tren_kv[0]}
    Thay đổi số lượng tồn kho của sản phẩm                          ${list_ma_hang_tren_kv[0]}                  1000
    Đồng bộ lại danh sách hóa đơn lỗi                               ${ma_hd_kv}
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                          Đang xử lý

[Lazada] Tạo hóa đơn thành công với hàng hóa không đủ tồn
    [Tags]     	KOL-16750  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật đồng bộ tồn                                                 lazada
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      false
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật Bán hàng, Chuyển hàng, Trả hàng nhập, Sản xuất, Xuất hủy khi hết tồn kho       False
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}    ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}        ${list_ma_hang_tren_kv[0]}
    Thay đổi số lượng tồn kho của sản phẩm                          ${list_ma_hang_tren_kv[0]}                  0
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}           pending
    chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}           ${list_don_gia_san_pham}            ready_to_ship
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang xử lý
    Chờ đến khi vận đơn thay đổi trạng thái                         ${ma_hd_kv}                             Đang giao hàng

[Lazada] Đồng bộ tất cả đơn đặt hàng khi không đủ tồn cho cho hàng hoá thường
#    [Tags]     	KOL-1701  lazada     system     dev   api    order
    # TC này bỏ vì chức năng tạo đơn hàng lỗi với hàng hóa không đủ tồn không sử dụng nữa
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật đồng bộ tồn                                                 lazada
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      ${false}
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}      ${ma_SKU_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}        ${list_ma_hang_tren_kv[0]}
    Thay đổi số lượng tồn kho của sản phẩm                          ${list_ma_hang_tren_kv[0]}                  0
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}           pending
    Kiểm tra đơn hàng trong danh sách lỗi                           ${ma_dh_kv}
    Đặt tên đơn hàng theo mã đơn hàng                               ${ma_dh_kv}                                 don_hang_1
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}           pending
    Kiểm tra đơn hàng trong danh sách lỗi                           ${ma_dh_kv}
    Đặt tên đơn hàng theo mã đơn hàng                               ${ma_dh_kv}                                 don_hang_2
    Cộng thêm tồn kho theo số lượng khách đặt hàng                  ${list_ma_hang_tren_kv[0]}                  1
    Đồng bộ lại đơn hàng lỗi                                        ${don_hang_1}
    Chờ đến khi đơn hàng tạo thành công                             ${don_hang_1}
    Đồng bộ lại đơn hàng lỗi                                        ${don_hang_2}
    Kiểm tra không đồng bộ thành công đơn hàng lỗi                  ${don_hang_2}

[Lazada] Đồng bộ tất cả hoá đơn cho hàng hoá lô date
    [Tags]     	KOL-1702    lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada                                 auto_sync_batch_expire=${False}
    Lấy item id của sản phẩm trên sàn                               ${lazada_shop}                         ${ma_SKU_sp_tren_san_lodate[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_sp_tren_san_lodate[0]}        ${ma_sp_KV_lodate[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_sp_tren_san_lodate}           pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_sp_tren_san_lodate}           ${so_tien_lodate}            ready_to_ship
    Log mã hóa đơn                                                  ma_hd_kv_1                             ${ma_hd_kv}
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv_1}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_sp_tren_san_lodate}           pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_sp_tren_san_lodate}           ${so_tien_lodate}            ready_to_ship
    Log mã hóa đơn                                                  ma_hd_kv_2                             ${ma_hd_kv}
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv_2}
    Đồng bộ tất cả 2 hóa đơn bao gồm 1 đơn đã thêm lodate           ${ma_hd_kv_1}                          ${so_luong_sp_lodate[0]}     ${ma_hd_kv_2}
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv_1}                          Đang xử lý
    Kiểm tra hóa đơn trong danh sách lỗi                            ${ma_hd_kv_2}
    [Teardown]   run keywords   Lấy thông tin cấu hình thiết lập    lazada
    ...                         AND
    ...                         Bật/Tắt đồng bộ đơn hàng            lazada    auto_sync_batch_expire=${True}