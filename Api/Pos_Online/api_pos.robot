*** Settings ***
Resource          ../api_access.robot
Resource          ../api_shopee.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py

*** Variables ***
${endpoint_kvpos_oders}                             https://k8s.kvpos.com:53025
${endpoint_oders_get}                               /orders/get

*** Keywords ***
In phiếu giao cho đơn hàng shopee
    [Documentation]     iN PHIẾU Giao 1 đơn hàng in phiếu giao phải in với đơn có Tracking no (dưới thông tin vận chuyển có Tracking no) => ko thì sẽ báo lỗi 412
    [Arguments]     ${ma_don_hang}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    /orders/airway-bills-v2?orderIds=${ma_don_hang}&platform=ShopeeOrder&airwayBillType=THERMAL_AIR_WAYBILL      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

In phiếu giao hàng loạt cho đơn hàng shopee
    [Documentation]     iN PHIẾU Giao nhiều đơn hàng, in phiếu giao phải in với đơn có Tracking no (dưới thông tin vận chuyển có Tracking no) => ko thì sẽ báo lỗi 412
    [Arguments]     @{ma_don_hang}
    @{encode_orderID}    create list
    FOR     ${i}    IN    @{ma_don_hang}
        run keyword if     '${i}'=='${ma_don_hang}[0]'    append to list     ${encode_orderID}    ${i}
        ...    ELSE    append to list     ${encode_orderID}    %2C${i}
    END
    Log    ${encode_orderID}
    ${encode_orderID}    Convert List to String       ${encode_orderID}
    ${encode_orderID}    remove string      ${encode_orderID}     ,
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    /orders/airway-bills-v2?orderIds=${encode_orderID}&platform=ShopeeOrder&airwayBillType=THERMAL_AIR_WAYBILL     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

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
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Put Request    lolo1    /orders      headers=${headers}    data=${body}
    Should Be Equal As Strings    ${resp1.status_code}    200
    Log    ${resp1.text}
    should contain      ${resp1.text}    "message":"OK"

Lấy thông tin todo-work tại màn hình Tổng quan
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${body}    set variable     {"branchId":"2911,3035,3036,3034"}
    ${resp1}=    Post Request    lolo1    /analysis/todo-work      headers=${headers}    data=${body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Tìm đơn đặt hàng theo tab
    [Documentation]    lỌC THEO SHOPE, TẤT CẢ (in phiếu giao + chưa in phiếu giao), tất cả (chưa sẵn sàng giao + sẵn sàng giao)
    ...     ${ten_tab}    = các trạng thái sau: tab đã xử lý: processed , tab chưa xử lý = unprocessed, tab đơn hủy = to-cancel
    ...     ${order_print_status} = 2 đÃ IN PHIẾU GIAO.     ${order_print_status}=1 chưa in phiếu giao
    [Arguments]     ${ma_don_hang}    ${ten_tab}           ${order_process}=1     ${order_print_status}=no     #    ma_don_hang = OrderId      ${order_process}=1 đơn chưa sẵn sàng giao    OrderProcess=2 đã sẵn sàng giao
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order_1}    Set Variable    {"page":1,"limit":20,"search":"${ma_don_hang}","BranchId":"2911,3035,3036,3034","tab":"${ten_tab}","exact":true,"OrderProcess":${order_process},"IncludeLZD":true,"canceledTabFilter":"all"}
    ${get_order_2}    Set Variable    {"page":1,"limit":20,"search":"${ma_don_hang}","BranchId":"2911,3035,3036,3034","tab":"${ten_tab}","exact":true,"OrderProcess":${order_process},"OrderPrintStatus":${order_print_status},"IncludeLZD":true,"canceledTabFilter":"all"}
    ${get_order}    set variable if     '${order_print_status}'=='no'    ${get_order_1}    ${get_order_2}
    Log    ${get_order}
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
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
    ${get_order}    Set Variable    {"page":1,"limit":20,"search":"${order_id}","BranchId":"2911,3035,3036,3034","tab":"to-cancel","exact":true,"IncludeLZD":true,"canceledTabFilter":"all"}
    Log    ${get_order}
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True       max_retries=${max_retries}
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
    ${get_order}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"shipped","exact":true}
    Log    ${get_order}
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True       max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Đang giao
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"shipping","exact":true}
    Log    ${get_order}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Đã in phiếu giao
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"processed","OrderPrintStatus":2,"exact":true}
    Log    ${get_order}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True       max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Đơn hủy
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"to-cancel","exact":true, "canceledTabFilter": "all"}
    Log    ${get_order}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Đơn hủy lọc theo trạng thái 'chờ xử lý hủy'
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"to-cancel","exact":true,"IncludeLZD":true,"canceledTabFilter":"to-cancel"}
    Log    ${get_order}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả đơn hàng đã sẵn sàng giao trong DS Đã xử lý
    Get BearerToken as suite variable    admin
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"processed","exact":true,"OrderProcess":2}
    Log    ${data_cancel_oder}
    Create Session    lolo1    ${endpoint_kvpos_oders}   verify=True      max_retries=${max_retries}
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
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"processed","exact":true,"OrderProcess":2}
    Log    ${data_cancel_oder}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Đã xử lý
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"processed","exact":true}
    Log    ${data_cancel_oder}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Lấy đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"processed","exact":true,"OrderProcess":1}
    Log    ${data_cancel_oder}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Chưa xử lý
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${timestamp}=    get timestamp
    ${data_get_oders}    Set Variable    { "page": 1, "limit": 20, "BranchId":"2911,3035,3036,3034", "tab": "unprocessed", "exact": true }
    Log    ${data_get_oders}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True   max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_get_oders}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

Lấy tất cả đơn hàng trong DS Trả hàng hoàn tiền
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_return_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","exact":true}
    Log    ${data_return_oder}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True      max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_return_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - wait success    ${order_sn}

Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Trả hàng hoàn tiền
    should contain    ${response.text}      ${order_sn}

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
    ${response}     Lấy tất cả đơn hàng trong DS Đang giao
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng trong DS Đã in phiếu giao
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Đã in phiếu giao - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Đã in phiếu giao - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đã in phiếu giao
    should contain    ${response.text}      ${order_sn}