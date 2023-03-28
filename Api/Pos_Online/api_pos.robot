*** Settings ***
Resource          ../api_access.robot
Resource          ../api_shopee.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py

*** Variables ***
${endpoint_oders_get}                               /orders/get

*** Keywords ***
Lấy danh sách đồng bộ hàng hóa lỗi tại liên kết hàng hóa theo tên shop
    [Documentation]    Cho 1 shop hàng hóa
    ${path}    set variable     /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=2&%&%24skip=0&IsSyncSuccess=false
    # GET req
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get request     lolo1    ${path}     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Xóa hóa đơn ra khỏi Danh sách hóa đơn lỗi
    [Arguments]       ${ma_don_hang}
    ${resp}    Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi          ${ma_don_hang}
    ${id_don_loi}    set variable     ${resp.json()['Data'][0]['Id']}
    # delete req
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Delete     lolo1    /invoice/errors/${id_don_loi}     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

Chờ đến khi hóa đơn xuất hiện trên danh sách lỗi
    [Arguments]       ${ma_don_hang}    @{check_msg}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi     ${ma_don_hang}
    ${res}    Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi         ${ma_don_hang}
    should contains      ${res.text}    @{check_msg}

Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi
    [Arguments]        ${ma_don_hang}    #${ma_don_hang}    Chỉ chứa order_sn ví dụ: KOL1666840798443
    ${path}    set variable     /omnichannel/getChannelInvoiceSyncError?channelType=&skip=0&top=20&channelIds=${channel_id}&invoiceCode=${ma_don_hang}&otherSearchTerm=&branchIds=&keySearchProduct=
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    # check kq
    ${ma_don_hang}    convert to string     ${ma_don_hang}
    should contain     ${resp1.text}     ${ma_don_hang}
    [Return]     ${resp1}

Chờ đến khi đơn hàng xuất hiện trên danh sách lỗi
    [Arguments]     ${ma_don_hang}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi       ${ma_don_hang}

Xóa đơn hàng lỗi ra khỏi Danh sách đơn đặt hàng lỗi
    [Arguments]      ${ma_don_hang}
    ${resp}    Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi     ${ma_don_hang}
    ${id_don_loi}    set variable     ${resp.json()['Data'][0]['Id']}
    # delete req
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Delete     lolo1    /order/errors/${id_don_loi}     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi
    [Arguments]       ${ma_don_hang}
    ${path}    set variable     /omnichannel/getChannelOrderSyncError?channelIds=${channel_id}&top=20&skip=0&channelType=&orderCode=${ma_don_hang}&otherSearchTerm=&branchIds=&keySearchProduct=
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    # check kq
    ${ma_don_hang}    convert to string     ${ma_don_hang}
    should contain     ${resp1.text}     ${ma_don_hang}
    [Return]     ${resp1}

Kiểm tra đơn hàng ở tab Trả hàng hoàn tiền
    [Arguments]     ${return_order_id}    ${filter}=no
    ${resp}    Lấy danh sách đơn hàng trả hàng hoàn tiền    ${filter}
    should contain      ${resp.text}     ${return_order_id}

