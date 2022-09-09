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
Tìm đơn đặt hàng tại tab đã xử lý
    [Documentation]    lỌC THEO SHOPE, TẤT CẢ (in phiếu giao + chưa in phiếu giao), tất cả (chưa sẵn sàng giao + sẵn sàng giao)
    [Arguments]     ${ma_don_hang}    #    ma_don_hang = OrderId
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${get_order}    Set Variable    {"page":1,"limit":20,"search":"${ma_don_hang}","BranchId":"2911,3035,3036,3034","tab":"processed","exact":true,"OrderProcess":1,"ShopId":${shopee_api_shop_id},"IncludeLZD":true,"canceledTabFilter":"all"}
    Log    ${get_order}
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${get_order}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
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
    Create Session    lolo1    ${endpoint_kvpos_oders}  verify=True  timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_get_oders}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}