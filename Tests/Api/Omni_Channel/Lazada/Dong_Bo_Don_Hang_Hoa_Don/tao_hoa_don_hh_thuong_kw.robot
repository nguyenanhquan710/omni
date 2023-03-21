*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Variables ***
&{trang_thai_dic}                                   1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công    4=Đang chuyển hoàn    5=Đã chuyển hoàn
@{ten_san_pham_tren_san_case1}                      auto LZD CREATE ODER Bộ mỹ phẩm 04
@{ma_SKU_san_pham_tren_san_case1}                   BSH
@{list_ma_hang_tren_kv}                             GHDCB002
@{list_ten_san_pham_tren_kv}                        auto LZD CREATE ODER Bộ mỹ phẩm 0423
@{list_so_luong_san_pham}                           1
@{list_don_gia_san_pham}                            90000

*** Keywords ***
Kiểm tra thông tin hóa đơn
    [Documentation]     Keyword đi kèm tạo đơn đặt hàng, phải tạo các biến kiểm tra cho toàn TC trước khi sử dụng key
    [Arguments]     ${ma_hoa_don}
    ${resp}    Lấy thông tin hóa đơn    ${ma_hoa_don}
    #check thông tin kh
    should be equal as strings      ${resp.json()['Customer']['Name']}                              ${ten_kh}${SPACE}
    should be equal as strings      ${resp.json()['Customer']['ContactNumber']}                     ${dien_thoai}
#    should be equal as strings      ${resp.json()['Customer']['Address']}                           ${dia_chi}_${phuong_xa}     21/03/2022 Đã check
    # check OrderDetails
    should be equal as strings      ${resp.json()['InvoiceDetails'][0]['Quantity']}                      ${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['InvoiceDetails'][0]['Price']}                         ${list_gia_san_pham}[0]
    should be equal as strings      ${resp.json()['InvoiceDetails'][0]['ProductCode']}                   ${ma_hh_KV}
    should be equal as strings      ${resp.json()['InvoiceDetails'][0]['ProductName']}                   ${ten_hh_KV}
    ${SubTotal}    evaluate         ${list_gia_san_pham}[0]*${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['InvoiceDetails'][0]['SubTotal']}                         ${SubTotal}
    #check DeliveryDetail
    should be equal as strings      ${resp.json()['InvoiceDelivery']['Receiver']}                    ${ten_kh}${SPACE}
    should be equal as strings      ${resp.json()['InvoiceDelivery']['Address']}                     ${dia_chi}        #_${phuong_xa}
    should be equal as strings      ${resp.json()['InvoiceDelivery']['ContactNumber']}               ${dien_thoai}

Kiểm tra thông tin đơn hàng
    [Documentation]     Keyword đi kèm tạo đơn đặt hàng, phải tạo các biến kiểm tra cho toàn TC trước khi sử dụng key
    [Arguments]     ${ma_dh}
    ${resp}    Lấy thông tin đơn đặt hàng    ${ma_dh}
    #check thông tin kh
    should be equal as strings      ${resp.json()['Customer']['Name']}                              ${ten_kh}${SPACE}
    should be equal as strings      ${resp.json()['Customer']['ContactNumber']}                     ${dien_thoai}
#    should be equal as strings      ${resp.json()['Customer']['Address']}                           ${dia_chi}_${phuong_xa}
    # check OrderDetails
    should be equal as strings      ${resp.json()['OrderDetails'][0]['Quantity']}                      ${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['OrderDetails'][0]['Price']}                         ${list_gia_san_pham}[0]
    should be equal as strings      ${resp.json()['OrderDetails'][0]['ProductCode']}                   ${ma_hh_KV}
    should be equal as strings      ${resp.json()['OrderDetails'][0]['ProductName']}                   ${ten_hh_KV}
    #check DeliveryDetail
    should be equal as strings      ${resp.json()['DeliveryDetail']['Receiver']}                    ${ten_kh}${SPACE}
    should be equal as strings      ${resp.json()['DeliveryDetail']['Address']}                     ${dia_chi}               #_${phuong_xa}
    should be equal as strings      ${resp.json()['DeliveryDetail']['ContactNumber']}               ${dien_thoai}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET Thông Tin Hàng Hóa Trên Sàn Lazada           ${lazada_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    run keyword if     	'${check}' == 'False'     run keyword and ignore error     Xóa Mapping HH Lazada Bằng Sản Phẩm Trên Sàn      ${lazada_shop}    ${sku_sp_san}
    run keyword if     	'${check}' == 'False'     API Mapping Hàng Hóa Trên Sàn Với Sản Phẩm KV Sàn Lazada     ${sku_sp_san}    ${ma_hh_KV}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn      lazada
    ${channel_id}     Get lazada channel id thr API    ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_lazada}      ${ma_sp_kv}
    run keyword and ignore error     Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${ma_sku_lazada}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn Lazada              ${ma_sku_lazada}  ${ma_sp_kv}

Lấy item id của sản phẩm
    [Arguments]    ${ma_sku_lzd}
    ${item_id}  ${map_id}   Get id and item id in Lazada by item sku thr API     ${lazada_shop}   ${ma_sku_lzd}
    set test variable    ${item_id}             ${item_id}
