*** Settings ***
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Library           ../../Common/Lib/authorize.py
Resource          api_dang_nhap.robot
Resource          api_man_hinh_tong_quan.robot
Resource          api_hang_hoa.robot
Resource          api_don_hang.robot
Resource          api_nha_cung_cap.robot
Resource          ../../Common/Lib/list_dictionary.robot

*** Variables ***
${endpoint_lazada_create_order_info}        /mock/order/create-order-info
${endpoint_lazada_update_order_status}      /mock/order/update-order-status

*** Keywords ***
Chờ đơn hàng lazada về tab đã xử lý
    [Arguments]      ${order_number}
    wait until keyword succeeds      ${retry}x     ${retry_interval}     Tìm kiếm đơn hàng theo tab          ${order_number}     ready_to_ship

Tạo đơn hàng trả hàng hoàn tiền
    [Arguments]    ${ma_hh_kv}           ${reverse_status}
    ${info}     ${resp}    Tạo đơn đặt hàng Lazada qua API     ${ma_hh_kv}       ready_to_ship
    ${order_number}     get from dictionary    ${info}     ma_dh_lazada
    Chờ đơn hàng lazada về tab đã xử lý              ${order_number}
    ${reverse_order_id}           API Tạo thông tin hoàn trả đơn hàng       ${order_number}
    Update thông tin hoàn trả hàng         ${order_number}     ${reverse_order_id}     ${reverse_status}
    log to console                ${reverse_order_id}

Tạo đơn đặt hàng Lazada qua API
    [Arguments]         ${ma_hh_kv}       ${order_status}    ${tracking_code}=111
    ${shop_id}    set variable    ${lazada_api_shop_id}
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${first_name}     catenate    FIRST_NAME_${rand_str}
    ${last_name}      catenate    LAST_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    ${order_number}     Generate Random String      8     123456789
    ########
    ${date_time}    get time
    ${promised_shipping_times}    Add Time To Date    ${date_time}    5 days
    ${sla_time_stamp}     Add Time To Date    ${date_time}    4 days
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    ${item_name}    set variable     ${resp.json()['Data'][0]['ProductMappings'][0]['ProductChannelName']}
    ${item_sku}    set variable     ${resp.json()['Data'][0]['ProductMappings'][0]['ProductChannelSku']}
    ${item_id}    set variable     ${resp.json()['Data'][0]['ProductMappings'][0]['ProductChannelId']}
    ${item_price}    set variable     ${resp.json()['Data'][0]['BasePrice']}
