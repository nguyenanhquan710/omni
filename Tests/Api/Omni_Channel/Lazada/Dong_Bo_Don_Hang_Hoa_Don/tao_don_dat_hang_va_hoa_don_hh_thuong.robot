*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API
Test Setup         Kiểm tra hàng hóa KV đã được tạo           ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}
*** Variables ***
&{trang_thai_dic}                                   1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công    5=Đã chuyển hoàn
@{ten_san_pham_tren_san_case1}                      auto LZD CREATE ODER Bộ mỹ phẩm 04
@{ma_SKU_san_pham_tren_san_case1}                   BSH
@{list_ma_hang_tren_kv}                             GHDCB002
@{list_ten_san_pham_tren_kv}                        auto LZD CREATE ODER Bộ mỹ phẩm 0423
@{list_so_luong_san_pham}                           1
@{list_don_gia_san_pham}                            90000

*** Test Cases ***
[Lazada] Đồng bộ đơn hàng thành công qua danh sách lỗi khi chưa liên kết hh giữa sàn và KV
    [Tags]     KOL-1651    lazada    smoke    system   dev   api    order
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm                                        ${ten_san_pham_tren_san_case1[0]}
    Kiểm tra chưa có liên kết hh đối với sp trên sàn                ${ma_SKU_san_pham_tren_san_case1}[0]
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}     pending
    Kiểm tra đơn hàng trong danh sách lỗi                           ${ma_dh_kv}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}  ${list_ma_hang_tren_kv[0]}
    Đồng bộ lại đơn hàng lỗi                                        ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

[Lazada] Tạo đơn đặt hàng trên KV với sản phẩm thường trạng thái pending
    [Tags]     KOL-1652    lazada    smoke     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm                                        ${ten_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}  ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}     pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship
    [Tags]     	KOL-1653  lazada     smoke     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy item id của sản phẩm                                        ${ten_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}  ${list_ma_hang_tren_kv[0]}
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}     pending
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}     ${list_don_gia_san_pham}     ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}                           Chờ xử lý

[Lazada] Đồng bộ đơn hàng thành công qua danh sách lỗi khi không đủ tồn
    [Tags]     	KOL-1700  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật đồng bộ tồn                                                 lazada
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      false
    Lấy item id của sản phẩm                                        ${ten_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}        ${list_ma_hang_tren_kv[0]}
    Thay đổi số lượng tồn kho của sản phẩm                          ${list_ma_hang_tren_kv[0]}                  0
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}           pending
    Kiểm tra đơn hàng trong danh sách lỗi                           ${ma_dh_kv}
    Thay đổi số lượng tồn kho của sản phẩm                          ${list_ma_hang_tren_kv[0]}                  99999
    Đồng bộ lại đơn hàng lỗi                                        ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}

[Lazada] Đồng bộ tất cả đơn đặt hàng khi không đủ tồn cho cho hàng hoá thường
    [Tags]     	KOL-1701  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật đồng bộ tồn                                                 lazada
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      false
    Lấy item id của sản phẩm                                        ${ten_san_pham_tren_san_case1[0]}
    Mapping hàng hóa trên sàn                                       ${ma_SKU_san_pham_tren_san_case1[0]}        ${list_ma_hang_tren_kv[0]}
    Thay đổi số lượng tồn kho của sản phẩm                          ${list_ma_hang_tren_kv[0]}                  0
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}           pending
    Kiểm tra đơn hàng trong danh sách lỗi                           ${ma_dh_kv}
    Thay đổi số lượng tồn kho của sản phẩm                          ${list_ma_hang_tren_kv[0]}                  99999
    Đồng bộ lại đơn hàng lỗi                                        ${ma_dh_kv}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Thay đổi số lượng tồn kho của sản phẩm                          ${list_ma_hang_tren_kv[0]}                  1
    Tạo đơn đặt hàng trên sàn lazada                                ${ma_SKU_san_pham_tren_san_case1}           pending
    Kiểm tra đơn hàng trong danh sách lỗi                           ${ma_dh_kv}
    Đồng bộ lại đơn hàng lỗi                                        ${ma_dh_kv}
    Kiểm tra không đồng bộ thành công đơn hàng lỗi                  ${ma_dh_kv}

[Lazada] Tạo hàng hoá trên KV cho testcase chạy lần đầu tại môi trường mới
    [Tags]     	KOL-1703  lazada     dev   api      set_prepare
    Kiểm tra hàng hóa KV đã được tạo           ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}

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
    Chuyển trạng thái đơn hàng                                      ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}     cancelled
    Chờ đến khi đơn đặt hàng thay đổi trạng thái                    ${ma_dh_kv}                             Đã hủy

[Lazada] Tạo hàng hoá trên KV cho testcase chạy lần đầu tại môi trường mới
    [Tags]     	KOL-1706  lazada     dev   api      set_prepare
    Kiểm tra hàng hóa KV đã được tạo           ${list_ma_hang_tren_kv[0]}         ${list_ten_san_pham_tren_kv[0]}

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship_pending
    [Tags]     	KOL-1707  lazada     system     dev   api    order
    Lấy thông tin cấu hình thiết lập                                lazada
    Bật/Tắt đồng bộ đơn hàng                                        lazada
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Tùy chọn cho phép đặt hàng khi hết tồn kho                      true
    Lấy item id của sản phẩm                                        ${ten_san_pham_tren_san_case1[0]}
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
    Lấy item id của sản phẩm                                        ${ten_san_pham_tren_san_case1[0]}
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
    Lấy item id của sản phẩm                                        ${ten_san_pham_tren_san_case1[0]}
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

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get lazada channel id thr API    ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_lazada}      ${ma_sp_kv}
    run keyword and ignore error          Delete product mapping Lazada                    ${lazada_shop}   ${ma_sp_kv}       ${item_id}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada              ${ma_sku_lazada}  ${ma_sp_kv}

