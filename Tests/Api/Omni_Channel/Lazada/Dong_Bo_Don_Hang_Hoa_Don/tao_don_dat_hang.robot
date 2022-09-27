*** Settings ***
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource    tao_hoa_don_hh_thuong_kw.robot
Suite Setup        run keywords     Login qua API
...                AND              Kiểm tra hàng hóa KV đã được tạo           ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}

*** Variables ***
&{trang_thai_dic}                                   1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công    4=Đang chuyển hoàn    5=Đã chuyển hoàn
@{ten_san_pham_tren_san_case1}                      auto LZD CREATE ODER Bộ mỹ phẩm 04     AUTO mapping hh case 1 bánh ngọt     Auto invoice case thú bông xinh
@{ma_SKU_san_pham_tren_san_case1}                   BSH      automapcase11458796     BSXAuto1234
@{list_ma_hang_tren_kv}                             GHDCB002     automapcase11458796     AUTO mapping hh case 1 bánh ngọt
@{list_ten_san_pham_tren_kv}                        auto LZD CREATE ODER Bộ mỹ phẩm 0423      AUTO mapping hh case 1 bánh ngọt
@{list_so_luong_san_pham}                           1    1    2
@{list_don_gia_san_pham}                            90000     300000     100000

*** Test Cases ***
[Lazada] Tạo hàng hoá trên KV cho testcase chạy lần đầu tại môi trường mới
    [Tags]     	KOL-1703  lazada     dev   api      set_prepare
    Kiểm tra hàng hóa KV đã được tạo           ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}

[Lazada] Tạo đơn đặt hàng trên KV với sản phẩm thường trạng thái pending
    [Tags]     KOL-1652    lazada    smoke     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm                                        ${ten_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}  ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}     pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

[Lazada] Tạo đơn đặt hàng trên KV với sản phẩm thường trạng thái packed
    [Tags]     	KOL-1704  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm                                        ${ten_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}    ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     packed
    Chờ đến khi đơn đặt hàng thay đổi trạng thái                    ${ma_dh_kv}                             Phiếu tạm

[Lazada] Tạo đơn đặt hàng trên KV với sản phẩm thường trạng thái canceled
    [Tags]     	KOL-1705  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm                                        ${ten_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}    ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}       pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     canceled
    Chờ đến khi đơn đặt hàng thay đổi trạng thái                    ${ma_dh_kv}                             Đã hủy