Lấy danh sách đơn hàng trả hàng hoàn tiền
    [Arguments]     ${filter}=no   # PosOnlineReturnConfirmStatus = 1 trạng thái chưa xử lý, PosOnlineReturnConfirmStatus = 2    Đã xử lý    ${filter}= no lọc tất cả trạng thái
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}    verify=False   timeout=${timeout}     max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${body_1}    set variable     {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,9","exact":true,"PosOnlineReturnConfirmStatus":${filter}}
    ${body_2}    set variable     {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,9","exact":true}
    ${body}     set variable if     '${filter}'=='no'    ${body_2}     ${body_1}
    ${resp1}=    Post Request    lolo1    /returns/get      headers=${headers}    data=${body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Click sẵn sàng giao hàng loạt với đơn chưa sẵn sàng giao
    [Arguments]     @{lis_ma_don_hang}
    #### get order ship id
    ${data}    create list
    FOR     ${i}    IN    @{lis_ma_don_hang}
        ${resp}    Tìm đơn đặt hàng theo tab     ${i}      processed     order_process=1
        ${ship_id}    set variable      ${resp.json()['orders'][0]['_id']}
        append to list     ${data}    ${ship_id}
    END
    ${data}    convert json to string        ${data}
    log    ${data}
    ${body}    set variable      {"orderIds":${data},"updates":{"OrderProcess":2}}     #    OrderProcess=2 đã sẵn sàng giao
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}    verify=False   timeout=${timeout}     max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Put Request    lolo1    /orders      headers=${headers}    data=${body}
    Should Be Equal As Strings    ${resp1.status_code}    200
    Log    ${resp1.text}
    should contain      ${resp1.text}    "message":"OK"

Lấy thông tin todo-work tại màn hình Tổng quan
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_o}    verify=False   timeout=${timeout}     max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${body}    set variable     {"branchId":"2911,3035,3036,3034,9"}
    ${resp1}=    Post Request    lolo1    /analysis/todo-work      headers=${headers}    data=${body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Tìm đơn đặt hàng theo tab
    [Documentation]    lỌC THEO SHOPE, TẤT CẢ (in phiếu giao + chưa in phiếu giao), tất cả (chưa sẵn sàng giao + sẵn sàng giao)
    ...     ${ten_tab}    = các trạng thái sau: tab đã xử lý: processed , tab chưa xử lý = unprocessed, tab đơn hủy = to-cancel
    ...     ${order_print_status} = 2 đÃ IN PHIẾU GIAO.     ${order_print_status}=1 chưa in phiếu giao
    ...     ma_don_hang = OrderId      ${order_process}=1 đơn chưa sẵn sàng giao    OrderProcess=2 đã sẵn sàng giao
    ...     ${canceled_tab_filter}=all    lọc đơn hủy theo trạng thái tất cả, ${canceled_tab_filter}=to-cancel    lọc đơn theo tt 'chờ xử lý hủy'   ${canceled_tab_filter}=canceled    đã hủy
    [Arguments]     ${ma_don_hang}    ${ten_tab}           ${order_process}=1     ${order_print_status}=no     ${canceled_tab_filter}=all
    #
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order_1}    Set Variable    {"page":1,"limit":20,"search":"${ma_don_hang}","BranchId":"2911,3035,3036,3034,9","tab":"${ten_tab}","exact":true,"OrderProcess":${order_process},"IncludeLZD":true,"canceledTabFilter":"${canceled_tab_filter}"}
    ${get_order_2}    Set Variable    {"page":1,"limit":20,"search":"${ma_don_hang}","BranchId":"2911,3035,3036,3034,9","tab":"${ten_tab}","exact":true,"OrderProcess":${order_process},"OrderPrintStatus":${order_print_status},"IncludeLZD":true,"canceledTabFilter":"${canceled_tab_filter}"}
    ${get_order}    set variable if     '${order_print_status}'=='no'    ${get_order_1}    ${get_order_2}
    Log    ${get_order}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}    verify=False   timeout=${timeout}     max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    should contain      ${resp1.text}     "OrderId":"${ma_don_hang}"
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Get thông tin theo mã đơn hàng tại DS Đơn hủy
    [Arguments]    ${order_id}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"search":"${order_id}","BranchId":"2911,3035,3036,3034,9","tab":"to-cancel","exact":true,"IncludeLZD":true,"canceledTabFilter":"all"}
    Log    ${get_order}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}    verify=False       max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True       max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Get trạng thái đơn hàng theo mã đơn hàng trong DS Đơn hủy
    [Arguments]    ${order_id}
    ${resp1}       Get thông tin theo mã đơn hàng tại DS Đơn hủy        ${order_id}
    ${cancel_Status}        get value from json    ${resp1.json()}       $..cancelStatuses
    ${cancel_Status}        convert to string      ${cancel_Status}[0]
    set test variable       ${cancel_Status}       ${cancel_Status}

Lấy tất cả đơn hàng trong DS Đã giao
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,9","tab":"shipped","exact":true}
    Log    ${get_order}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}    verify=False       max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True       max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Đang giao
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,9","tab":"shipping","exact":true}
    Log    ${get_order}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}  verify=False      max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Đã in phiếu giao
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,9","tab":"processed","OrderPrintStatus":2,"exact":true}
    Log    ${get_order}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}  verify=False       max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True       max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Đơn hủy
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,9","tab":"to-cancel","exact":true, "canceledTabFilter": "all"}
    Log    ${get_order}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}  verify=False      max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Đơn hủy lọc theo trạng thái 'chờ xử lý hủy'
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,9","tab":"to-cancel","exact":true,"IncludeLZD":true,"canceledTabFilter":"to-cancel"}
    Log    ${get_order}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}  verify=False      max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả đơn hàng đã sẵn sàng giao trong DS Đã xử lý
    Get BearerToken as suite variable    admin
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,9","tab":"processed","exact":true,"OrderProcess":2}
    Log    ${data_cancel_oder}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}   verify=False      max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}   verify=True      max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${get_oder_sn}     Get Value From Json    ${resp1.json()}    $..OrderId
    log    ${get_oder_sn}
    [Return]     ${get_oder_sn}

