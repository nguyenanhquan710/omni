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
Click đồng ý Hủy đơn trên tab Đơn hủy
    [Arguments]    ${ma_don_hang}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${body}    set variable     {"shopId":${shopee_api_shop_id},"platform":"ShopeeOrder","operation":"ACCEPT"}
    ${resp1}=    Post Request    lolo1    /orders/${ma_don_hang}/buyer-cancellation     headers=${headers}    data=${body}
    Log    ${resp1.text}
    should contain     ${resp1.text}    "message":"OK"
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy thông tin todo-work tại màn hình Tổng quan
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${body}    set variable     {"branchId":"2911,3035,3036,3034"}
    ${resp1}=    Post Request    lolo1    /analysis/todo-work      headers=${headers}    data=${body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy thông tin hãng vận chuyển
    [Arguments]     ${ma_don_hang}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    /logistics/shopee/init_info?shopId=${shopee_api_shop_id}&orderId=${ma_don_hang}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${address_id}    set variable     ${resp1.json()['pickup']['address_list'][0]['address_id']}
    ${pickup_time_id}    set variable      ${resp1.json()['pickup']['address_list'][0]['time_slot_list'][0]['pickup_time_id']}    #     [pickup_time_id]}
    [Return]     ${address_id}    ${pickup_time_id}

Click Xác nhận đơn hàng loạt bằng API
    [Documentation]      Giao hàng loạt nhiều  đơn hàng thành công.    ${phuong_thuc_giao} = 0 <=> Hãng VC đến lấy hàng    hoặc    ${phuong_thuc_giao} != 0 <=> Tự mang hàng đến bưu cục
    [Arguments]     ${phuong_thuc_giao}   @{ma_don_hang}
    ### Get thông tin giao hàng, hãng vận chuyển, thời gian
    ${address_id}   ${pickup_time_id}     run keyword if     '${phuong_thuc_giao}'=='0'    Lấy thông tin hãng vận chuyển      ${ma_don_hang[0]}
    ##### click button nhận đơn
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}    create list
    FOR    ${i}    IN     @{ma_don_hang}
        ${data_1}    set variable if    '${phuong_thuc_giao}'=='0'     {"shopId":${shopee_api_shop_id},"orderId":"${i}","addressId":${address_id},"branchIdNeeded":true,"pickUpTimeId":"${pickup_time_id}"}
        ${data_2}    set variable if    '${phuong_thuc_giao}'!='0'     {"shopId":${shopee_api_shop_id},"orderId":"${i}"}
        run keyword if      '${phuong_thuc_giao}'=='0'     append to list    ${data}    ${data_1}
        ...    ELSE     append to list    ${data}    ${data_2}
    END
    ${data}    convert list to string     ${data}
    log     ${data}
    #####
    ${body}    Set Variable if    '${phuong_thuc_giao}'=='0'     {"orders":[${data}],"pickUp":1,"dropOff":0}     {"orders":[${data}],"pickUp":0,"dropOff":1}
    Log    ${body}
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /logistics/shopee/bulk-init   data=${body}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Tìm đơn đặt hàng theo tab
    [Documentation]    lỌC THEO SHOPE, TẤT CẢ (in phiếu giao + chưa in phiếu giao), tất cả (chưa sẵn sàng giao + sẵn sàng giao)
    ...     ${ten_tab}    = các trạng thái sau: tab đã xử lý: processed , tab chưa xử lý = unprocessed, tab đơn hủy = to-cancel
    [Arguments]     ${ma_don_hang}    ${ten_tab}           #    ma_don_hang = OrderId
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"search":"${ma_don_hang}","BranchId":"2911,3035,3036,3034","tab":"${ten_tab}","exact":true,"OrderProcess":1,"ShopId":${shopee_api_shop_id},"IncludeLZD":true,"canceledTabFilter":"all"}
    Log    ${get_order}
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    should contain      ${resp1.text}     "OrderId":"${ma_don_hang}"
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy tất cả đơn hàng trong DS Đã giao
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"shipped","exact":true}
    Log    ${get_order}
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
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
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True  timeout=${timeout}     max_retries=${max_retries}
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
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True  timeout=${timeout}     max_retries=${max_retries}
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
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True  timeout=${timeout}     max_retries=${max_retries}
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
    Create Session    lolo1    ${endpoint_kvpos_oders}   verify=True  timeout=${timeout}     max_retries=${max_retries}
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
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True  timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    [Return]     ${resp1}