#    ###
    ${data_str}    set variable     { "shop_id": ${shop_id }, "order": { "voucher": "0.00", "warehouse_code": "dropshipping", "order_number": ${order_number}, "voucher_code": "3432", "gift_option": "0", "shipping_fee_discount_platform": "0.00", "customer_last_name": "${last_name}", "promised_shipping_times": "${promised_shipping_times}", "price": "${item_price}", "national_registration_number": "1123", "shipping_fee_original": "0.00", "payment_method": "COD", "customer_first_name": "${first_name}", "shipping_fee_discount_seller": "0.00", "shipping_fee": "0.00", "branch_number": "2222", "tax_code": "1234", "items_count": "1", "delivery_info": "1", "statuses": [ "delivered", "delivered" ], "address_billing": { "country": "Singapore", "address3": "address3", "address2": "address2", "city": "Singapore-Central", "phone": "${dien_thoai}", "address1": "${dia_chi}", "post_code": "239195", "phone2": "${dien_thoai}", "last_name": "${last_name}", "address5": "address5", "address4": "address4", "first_name": "${first_name}" }, "extra_attributes": "{\\"TaxInvoiceRequested\\":\\"true\\"}", "order_id": ${order_number}, "gift_message": "Gift", "remarks": "remarks", "address_shipping": { "country": "Singapore", "address3": "address3", "address2": "address2", "city": "Singapore-Central", "phone": "94236248", "address1": "${dia_chi}", "post_code": "247979", "phone2": "1******2", "last_name": "${last_name}", "address5": "1******2", "address4": "address4", "first_name": "${first_name}" } }, "items": [ { "pick_up_store_info": { "pick_up_store_address": "Ali Center, Shenzhen", "pick_up_store_name": "Alibaba", "pick_up_store_open_hour": [ "[\\"Sunday 9: 00-18: 00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8: 00-20: 00\\"]", "[\\"Sunday 9: 00-18: 00\\", \\"Mondday,Tuesday,Wendnesday,Thursday,Friday 8: 00-20: 00\\"]" ], "pick_up_store_code": "d4b04804-9192-4a8c-8ed1-5ebcd7d3c067" }, "tax_amount": "6.48", "reason": "reason", "sla_time_stamp": "${sla_time_stamp}", "voucher_seller": "0.00", "purchase_order_id": "3454", "voucher_code_seller": "X234", "voucher_code": "X3453", "package_id": "345", "buyer_id": "1001", "variation": "1", "product_id": "12345", "voucher_code_platform": "Y123", "purchase_order_number": "345345", "sku": "BRSD#02", "order_type": "Normal", "invoice_number": "1342", "cancel_return_initiator": "", "shop_sku": "BE494HLAAUE3SGAMZ-39898", "is_reroute": "0", "stage_pay_status": "unpaid", "sku_id": "666", "tracking_code_pre": "", "order_item_id": "98108", "shop_id": "${shop_id}", "order_flag": "GUARANTEE", "is_fbl": "0", "name": "${item_name}", "delivery_option_sof": "0", "order_id": "31202", "status": "${order_status}", "product_main_image": "http://th-live-02.slatic.net/p/3/jianyue-7699-09550735-ccd244666871f12a523c77d68cd76d74-catalog.jpg", "voucher_platform": "0.00", "paid_price": "${item_price}", "product_detail_url": "http://www.lazada.co.th/535590.html", "warehouse_code": "WH-01", "promised_shipping_time": "2014-10-15 19:12:15 +0800", "shipping_type": "Dropshipping", "voucher_seller_lpi": "0.00", "shipping_fee_discount_platform": "0.00", "wallet_credits": "0.00", "currency": "SGD", "shipping_provider_type": "STANDARD", "voucher_platform_lpi": "0.00", "shipping_fee_original": "0.00", "item_price": "${item_price}", "is_digital": "0", "shipping_service_cost": "0", "tracking_code": "${tracking_code}", "shipping_fee_discount_seller": "0.00", "shipping_amount": "0.00", "reason_detail": "reason detail", "return_status": "1", "shipment_provider": "LEL", "voucher_amount": "0.00", "digital_delivery_info": "delivery", "extra_attributes": "null" } ] }
    Log    ${data_str}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo      ${endpoint_lazada_pos_tool}        verify=False       max_retries=${max_retries}
    FOR      ${time}     IN RANGE      5
        ${resp}=    Post Request    lolo    ${endpoint_lazada_create_order_info}   data=${data_str}    headers=${headers}
        Exit For Loop If    '${resp.status_code}'=='200'
    END
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${info}    create dictionary
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_lazada=${order_number}
    log to console      ${order_number}
    [Return]    ${info}     ${resp}

Lấy thông tin hàng hóa trên sàn lazada chưa có liên kết với KV
    [Documentation]     Chú ý chỉ lấy được tên hàng hóa chưa có liên kết, nếu hàng hóa này có liên kết với hàng hóa KV rồi sẽ không tìm thấy hàng hóa
    [Arguments]     ${shop_name}    ${sku_hh_san}
    ${channel_id}    get Channel Id sàn lazada    ${shop_name}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request     session1    /fp/omnichannel/autocompletechannelproduct?channelId=${channel_id}&skip=0&term=${sku_hh_san}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