#    set test variable    ${parent_item_id}      ${parent_item_id}
#    set test variable    ${item_sku}            ${item_sku}

Lấy item id của sản phẩm trên sàn
    [Arguments]     ${lazada_shop}       ${sku_sp_san}
    ${response}     API GET thông tin hàng hóa trên sàn Lazada      ${lazada_shop}     ${sku_sp_san}
    ${item_id}           get value from json     ${response.json()}    $..Data..ItemId
    ${parent_item_id}    get value from json     ${response.json()}    $..Data..ParentItemId
    ${item_sku}          get value from json     ${response.json()}    $..Data..ItemSku
    set test variable    ${item_id}              ${item_id}[0]
    set test variable    ${parent_item_id}       ${parent_item_id}[0]
    set test variable    ${item_sku}             ${item_sku}[0]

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

Tạo đơn đặt hàng trên sàn Lazada có VoucherSeller
    [Arguments]    ${list_sku_san_pham}    ${oder_status}   ${VoucherSeller}
    ${info}     Tạo đơn đặt hàng Lazada qua API     ${list_sku_san_pham}    ${oder_status}    Việt Nam    0        ${VoucherSeller}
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
    ${ma_dh}             convert to string    ${get_oder_id}
    set test variable    ${ma_dh}         ${ma_dh}
    log to console       check mã đơn hàng ${ma_dh_kv}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}
    run keyword if    '${check}'=='False'    Fail    Không tạo đơn hàng thành công

Chuyển trạng thái đơn hàng
    [Arguments]    ${list_sku}    ${list_price}    ${status}
    wait until keyword succeeds    ${retry}     3s     Update status order Lazada    ${order_number}      ${list_sku}    ${list_price}     ${ten_kh}   ${dien_thoai}    ${dia_chi}    ${phuong_xa}   ${status}

Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra trạng thái hóa đơn    ${ma_hd_kv}     ${trang_thai}

Kiểm tra trạng thái hóa đơn
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    ${response}    Lấy thông tin hóa đơn    ${ma_hd_kv}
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
    run keyword and ignore error     Xóa mapping HH Lazada bằng sản phẩm trên sàn     ${lazada_shop}    ${sku_sp_san}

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
    ${response}     Lấy danh sách đơn hàng lỗi     ${ma_dh_kv}
    should contain    ${response.text}      ${ma_dh_kv}

Kiểm tra không đồng bộ thành công đơn hàng lỗi
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong danh sách lỗi    ${ma_dh_kv}
    run keyword if    '${check}'=='False'    Fail    Đơn hàng không nằm trong danh sách đơn lỗi

Log mã hóa đơn
    [Arguments]    ${log_ten_ma_hd_kv}    ${ma_hd_kv}
    set test variable    ${${log_ten_ma_hd_kv}}     ${ma_hd_kv}

Kiểm tra hóa đơn trong danh sách lỗi
    [Arguments]    ${ma_hd_kv}     @{check_msg}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách hóa đơn lỗi   ${ma_hd_kv}    @{check_msg}

Kiểm tra danh sách hóa đơn lỗi
    [Arguments]    ${ma_hd_kv}     @{check_msg}
    ${response}     Lấy danh sách hóa đơn lỗi   ${ma_hd_kv}
    should contain    ${response.text}      ${ma_hd_kv}
    should contains    ${response.text}      @{check_msg}

Đồng bộ tất cả 2 hóa đơn bao gồm 1 đơn đã thêm lodate
    [Arguments]    ${ma_hd_kv_1}   ${so_luong_lo_hd_1}   ${ma_hd_kv_2}
    ${json_hd_kv_1}     Chọn số lượng lô cho hóa đơn    ${ma_hd_kv_1}   ${so_luong_lo_hd_1}
    ${response}         Lấy danh sách hóa đơn lỗi       ${ma_hd_kv_2}
    ${json_hd_kv_2}   evaluate        json.dumps(${response.json()['Data'][0]})         json
    ${sync_hd_json}     catenate    [${json_hd_kv_2},${json_hd_kv_1}]
    Đồng bộ lại danh sách hóa đơn lỗi   ${sync_hd_json}

Kiểm tra đơn hàng không tồn tại trong danh sách đặt hàng
    [Arguments]     ${ma_dh_kv}
    sleep  60s
    ${response}    Tìm kiếm đơn hàng trong danh sách đặt hàng      ${ma_dh_kv}
    ${get_total_value}    Get Value From Json    ${response.json()}    $.Total
    should be equal as strings    ${get_total_value}[0]     0

Đặt tên đơn hàng theo mã đơn hàng
    [Arguments]    ${ma_dh_kv}    ${ten_dh}=ma_dh_kv
    set test variable   ${${ten_dh}}      ${ma_dh_kv}

Cộng thêm tồn kho theo số lượng khách đặt hàng
    [Arguments]    ${ma_hh}     ${so_luong_cong_them}
    ${resp}    Get product kv Info thr API      ${ma_hh}
    ${khach_dat}    get value from json    ${resp.json()}       $..Data[1].Reserved
    ${khach_dat}    set variable     ${khach_dat}[0]
    ${so_luong}  evaluate    ${khach_dat}+${so_luong_cong_them}
    Thay đổi số lượng tồn kho của sản phẩm      ${ma_hh}    ${so_luong}