Lấy đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"processed","exact":true,"OrderProcess":1}
    Log    ${data_cancel_oder}
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True  timeout=${timeout}     max_retries=${max_retries}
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
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True  timeout=${timeout}   max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_get_oders}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}

Xác nhận đơn hàng chưa xử lý trên posonline
    [Arguments]    ${order_id}      ${shop_id}    ${confirm}=true
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}       catenate          {"orders":[{"ShopId":"${shop_id}","OrderId":"${order_id}","Confirmed":${confirm}}]}
    Create Session    api    ${endpoint_kvpos_oders}  verify=True    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Post Request    api    /orders/tiki/dropship/confirm   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Xác nhận danh sách đơn hàng dropship trên posonline
    [Arguments]    ${list_order_id}      ${shop_id}    ${confirm}=true
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${count}      get length    ${list_order_id}
    ${list_order_str}   catenate    ${EMPTY}
    FOR     ${i}    IN RANGE    ${count}
            ${list_order_str}   catenate    ${list_order_str}{"ShopId":"${shop_id}","OrderId":"${list_order_id[${i}]}","Confirmed":${confirm}},
    END
    ${list_order_str}    get substring   ${list_order_str}    0    -1
    log    ${list_order_str}
    ${data}       catenate          {"orders":[${list_order_str}]}
    Create Session    api    ${endpoint_kvpos_oders}  verify=True    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Post Request    api    /orders/tiki/dropship/confirm   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Xác nhận đơn hàng seller delivery chưa xử lý trên posonline
    [Documentation]    item_enough    full: còn hàng  -  none: hết hàng
    [Arguments]    ${order_id}      ${shop_id}    ${item_enough}=full
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}       catenate          {"orders":[{"ShopId":"${shop_id}","OrderId":"${order_id}","FulfillmentType":"seller_delivery","AvailableItemIds":[],"ItemEnough": "${item_enough}"}]}
    Create Session    api    ${endpoint_kvpos_oders}  verify=True    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Post Request    api    /orders/tiki/confirm   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Xác nhận danh sách đơn hàng seller delivery chưa xử lý trên posonline
    [Documentation]    item_enough    full: còn hàng  -  none: hết hàng
    [Arguments]    ${list_order_id}      ${shop_id}    ${item_enough}=full
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${count}      get length    ${list_order_id}
    ${list_order_str}   catenate    ${EMPTY}
    FOR     ${i}    IN RANGE    ${count}
            ${list_order_str}   catenate    ${list_order_str}{"ShopId":"${shop_id}","OrderId":"${list_order_id[${i}]}","FulfillmentType":"seller_delivery","AvailableItemIds":[],"ItemEnough": "${item_enough}"},
    END
    ${list_order_str}    get substring   ${list_order_str}    0    -1
    log    ${list_order_str}
    ${data}       catenate          {"orders":[${list_order_str}]}
    Create Session    api    ${endpoint_kvpos_oders}  verify=True    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Post Request    api    /orders/tiki/confirm   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Chuyển sang trạng thái đã sẵn sàng giao cho đơn hàng
    [Arguments]    ${order_id}
    ${response}     Lấy đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    ${id}           Get data from response json    ${response.json()}    $..orders[?(@.OrderId=='${order_id}')]._id
    Log    ${id}
    ${data}       Catenate     {"OrderProcess":2}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    api    ${endpoint_kvpos_oders}  verify=True    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Put Request    api    /orders/${id}   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

In phiếu giao cho đơn hàng
    [Documentation]     tikiLabel:   Nhãn vận chuyển=shipping_stamp_url , Phiếu danh sách sản phẩm=shipping_label_url , cả 2=shipping_stamp_url,shipping_label_url
    ...                 platform:    Tiki=TikiOrder
    [Arguments]    ${order_id}    ${platform}   ${tikiLabels}=shipping_stamp_url,shipping_label_url
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${params}     Create Dictionary     orderIds=${order_id}    platform=${platform}    tikiLabels=${tikiLabels}
    Create Session    api    ${endpoint_kvpos_oders}  verify=True    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Get Request    api    /orders/airway-bills  params=${params}  headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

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

Kiểm tra đơn hàng không nằm trong DS Chưa xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không nằm trong DS Chưa xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng không nằm trong DS Chưa xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Chưa xử lý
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