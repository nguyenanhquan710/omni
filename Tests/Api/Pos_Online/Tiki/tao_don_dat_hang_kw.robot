*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/Pos_Online/api_tiki.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/import.robot
Resource           tao_don_dat_hang_kw.robot
Library            DateTime

*** Keywords ***
Tạo đơn hàng tiki trên posonline
    [Arguments]    ${input_shop_tiki}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_dat_hang}      ${fulfillment_type}       ${order_Status}
    ${info}     Tạo đơn hàng Tiki qua API POS OL         ${input_shop_tiki}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}     ${gia_san_pham}
    ...    ${so_luong_dat_hang}       ${fulfillment_type}       ${order_Status}
    ${order_sn}      get from dictionary                 ${info}       ma_dh_tiki
    set test variable                                    ${order_sn}         ${order_sn}
    set test variable                                    ${info}             ${info}
    log to console      ${order_sn}

Tạo đơn hàng tiki và lấy danh sách mã đơn hàng
     [Arguments]     ${input_shop_tiki}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_dat_hang}      ${fulfillment_type}       ${order_Status}
     @{danh_sach_order_sn}      Create list
     FOR    ${i}    IN RANGE    2
     ${info}     Tạo đơn hàng Tiki qua API POS OL         ${input_shop_tiki}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}     ${gia_san_pham}
     ...    ${so_luong_dat_hang}       ${fulfillment_type}       ${order_Status}
     ${order_sn}      get from dictionary                 ${info}       ma_dh_tiki
     append to list     ${danh_sach_order_sn}       ${order_sn}
     END
     log            ${danh_sach_order_sn}
     set test variable    ${list_order_sn}      ${danh_sach_order_sn}
     [Return]       ${list_order_sn}

Tạo đơn đặt hàng trên sàn Tiki
    [Arguments]    ${input_shop_tiki}    ${list_sku_san_pham}     ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}
    ${info}    Tạo đơn đặt hàng sàn Tiki     ${input_shop_tiki}    ${list_sku_san_pham}   ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}
    ${get_ma_dh_tiki}     get from dictionary    ${info}     ma_dh_tiki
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

Lấy thông tin đơn hàng pos online tiki
    [Arguments]    ${order_sn}
    ${response}    Get thông tin đơn hàng Posonline Tiki qua API    ${tiki_shop}     ${order_sn}
    set test variable    ${response}    ${response}

Kiểm tra trạng thái đơn hàng
    [Arguments]    ${status}
    should be equal as strings    ${response.json()['status']}    ${status}

Kiểm tra phương thức vận chuyển
    [Arguments]    ${fulfillment_type}
    should be equal as strings    ${response.json()['fulfillment_type']}    ${fulfillment_type}

Kiểm tra phương thức thanh toán
    [Arguments]    ${payment_method}
    should be equal as strings    ${response.json()['payment']['method']}    ${payment_method}

Kiểm tra thông tin đơn hàng
    ${tong_gia_dh}      get from dictionary      ${info}       tong_gia_dh
    ${so_luong_item}    get from dictionary      ${info}       so_luong_item
    ${current_date}     get current date
    ${date}     Convert Date      ${current_date}         result_format=%Y-%m-%d
    should be equal as strings    ${response.json()['invoice']['grand_total']}    ${tong_gia_dh}
    should be equal as strings    ${response.json()['invoice']['grand_total']}    ${tong_gia_dh}
    should be equal               ${response.json()['invoice']['items_count']}    ${so_luong_item}
    should contain                ${response.json()['created_at']}                ${date}

Kiểm tra đơn hàng tiki trong danh sách lỗi
    [Arguments]    ${ma_dh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách đơn hàng lỗi   ${ma_dh_kv}

Kiểm tra danh sách đơn hàng lỗi
    [Arguments]    ${ma_dh_kv}
    ${response}     Lấy danh sách đơn hàng lỗi    ${ma_dh_kv}
    should contain    ${response.text}      ${ma_dh_kv}

Lấy danh sách đơn hàng lỗi Pos Online
    [Arguments]    ${ma_dh_kv}=${EMPTY}
    ${order_filter}     set variable if    '${ma_dh_kv}'!='${EMPTY}'    &orderCode=${ma_dh_kv}      ${EMPTY}
    ${headers}          Create Dictionary    Authorization=${bearertoken}     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}    accept=application/json
    Create Session      API    ${CHANNEL_API}    headers=${headers}    timeout=${timeout}     max_retries=${max_retries}
    ${response}=        Get Request    API    /omnichannel/getChannelOrderSyncError?channelIds=${channel_id}&top=20&skip=0&channelType=&orderCode=&otherSearchTerm=&branchIds=&keySearchProduct=
    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Kiểm tra đơn hàng không nằm trong danh sách lỗi Pos Online
    [Arguments]    ${ma_dh_kv}
    ${response}     Lấy danh sách đơn hàng lỗi Pos Online    ${ma_dh_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}      should not contain       ${response.text}      ${ma_dh_kv}

Kiểm tra hóa đơn trong danh sách lỗi
    [Arguments]    ${ma_hd_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách hóa đơn lỗi   ${ma_hd_kv}

Kiểm tra danh sách hóa đơn lỗi
    [Arguments]    ${ma_hd_kv}
    ${response}     Lấy danh sách hóa đơn lỗi   ${ma_hd_kv}
    should contain    ${response.text}      ${ma_hd_kv}

Chờ đến khi hóa đơn ra khỏi danh sách lỗi
    [Arguments]     ${ma_dh}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra hóa đơn không nằm trong danh sách lỗi     ${ma_dh}

Kiểm tra hóa đơn không nằm trong danh sách lỗi
    [Arguments]     ${ma_dh}
    ${stt}    ${resp}    run keyword and ignore error     Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi     ${tiki_Shop}      ${ma_dh}
    should be equal as strings     ${stt}    FAIL
    should contain      ${resp}    does not contain '"Code":"HDTIKI_${ma_dh}"'

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Xóa đơn hàng lỗi ra khỏi Danh sách đơn đặt hàng lỗi
    [Arguments]    ${tiki_name}    ${ma_don_hang}
    ${resp}    Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi     ${tiki_name}      ${ma_don_hang}
    ${id_don_loi}    set variable     ${resp.json()['Data'][0]['Id']}
    # delete req
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}        timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Delete     lolo1    /order/errors/${id_don_loi}     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

Chuyển trạng thái đơn hàng
    [Arguments]    ${get_ma_dh_tiki}    ${input_trangthai_tiki}
    wait until keyword succeeds    ${retry}x     1s     Update status delivery in Tiki order        ${get_ma_dh_tiki}    ${input_trangthai_tiki}