get Channel Id sàn lazada
    [Arguments]    ${shop_name}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /fp/omnichannel/retailer-channels?includeChannelInActive=1
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}     ${shop_name}
    ${channel_id}    get regexp matches    ${response.text}     "ChannelId":(\\d+),"RetailerId":${retailer_id},"Name":"${shop_name}     1
    log    ${channel_id}[0]
    [Return]    ${channel_id}[0]

Mapping hàng hóa 1 -1 sàn lazada
    [Arguments]    ${shop_name}     ${sku_hh_san}    ${ma_hh_kv}
    ${channel_id}    get Channel Id sàn lazada    ${shop_name}
    ${pr_kv_id}    Get ID hàng hóa KV theo mã hàng hóa       ${ma_hh_kv}
    # lấy thông tin hh sàn
    ${resp}    Lấy thông tin hàng hóa trên sàn lazada chưa có liên kết với KV     ${shop_name}     ${sku_hh_san}
    ${check}    run keyword and return status        log    ${resp.json()[0]['ParentItemId']}
    run keyword if    '${check}'=='False'    fail     Hàng hóa ${sku_hh_san} đã mapping với ${ma_hh_kv}
    ${parent_item_id}    set variable     ${resp.json()[0]['ParentItemId']}
    ${body}    set variable     {"ChannelId":${channel_id},"ProductKvId":${pr_kv_id},"OrderId":"","ProductChannelTrackKey":"${parent_item_id}","InvoiceId":""}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/omnichannel/mapping-kv-product    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    # check_kq
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn      ${ma_hh_kv}
    should contain    ${resp.text}    "ProductChannelSku":"${sku_hh_san}"

Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn
    [Arguments]    ${ma_hh_kv}
    ${pr_kv_id}    Get ID hàng hóa KV theo mã hàng hóa       ${ma_hh_kv}
    ${body}    set variable     {"productIds":[${pr_kv_id}]}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/omnichannel/mappingproducts    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Xóa maping hàng hóa 1-1 bằng sản phẩm KV
    [Arguments]     ${ma_hh_kv}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    ${mapping_id_check}    run keyword and return status     set variable      ${resp.json()['Data'][0]['ProductMappings'][0]['Id']}
    ${mapping_id}      set variable if    '${mapping_id_check}'=='True'    ${resp.json()['Data'][0]['ProductMappings'][0]['Id']}    0
    run keyword if     '${mapping_id}'=='0'    fail     hàng hóa ${ma_hh_kv} không có mapping hàng hóa
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    #Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    delete request    session1    /fp/omnichannel/deleteProductMappingById?ProductMappingId=${mapping_id}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}     "status":"OK"
    [Return]     ${response}

Click Xác nhận đơn Lazada chưa xử lý
    [Arguments]     ${ma_don_hang}
    ${resp}    Tìm kiếm đơn hàng theo tab      ${ma_don_hang}    unprocessed
    ${order_item_id}    set variable      ${resp.json()['Items'][0]['order_item_id']}
    ${order_id}    set variable      ${resp.json()['OrderId']}
    ${shop_name}    set variable      ${resp.json()['ShopName']}
    ${shop_id}    set variable      ${resp.json()['ShopId']}
    ${body}    set variable     {"orders":[{"Items":[{"order_item_id":${order_item_id}}],"OrderId":"${order_id}","ShopId":${shop_id},"ShopName":"${shop_name}"}]}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${endpoint_kvpos_oders}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /orders/pack-orders    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}     {"succeedOrderIds":["${ma_don_hang}"],"failedOrderIds":[]}
    [Return]     ${response}

Click sẵn sàng giao cho đơn hàng lazada tại tab đã xứ lý
    [Arguments]    ${ma_don_hang}
    ${resp}    Tìm kiếm đơn hàng theo tab     ${ma_don_hang}    processed
    ${order_item_id}    set variable      ${resp.json()['Items'][0]['order_item_id']}
    ${order_id}    set variable      ${resp.json()['OrderId']}
    ${shop_name}    set variable      ${resp.json()['ShopName']}
    ${shop_id}    set variable      ${resp.json()['ShopId']}
    ${tracking_code}    set variable     ${resp.json()['TrackingCode']}
    ${id_don_hang}    set variable    ${resp.json()['_id']}
    ${body}    set variable     {"orders":[{"Items":[{"order_item_id":${order_item_id}}],"OrderId":"${order_id}","ShipmentProvider":"AhaMove","ShopId":${shop_id},"ShopName":"${shop_name}","TrackingCode":"TRACK-${tracking_code}"}]}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json
    Create Session    session1    ${endpoint_kvpos_oders}     headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /orders/rts-lazada    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

