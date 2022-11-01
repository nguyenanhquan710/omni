*** Settings ***
Resource          ../api_access.robot
Resource          ../api_shopee.robot
Resource          api_pos.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py

*** Variables ***

*** Keywords ***
Click từ chối yêu cầu đổi trả cho đơn tiktok
    [Documentation]     reverse_reject_request_reason_1 : Lý do trả hàng của người mua không hợp lệ     reverse_reject_request_reason_3: Đã sử dụng hoặc bị hỏng
    ...     reverse_reject_request_reason_2 : Không áp dụng trả hàng do thay đổi ý định                 reverse_reject_request_reason_4: sản phẩm được giao đúng tiến độ
    [Arguments]    ${order_id}     ${return_id}    ${reject_reason_key}=reverse_reject_request_reason_1
    ${body}    set variable     {"ShopId":"${tiktok_api_shop_id}","OrderId":"${order_id}","ReturnId":"${return_id}","RejectReasonKey":"${reject_reason_key}","RejectComments":"AUTO TEST KOL - 14468"}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /returns/tiktok/reject      headers=${headers}    data=${body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    should contain      ${resp1.text}    "message":"OK"

Clik đồng ý Chỉ hoàn tiền đơn Tiktok
    [Arguments]     ${order_id}     ${return_id}
    ${body}    set variable     {"ShopId":"${tiktok_api_shop_id}","OrderId":"${order_id}","ReturnId":"${return_id}"}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /returns/tiktok/confirmed      headers=${headers}    data=${body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    should contain      ${resp1.text}    "message":"OK"

Click hủy đơn đặt hàng tiktok trên tab chưa xử lý
    [Documentation]     seller_cancel_reason_out_of_stock    = Hết hàng      seller_cancel_reason_wrong_price     = Lỗi định giá
    ...     seller_cancel_paid_reason_buyer_requested_cancellation    = Người mua yêu cầu hủy
    ...     seller_cancel_paid_reason_address_not_deliver     = Không thể giao hàng đến địa chỉ người mua
    [Arguments]       ${shop_name}     ${shop_id}    ${order_id}    ${cancel_reason}    #    ${san_tmdt}= shopee, tiki, tiktok...
    ${body}    set variable     {"ShopId":"${shop_id}","ShopName":"${shop_name}","OrderId":"${order_id}","Reason":"${cancel_reason}"}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /tiktok/orders/cancel      headers=${headers}    data=${body}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    should contain      ${resp1.text}    "message":"OK"

In phiếu giao cho đơn hàng Tiktok
    [Documentation]     iN PHIẾU Giao 1 đơn hàng in phiếu giao phải in với đơn có Tracking no (dưới thông tin vận chuyển có Tracking no) => ko thì sẽ báo lỗi 412
    [Arguments]     ${ma_don_hang}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    /orders/airway-bills-v2?orderIds=${ma_don_hang}&platform=ShopeeOrder&airwayBillType=THERMAL_AIR_WAYBILL      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

Click sẵn sàng giao với một đơn Tiktok
    [Documentation]     áp dụng với đơn đã xử lý ở trạng thái chưa sẵn sàng giao
    [Arguments]    ${ma_don_hang}
    ${resp}    Tìm đơn đặt hàng theo tab     ${ma_don_hang}      processed     order_process=1
    ${ship_id}    set variable      ${resp.json()['orders'][0]['_id']}
    ${body}    set variable      {"OrderProcess":2}     #    OrderProcess=2 đã sẵn sàng giao
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}    verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Put Request    lolo1    /orders/${ship_id}      headers=${headers}    data=${body}
    Should Be Equal As Strings    ${resp1.status_code}    200
    Log    ${resp1.text}

Xác nhận đơn hàng tiktok chưa xử lý trên posonline
    [Arguments]    ${order_id}      ${shop_id}=${tiktok_api_shop_id}    ${confirm}=true
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}       catenate          {"orders":[{"ShopId":"${tiktok_api_shop_id}","ShopName":"${tiktok_shop}","OrderId":"${order_id}","Items":[{"PackageId":"1663315443492","PickUpType":1}]}]}
    Create Session    api    ${endpoint_kvpos_oders}  verify=False    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Post Request    api    /tiktok/orders/rts   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200