Lấy item id của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${item_id}  ${parent_item_id}  ${item_sku}  Get item id and parent item id in Lazada by kv product name     ${lazada_shop}   ${ma_sp_kv}
    set test variable    ${item_id}             ${item_id}
    set test variable    ${parent_item_id}      ${parent_item_id}
    set test variable    ${item_sku}            ${item_sku}

Tạo đơn đặt hàng trên sàn Lazada
    [Arguments]    ${list_sku_san_pham}    ${oder_status}
    ${info}     Tạo đơn đặt hàng Lazada qua API     ${list_sku_san_pham}    ${oder_status}
    ${order_number}     get from dictionary    ${info}     ma_dh_lazada
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${get_oder_id}    Get order id by order number thr API    ${order_number}
    ${ma_dh_kv}   Set Variable    DHLZD_${get_oder_id}
    ${ma_hoa_don_kv}   Set Variable    HDLZD_${get_oder_id}.1
    set test variable    ${ma_dh_kv}     ${ma_dh_kv}
    set test variable    ${dien_thoai}   ${dien_thoai}
    set test variable    ${dia_chi}      ${dia_chi}
    set test variable    ${phuong_xa}    ${phuong_xa}
    set test variable    ${ma_hd_kv}     ${ma_hoa_don_kv}
    set test variable    ${ten_kh}       ${ten_kh}
    set test variable    ${order_number}    ${order_number}
    set test variable    ${ma_dh}         ${get_oder_id}
    log to console       check mã đơn hàng ${ma_dh_kv}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}
    run keyword if    '${check}'=='False'    Fail    Không tạo đơn hàng thành công

Chuyển trạng thái đơn hàng
    [Arguments]    ${list_sku}    ${list_price}    ${status}
    wait until keyword succeeds    ${retry}     1s     Update status order Lazada    ${order_number}      ${list_sku}    ${list_price}     ${ten_kh}   ${dien_thoai}    ${dia_chi}    ${phuong_xa}   ${status}

Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra trạng thái hóa đơn    ${ma_hd_kv}     ${trang_thai}

Kiểm tra trạng thái hóa đơn
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    ${response}    Lấy thông tin hóa đơn    ${ma_hd_kv}
#    ${get_trang_thai}   get value from json      ${response.json()}     $..DeliveryDetail.Status
#    ${get_trang_thai}   convert to string    ${get_trang_thai[0]}
#    ${get_trang_thai}   get from dictionary      ${trang_thai_dic}      ${get_trang_thai}
    ${get_trang_thai}   get value from json    ${response.json()}       $.StatusValue
    ${get_trang_thai}   convert to string    ${get_trang_thai[0]}
    should be equal as strings    ${get_trangthai}     ${trang_thai}

Kiểm tra trạng thái đơn hàng
    [Arguments]    ${ma_hd_kv}      ${trang_thai}
    ${get_trangthai_in_order}       Get trạng thái đơn đặt hàng    ${ma_hd_kv}
    should be equal as strings      ${get_trangthai_in_order}      ${trang_thai}

Chờ đến khi đơn đặt hàng thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}      ${trang_thai}
    wait until keyword succeeds    ${retry}x    ${retry_interval}   Kiểm tra trạng thái đơn hàng    ${ma_hd_kv}      ${trang_thai}

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Lazada           ${lazada_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${sku_sp_san}

Thay đổi số lượng tồn kho của sản phẩm
    [Arguments]    ${ma_sp_kv}      ${ton_moi}
    ${ton_moi}                  set variable        ${ton_moi}
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Chờ đến khi vận đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}      ${trang_thai}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra trạng thái vận đơn    ${ma_hd_kv}     ${trang_thai}

Kiểm tra trạng thái vận đơn
    [Arguments]    ${ma_hd_kv}      ${trang_thai}
    ${get_trangthai_gh_in_hd}       Get delivery status frm Invoice     ${ma_hd_kv}
    ${get_invoice_id}    Get invoice id     ${ma_hd_kv}
    ${endpoint_invoice_by_id}    StringFormat.Format String    ${endpoint_invoice_detail}    ${get_invoice_id}
    ${get_resp_hd}    Get Request and return body    ${endpoint_invoice_by_id}
    ${get_trang_thai_van_don}    Get data from response json    ${get_resp_hd}    $.InvoiceDelivery..Status
    ${get_trang_thai_van_don}   convert to string    ${get_trang_thai_van_don}
    ${get_trang_thai_van_don}   get from dictionary      ${trang_thai_dic}      ${get_trang_thai_van_don}
    should be equal as strings      ${get_trang_thai_van_don}      ${trang_thai}

Kiểm tra đơn hàng trong danh sách lỗi
    [Arguments]    ${ma_dh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách đơn lỗi   ${ma_dh_kv}

Kiểm tra danh sách đơn lỗi
    [Arguments]    ${ma_dh_kv}
    ${response}     Lấy danh sách đơn hàng lỗi
    should contain    ${response.text}      ${ma_dh_kv}

Kiểm tra không đồng bộ thành công đơn hàng lỗi
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong danh sách lỗi    ${ma_dh_kv}
    run keyword if    '${check}'=='False'    Fail    Đơn hàng không nằm trong danh sách đơn lỗi