API Tạo thông tin hoàn trả đơn hàng
    [Documentation]    phải gọi API 'Tạo đơn hàng sàn Lazada Pos Online' trước
    [Arguments]       ${order_id}
    ${timestamp}=    get timestamp
    ${resp}    Tìm kiếm đơn hàng theo tab      ${order_id}     ready_to_ship
    ${order_item_id}    set variable      ${resp.json()['Items'][0]['order_item_id']}
    ${trade_order_line_id}    set variable         ${order_item_id}     #generate random string      6     123456789
#    ${resp}    Tìm kiếm đơn hàng theo tab      ${order_id}     processed
#    ${order_item_id}    set variable      ${resp.json()['Items'][0]['order_item_id']}
##    ${order_id}    set variable      ${resp.json()['OrderId']}
#    ${shop_name}    set variable      ${resp.json()['ShopName']}
    ${shop_id}    set variable      ${resp.json()['ShopId']}
    ${headers}    Create Dictionary     Authorization=${bearer}     Content-Type=application/json;charset=utf-8
    ${data}       set variable      { "shop_id": ${shop_id}, "order": { "reverse_order_lines": [ { "return_order_line_gmt_create": ${timestamp}, "is_need_refund": true, "trade_order_gmt_create": ${timestamp}, "reason_text": "Sản phẩm không giống mô tả", "item_unit_price": 715000, "trade_order_line_id": ${trade_order_line_id}, "return_order_line_gmt_modified": ${timestamp}, "ofc_status": "RETURN_RTM_TRANSIT_TO_SHIPPED", "seller_sku_id": "6167314990", "refund_payment_method": "VOYAGER_BANKTRANSFER", "reason_code": 30000215, "whqc_decision": "return_to_merchant", "reverse_status": "REQUEST_INITIATE", "refund_amount": 664600, "is_dispute": false, "reverse_order_line_id": ${trade_order_line_id} } ], "request_type": "RETURN", "is_rtm": false, "shipping_type": "PICK_UP", "trade_order_id": ${order_id} } }
    Log    ${data}
    Create Session    lolo1    ${endpoint_lazada_pos_tool}   verify=False     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /mock/order/create-reverse-info   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${reverse_order_id}         Get Value From Json       ${resp1.json()}          $..reverse_order_id
    ${trade_order_line_id}         convert to string         ${reverse_order_id}[0]
    [Return]    ${trade_order_line_id}

Update thông tin hoàn trả hàng
    [Documentation]    phải gọi 'API create reverse info' trước
    [Arguments]       ${order_id}     ${trade_order_line_id}     ${reverse_status}
    ${timestamp}=    get timestamp
        ${resp}    Tìm kiếm đơn hàng theo tab      ${order_id}     processed
    ${order_item_id}    set variable      ${resp.json()['Items'][0]['order_item_id']}
#    ${order_id}    set variable      ${resp.json()['OrderId']}
    ${shop_name}    set variable      ${resp.json()['ShopName']}
    ${shop_id}    set variable      ${resp.json()['ShopId']}

    ${headers}    Create Dictionary     Authorization=${bearer}     Content-Type=application/json;charset=utf-8
    ${data}       set variable     { "shop_id": ${shop_id}, "reverse_order_id": "${trade_order_line_id}", "reverse_status": "${reverse_status}" }
    Log    ${data}
    Create Session    lolo1    ${endpoint_lazada_pos_tool}   verify=False     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    /mock/order/update-reverse-info   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1}