Lấy tất cả đơn hàng sẵn sàng giao trong DS Đã xử lý
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,9","tab":"processed","exact":true,"OrderProcess":2}
    Log    ${data_cancel_oder}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}  verify=False      max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Đã xử lý
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,9","tab":"processed","exact":true}
    Log    ${data_cancel_oder}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}  verify=False     max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True     max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Lấy đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034,9","tab":"processed","exact":true,"OrderProcess":1}
    Log    ${data_cancel_oder}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}  verify=False      max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Chưa xử lý
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${timestamp}=    get timestamp
    ${data_get_oders}    Set Variable    { "page": 1, "limit": 20, "BranchId":"2911,3035,3036,3034,9", "tab": "unprocessed", "exact": true }
    Log    ${data_get_oders}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}  verify=False   max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True   max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_get_oders}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

Lấy tất cả đơn hàng trong DS Trả hàng hoàn tiền
    [Documentation]     Do chưa có chức năng tìm kiếm hóa đơn nên cần lấy tất cả danh sách trả hàng hoàn tiền để tìm kiếm đơn
    ...    nên cần thêm số trang vào để lấy nội dung do limit của 1 trang chỉ được 50 đơn
    [Arguments]     ${page}=1
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_return_oder}    Set Variable    {"page":${page},"limit":50,"BranchId":"1106,1107,1108,1109,1110,1098,1099,1100,1101,1102,1103,1104,1105,78,1097,11,1096,9","exact":true}
    Log    ${data_return_oder}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}  verify=False      max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    /returns/get   data=${data_return_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Trả hàng hoàn tiền - type chưa xử lý
    [Arguments]     ${page}=1
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_return_oder}    Set Variable    {"page":${page},"limit":50,"BranchId":"1106,1107,1108,1109,1110,1098,1099,1100,1101,1102,1103,1104,1105,78,1097,11,1096,9","exact":true,"PosOnlineReturnConfirmStatus":1}
    Log    ${data_return_oder}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}  verify=False      max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    /returns/get   data=${data_return_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Trả hàng hoàn tiền - type đã xử lý
    [Arguments]     ${page}=1
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_return_oder}    Set Variable    {"page":${page},"limit":50,"BranchId":"1106,1107,1108,1109,1110,1098,1099,1100,1101,1102,1103,1104,1105,78,1097,11,1096,9","exact":true,"PosOnlineReturnConfirmStatus":2}
    Log    ${data_return_oder}
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders_0}  verify=False      max_retries=${max_retries}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    Post Request    lolo1    /returns/get   data=${data_return_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - wait success    ${order_sn}

Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - wait success
    [Arguments]    ${order_sn}    ${so_trang}=3    # số trang tìm kiếm, ví dụ nhập ${so_trang}=3, => tìm trang 1, trang 2, trang 3
    ${lenght}    evaluate     ${so_trang}+1
    FOR    ${i}    IN RANGE     1    ${lenght}
        ${response}     Lấy tất cả đơn hàng trong DS Trả hàng hoàn tiền     ${i}
        ${check}    run keyword and return status      should contain    ${response.text}      ${order_sn}
        exit for loop if     ${check}
        run keyword if      '${i}'=='${so_trang}'    FAIL      Không có đơn trả hàng hoàn tiên ${order_sn}
    END

Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - type chưa xử lý
    [Arguments]     ${order_sn}    ${so_trang}=3
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - type chưa xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - type chưa xử lý - wait success
    [Arguments]    ${order_sn}    ${so_trang}=3    # số trang tìm kiếm, ví dụ nhập ${so_trang}=3, => tìm trang 1, trang 2, trang 3
    ${lenght}    evaluate     ${so_trang}+1
    FOR    ${i}    IN RANGE     1    ${lenght}
        ${response}     Lấy tất cả đơn hàng trong DS Trả hàng hoàn tiền - type chưa xử lý
        ${check}    run keyword and return status      should contain    ${response.text}      ${order_sn}
        exit for loop if     ${check}
        run keyword if      '${i}'=='${so_trang}'    FAIL      Không có đơn trả hàng hoàn tiên ${order_sn}
    END

Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - type đã xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - type đã xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - type đã xử lý - wait success
    [Arguments]    ${order_sn}    ${so_trang}=3    # số trang tìm kiếm, ví dụ nhập ${so_trang}=3, => tìm trang 1, trang 2, trang 3
    ${lenght}    evaluate     ${so_trang}+1
    FOR    ${i}    IN RANGE     1    ${lenght}
        ${response}     Lấy tất cả đơn hàng trong DS Trả hàng hoàn tiền - type đã xử lý
        ${check}    run keyword and return status      should contain    ${response.text}      ${order_sn}
        exit for loop if     ${check}
        run keyword if      '${i}'=='${so_trang}'    FAIL      Không có đơn trả hàng hoàn tiên ${order_sn}
    END

Kiểm tra đơn hàng có trong DS Đã xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng có trong DS Đã xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng có trong DS Đã xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đã xử lý
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng sẵn sàng giao trong DS Đã xử lý
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng trong DS Đã giao
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Đã giao - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Đã giao - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đã giao
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng trong DS Chưa xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Chưa xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Chưa xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}      Lấy tất cả đơn hàng trong DS Chưa xử lý
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng không ở trong DS Chưa xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không ở trong DS Chưa xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng không ở trong DS Chưa xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}      Lấy tất cả đơn hàng trong DS Chưa xử lý
    should not contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng trong DS Đã hủy
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Đã hủy - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Đã hủy - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đơn hủy
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng không nằm trong DS 'Chờ xử lý hủy' tab Đơn hủy
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không nằm trong DS 'Chờ xử lý hủy' tab Đơn hủy - wait success    ${order_sn}

