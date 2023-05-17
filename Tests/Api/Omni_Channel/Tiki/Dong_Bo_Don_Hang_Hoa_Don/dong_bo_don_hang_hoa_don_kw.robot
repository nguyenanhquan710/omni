*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Variables ***
&{trang_thai_hd_dic}                        1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công  4=Đang chuyển hoàn  5=Đã chuyển hoàn  6=Đã hủy  7=Đang lấy hàng  9=Đã lấy hàng
&{trang_thai_dh_dic}                        Phiếu tạm=1  Đang giao hàng=2  Hoàn thành=3  Đã hủy=4

*** Keywords ***
Kiểm tra thông tin phí trả ĐTGH tại Đối tác
    [Arguments]    ${ma_hoa_don}    @{check_msg}
    ${resp}    Lấy thông tin phí cần trả đối tác giao hàng sàn tiki theo mã hóa đơn    ${ma_hoa_don}
    should contains      ${resp}    @{check_msg}

Kiểm tra thông tin lịch sử giao hàng tại Đối tác
    [Arguments]    ${ma_hoa_don}    @{check_msg}
    ${resp}    Lấy thông tin lịch sử giao hàng của đối tác Tiki theo mã hóa đơn    ${ma_hoa_don}
    should contains      ${resp}    @{check_msg}

Kiểm tra phí trả đối tác giao hàng sau khi tạo hóa đơn
    [Arguments]    ${dtgh_fee}    ${check_value}=30000
    FOR    ${i}    IN RANGE    ${retry}
        ${dtgh_fee_after}    Lấy thông tin tổng phí trả đối tác giao hàng sàn Tiki
        ${check}    evaluate    ${dtgh_fee_after}-${dtgh_fee}
        ${check_status}   run keyword and return status    should be equal as strings      ${check_value}    ${check}
        EXIT FOR LOOP IF    ${check_status}
        run keyword if     '${check_status}'=='False'    sleep     ${retry_interval}
    END

Lấy thông tin phí trước khi tạo đơn
    ${dtgh_fee_0}    Lấy thông tin tổng phí trả đối tác giao hàng sàn Tiki
    set test variable    ${dtgh_fee_before}    ${dtgh_fee_0}

Kiểm tra thông tin phí trả ĐTGH tại hóa đơn
    [Arguments]    ${ma_hoa_don}    @{check_msg}
    ${resp}    Lấy thông tin hóa đơn    ${ma_hoa_don}
    should contains     ${resp.text}     @{check_msg}

Kiểm tra thông tin phí trả ĐTGH tại đơn đặt hàng
    [Arguments]    ${ma_don_hang}    @{check_msg}
    ${resp}    Lấy thông tin đơn đặt hàng    ${ma_don_hang}
    should contains     ${resp.text}     @{check_msg}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiki
    ${channel_id}     Get tiki channel id thr API    ${tiki_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_tiki}      ${ma_sp_kv}
    run keyword and ignore error                   Xóa mapping HH Tiki bằng sản phẩm trên sàn        ${tiki_shop}    ${ma_sku_tiki}
    Mapping product with tiki thr API              ${tiki_shop}        ${ma_sku_tiki}          ${ma_sp_kv}

Xóa mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_tiki}
    run keyword and ignore error                   Delete product mapping Tiki thr API         ${tiki_shop}    ${ma_sku_tiki}

Lấy item id của sản phẩm
    [Arguments]    ${ma_sp_kv}
    ${item_id}  Get item id in Tiki by product code thr API     ${tiki_shop}   ${ma_sp_kv}
    set test variable    ${item_id}             ${item_id}

Tạo đơn đặt hàng trên sàn Tiki
    [Arguments]    ${input_shop_tiki}    ${list_sku_san_pham}     ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}
    ${info}    Tạo đơn đặt hàng sàn Tiki     ${input_shop_tiki}    ${list_sku_san_pham}   ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}
    ${get_ma_dh_tiki}       get from dictionary    ${info}     ma_dh_tiki
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${thanh_pho}            get from dictionary    ${info}     thanh_pho
    ${khu_vuc}              get from dictionary    ${info}     khu_vuc
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${get_item_id}          get from dictionary    ${info}     item_id
    set test variable    ${ma_dh_kv}     DHTIKI_${get_ma_dh_tiki}
    set test variable    ${ma_kh}        KHTIKI${get_ma_dh_tiki}
    set test variable    ${ma_hd_Kv}     HDTIKI_${get_ma_dh_tiki}
    set test variable    ${get_ma_dh_tiki}        ${get_ma_dh_tiki}
    set test variable    ${get_item_id}  ${get_item_id}
    set test variable    ${ten_kh}       ${ten_kh}
    set test variable    ${dien_thoai}   ${dien_thoai}
    set test variable    ${dia_chi}      ${dia_chi}
    set test variable    ${phuong_xa}    ${phuong_xa}
    set test variable    ${thanh_pho}    ${thanh_pho}
    set test variable    ${khu_vuc}      ${khu_vuc}
    log to console      Check mã đơn hàng ${ma_dh_kv}

Kiểm tra trạng thái đơn hàng
    [Arguments]    ${ma_dh_kv}      ${trang_thai}
    ${get_trang_thai}   get from dictionary     ${trang_thai_dh_dic}      ${trang_thai}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert values by status    ${ma_dh_kv}     ${get_trang_thai}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra trạng thái hóa đơn    ${ma_hd_kv}     ${trang_thai}