Kiểm tra đơn hàng không nằm trong DS 'Chờ xử lý hủy' tab Đơn hủy - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đơn hủy lọc theo trạng thái 'chờ xử lý hủy'
    should not contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng nằm trong DS 'Chờ xử lý hủy' tab Đơn hủy
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng nằm trong DS 'Chờ xử lý hủy' tab Đơn hủy - wait success    ${order_sn}

Kiểm tra đơn hàng nằm trong DS 'Chờ xử lý hủy' tab Đơn hủy - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đơn hủy lọc theo trạng thái 'chờ xử lý hủy'
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng không nằm trong DS Chưa xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không nằm trong DS Chưa xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng không nằm trong DS Chưa xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Chưa xử lý
    should not contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng không nằm trong DS Đã xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không nằm trong DS Đã xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng không nằm trong DS Đã xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đã xử lý
    should not contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng không nằm trong DS Đã xử lý lọc theo chưa sẵn sàng giao
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không nằm trong DS Đã xử lý lọc theo chưa sẵn sàng giao - wait success    ${order_sn}

Kiểm tra đơn hàng không nằm trong DS Đã xử lý lọc theo chưa sẵn sàng giao - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    should not contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng không nằm trong DS Đã xử lý lọc theo đã sẵn sàng giao
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không nằm trong DS Đã xử lý lọc theo đã sẵn sàng giao - wait success    ${order_sn}

Kiểm tra đơn hàng không nằm trong DS Đã xử lý lọc theo đã sẵn sàng giao - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng sẵn sàng giao trong DS Đã xử lý
    should not contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng trong DS Đang giao
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Đang giao - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Đang giao - wait success
    [Arguments]    ${order_sn}
    ${response}     Tìm kiếm đơn hàng tại tab Đang giao      ${order_sn}
    should contain    ${response.text}      ${order_sn}

Tìm kiếm đơn hàng tại tab Đang giao
    [Arguments]    ${order_sn}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${timestamp}=    get timestamp
    ${data_get_oders}    Set Variable    {"platform":"ShopeeOrder,LazadaOrder,TikiOrder,TiktokShopOrder","page":1,"limit":20,"search":"${order_sn}","BranchId":"1106,1107,1108,1109,1110,1098,1099,1100,1101,1102,1103,1104,1105,78,1097,11,1096,9","tab":"shipping","exact":true,"IncludeLZD":true,"canceledTabFilter":"all"}
    Log    ${data_get_oders}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True   max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /orders/get   data=${data_get_oders}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

Kiểm tra đơn hàng trong DS Đã in phiếu giao
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Đã in phiếu giao - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Đã in phiếu giao - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đã in phiếu giao
    should contain    ${response.text}      ${order_sn}

Lấy danh sách đăng bán sản phẩm của sàn
    [Documentation]    channel_type:     2=shopee    5=tiktok
    [Arguments]     ${search_key}=${EMPTY}      ${channel_type}=2
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}    Set Variable    {"skip":0,"size":10,"page":1,"selectedChannelType":2,"selectedStatusPost":"ALL","channelIds":[${CHANNEL_ID}],"searchKey":"${search_key}","statuses":[],"channelTypes":[${channel_type}]}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True
    ${resp1}=    Post Request    lolo1    /omni/product-posts/search   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Lấy thông tin hàng hóa trên danh sách liên kết
    [Documentation]    các hàng hóa cùng phân loại thì có cùng ParentItemId
    [Arguments]        ${so_luong}=20     ${channel_id}=${channel_id}
    # lấy thông tin hàng hóa trang 1
    ${path}    set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24top=${so_luong}&%24skip=0
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy thông tin hàng hóa trên danh sách đã liên kết
    [Documentation]    các hàng hóa cùng phân loại thì có cùng ParentItemId
    [Arguments]        ${so_luong}=20     ${channel_id}=${channel_id}
    # lấy thông tin hàng hóa trang 1
    ${path}    set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24top=${so_luong}&%24skip=0&IsConnected=true
#    ${path}    set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24top=${so_luong}&%24skip=7800
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}