Kiểm tra trạng thái hóa đơn
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    ${response}    Lấy thông tin hóa đơn    ${ma_hd_kv}
    ${get_trang_thai}   get value from json      ${response.json()}     $..DeliveryDetail.Status
    ${get_trang_thai}   convert to string    ${get_trang_thai[0]}
    ${get_trang_thai}   get from dictionary      ${trang_thai_hd_dic}      ${get_trang_thai}
    should be equal as strings    ${get_trangthai}     ${trang_thai}

Chuyển trạng thái đơn hàng
    [Arguments]    ${get_ma_dh_tiki}    ${input_trangthai_tiki}
    wait until keyword succeeds    ${retry}x     1s     Update status delivery in Tiki order        ${get_ma_dh_tiki}    ${input_trangthai_tiki}

Kiểm tra đơn hàng trong danh sách lỗi
    [Arguments]    ${ma_dh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách đơn hàng lỗi   ${ma_dh_kv}

Kiểm tra danh sách đơn hàng lỗi
    [Arguments]    ${ma_dh_kv}
    ${response}     Lấy danh sách đơn hàng lỗi    ${ma_dh_kv}
    should contain    ${response.text}      ${ma_dh_kv}

Kiểm tra hóa đơn trong danh sách lỗi
    [Arguments]    ${ma_hd_kv}     @{check_msg}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách hóa đơn lỗi   ${ma_hd_kv}    @{check_msg}

Kiểm tra danh sách hóa đơn lỗi
    [Arguments]    ${ma_hd_kv}    @{check_msg}
    ${response}     Lấy danh sách hóa đơn lỗi   ${ma_hd_kv}
    should contain    ${response.text}     ${ma_hd_kv}
    should contains    ${response.text}      @{check_msg}

Tăng tồn của sản phẩm so với đặt hàng
    [Arguments]    ${ma_sp_kv}    ${ton_tang}
    ${list_product_infor}   Get list product infor thr API      ${ma_sp_kv}
    ${ton_moi}     evaluate    ${list_product_infor[6]}+${ton_tang}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Log mã đơn hàng
    [Arguments]    ${log_ten_ma_dh_kv}    ${ma_dh_kv}
    set test variable    ${${log_ten_ma_dh_kv}}     ${ma_dh_kv}

Log mã hóa đơn
    [Arguments]    ${log_ten_ma_hd_kv}    ${ma_hd_kv}
    set test variable    ${${log_ten_ma_hd_kv}}     ${ma_hd_kv}

Tạo danh sách đơn lỗi
    [Arguments]    ${ma_dh_1}   ${ma_dh_2}
    ${list_ma_dh_loi}  create list    ${ma_dh_1}   ${ma_dh_2}
    set test variable   ${list_ma_dh_loi}   ${list_ma_dh_loi}

Đồng bộ tất cả 2 hóa đơn bao gồm 1 đơn đã thêm lodate
    [Arguments]    ${ma_hd_kv_1}   ${so_luong_lo_hd_1}   ${ma_hd_kv_2}
    ${json_hd_kv_1}     Chọn số lượng lô cho hóa đơn    ${ma_hd_kv_1}   ${so_luong_lo_hd_1}
    ${response}         Lấy danh sách hóa đơn lỗi       ${ma_hd_kv_2}
    ${json_hd_kv_2}   evaluate        json.dumps(${response.json()['Data'][0]})         json
    ${sync_hd_json}     catenate    [${json_hd_kv_2},${json_hd_kv_1}]
    Đồng bộ lại danh sách hóa đơn lỗi   ${sync_hd_json}

Kiểm tra thông tin đơn hàng
    [Documentation]     Keyword đi kèm tạo đơn đặt hàng, phải tạo các biến kiểm tra cho toàn TC trước khi sử dụng key
    [Arguments]     ${ma_dh}
    FOR    ${i}    IN RANGE    ${retry}
        ${resp}    Lấy thông tin đơn đặt hàng    ${ma_dh}
        ${check}   run keyword and return status  should not contain    ${resp.json()['Code']}    OLD
        EXIT FOR LOOP IF     ${check}
        run keyword if     '${check}'=='False'    sleep     ${retry_interval}
    END
    #check thông tin kh
    should be equal as strings      ${resp.json()['InvoiceDeliveries'][0]['Receiver']}              ${ten_kh}
    should be equal as strings      ${resp.json()['InvoiceDeliveries'][0]['ContactNumber']}         ${dien_thoai}
    should be equal as strings      ${resp.json()['InvoiceDeliveries'][0]['Address']}               ${dia_chi}
    #check DeliveryDetail
    should be equal as strings      ${resp.json()['DeliveryDetail']['Receiver']}                    ${ten_kh}
    should be equal as strings      ${resp.json()['DeliveryDetail']['Address']}                     ${dia_chi}
    should be equal as strings      ${resp.json()['DeliveryDetail']['ContactNumber']}               ${dien_thoai}

Cập nhật hàng hóa theo API
    [Arguments]     ${loai_hh}   ${ma_hh}  ${ma_hh_up}   ${gia_ban}      ${ton_kho}    ${branch_name}=default     ${ban_truc_tiep}=true
    Update product thr API     ${loai_hh}   ${ma_hh}  ${ma_hh_up}   ${gia_ban}      ${ton_kho}    ${branch_name}     ${ban_truc_tiep}