*** Settings ***
Resource          ../api_access.robot
Resource          ../api_shopee.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py

*** Variables ***
${endpoint_shopee_webhook_tool}                     https://kvpos.com:57923
${endpoint_shopee_webhook_update_stt}               /webhook/shopeeOrderUpdateStatus
${endpoint_kvpos_oders}                             https://k8s.kvpos.com:53024
${endpoint_oders_get}                               /orders/get
${shopee_shop}                                      Platform SANDBOX 3218 240f8e7da4611a92a8f6
${endpoint_cancel_oder_raw}                         /orders/{}/cancel
${endpoint_get_order}                               api/v1/orders/detail
${endpoint_make_return_order}                       /api/v1/returns/make-return-order
${endpoint_get_return_order}                        /api/v1/returns/get

*** Keywords ***
Huỷ đơn hàng sàn shopee qua API
    [Documentation]     cancelReason = UNDELIVERABLE_AREA (Khu vực không thể giao hàng) hoặc cancelReason":"OUT_OF_STOCK" (hết hàng)
    ...    mặc định để hết hàng. Huỷ đơn hàng sẽ xoá đơn hàng trên danh sách chưa xử lý
    [Arguments]     ${ordersn}     ${item_sku}    ${input_shopee}=${shopee_shop}    ${cancelReason}=OUT_OF_STOCK    # ex: ordersn= KOL1644312720297
    Get BearerToken as suite variable    admin
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${endpoint_cancel_oder}     replace string using regexp    ${endpoint_cancel_oder_raw}    {}    ${ordersn}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${get_item_id}   ${get_parent_item_id}     ${get_item_sku}    Get item id, parent item id and item sku in Shopee by Shopee Product Sku thr API    ${input_shopee}    ${item_sku}
    ${data_cancel_oder}    Set Variable    {"orderId":"${ordersn}","shopId":${get_identitykey_id},"platform":"ShopeeOrder","cancelReason":"${cancelReason}","itemId":${get_item_id},"variationId":0}
    Log    ${data_cancel_oder}
    Create Session    lolo1    ${endpoint_kvpos_oders}
    ${resp1}=    Post Request    lolo1    ${endpoint_cancel_oder}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    log to console     Đơn hàng '${ordersn}' đã được huỷ thành công vì ${cancelReason}
    [Return]    ${resp1.json()}

Tạo đơn hàng sàn Shopee Pos Online
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    ${tracking_No}=${EMPTY}
    #Chuyển bị data 'thông tin người dùng'
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    # Tạo đơn đặt hàng mới
    ${length}     Get Length    ${list_sku_san_pham}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
        ${get_item_id}   ${get_parent_item_id}     ${get_item_sku}    Get item id, parent item id and item sku in Shopee by Shopee Product Sku thr API    ${input_shopee}    ${list_sku_san_pham[${index}]}
        ${item_name}    Get item name of shopee sandbox by SKU product    ${input_shopee}    ${get_item_sku}
        IF     '${get_item_id}'=='${get_parent_item_id}'
            Append To List     ${data_item}     { "itemId": ${get_item_id}, "itemSku": "${get_item_sku}", "itemName": "${item_name}", "variationOriginalPrice": ${list_gia_san_pham[${index}]}, "variationQuantityPurchased": ${list_so_luong_san_pham[${index}]} }
        ELSE
            Append To List     ${data_item}     {"itemId":${get_parent_item_id},"itemSku":"${get_item_sku}", "itemName": "${item_name}","variationId":${get_item_id}, "variationSku":"${get_item_sku}","variationOriginalPrice": ${list_gia_san_pham[${index}]},"variationQuantityPurchased": ${list_so_luong_san_pham[${index}]}}
        END
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}         Catenate    { "recipientAddress": { "name": "${ten_kh}", "phone": "${dien_thoai}", "city": "${dia_chi}", "district": "${phuong_xa}", "state": "${dia_chi}", "fullAddress": "${dia_chi}" }, "messageToSeller": "${phuong_xa}", "note": "${phuong_xa}", "orderItems": [${data_item}], "trackingNo": "${trackingNo}", "buyerUsername": "${ten_kh}", "shopId": ${get_identitykey_id} }
    Log    ${data}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${endpoint_shopee_tool}   verify=True
    ${resp}=    Post Request    lolo    ${endpoint_shopee_create_order}   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    201
    #lấy ra orderSn và Cập nhật trạng thái đơn hàng
    ${get_ma_dh_shopee}      Get data from response json     ${resp.json()}      $..orderSn
    Cập nhật trạng thái đơn hàng    ${get_ma_dh_shopee}     ${order_Status}
    # bắn đơn hàng qua webhook
    Post Webhook trạng thái đơn     ${input_shopee}    ${get_ma_dh_shopee}     ${order_Status}
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_shopee=${get_ma_dh_shopee}
    ...    item_id=${get_item_id}
    log to console    Đơn hàng có OrderSN '${get_ma_dh_shopee}' đã được tạo thành công
    [Return]    ${info}

Tạo đơn hàng return sàn Shopee Pos Online
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    ${shopee_api_partner_id}    ${tracking_No}=${EMPTY}
    #Chuyển bị data 'thông tin người dùng'
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    # Tạo đơn đặt hàng mới
    ${length}     Get Length    ${list_sku_san_pham}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
        ${get_item_id}   ${get_parent_item_id}     ${get_item_sku}    Get item id, parent item id and item sku in Shopee by Shopee Product Sku thr API    ${input_shopee}    ${list_sku_san_pham[${index}]}
        ${item_name}    Get item name of shopee sandbox by SKU product    ${input_shopee}    ${get_item_sku}
        IF     '${get_item_id}'=='${get_parent_item_id}'
            Append To List     ${data_item}     { "itemId": ${get_item_id}, "itemSku": "${get_item_sku}", "itemName": "${item_name}", "variationOriginalPrice": ${list_gia_san_pham[${index}]}, "variationQuantityPurchased": ${list_so_luong_san_pham[${index}]} }
        ELSE
            Append To List     ${data_item}     {"itemId":${get_parent_item_id},"itemSku":"${get_item_sku}", "itemName": "${item_name}","variationId":${get_item_id}, "variationSku":"${get_item_sku}","variationOriginalPrice": ${list_gia_san_pham[${index}]},"variationQuantityPurchased": ${list_so_luong_san_pham[${index}]}}
        END
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}         Catenate    { "recipientAddress": { "name": "${ten_kh}", "phone": "${dien_thoai}", "city": "${dia_chi}", "district": "${phuong_xa}", "state": "${dia_chi}", "fullAddress": "${dia_chi}" }, "messageToSeller": "${phuong_xa}", "note": "${phuong_xa}", "orderItems": [${data_item}], "trackingNo": "${trackingNo}", "buyerUsername": "${ten_kh}", "shopId": ${get_identitykey_id} }
    Log    ${data}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${endpoint_shopee_tool}   verify=True
    ${resp}=    Post Request    lolo    ${endpoint_shopee_create_order}   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    201
    #lấy ra orderSn và Cập nhật trạng thái đơn hàng
    ${get_ma_dh_shopee}      Get data from response json     ${resp.json()}      $..orderSn
    Cập nhật trạng thái đơn hàng    ${get_ma_dh_shopee}     ${order_Status}
    # bắn đơn hàng qua webhook
    Post Webhook trạng thái đơn     ${input_shopee}    ${get_ma_dh_shopee}     ${order_Status}
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_shopee=${get_ma_dh_shopee}
    ...    item_id=${get_item_id}
    log to console    Đơn hàng có OrderSN '${get_ma_dh_shopee}' đã được tạo thành công
    [Return]    ${info}
    ${order_sn}     get from dictionary    ${info}     ma_dh_shopee
    set test variable    ${order_sn}         ${order_sn}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${data}    Set Variable    {"images": [ "https://cf.shopee.vn/file/e0008eeb69cab320f013026572088f2d_tn", "https://cf.shopee.vn/file/d72167ca4b6b3754804203660b0c42f3_tn" ], "reason": "DIFFERENT_DESCRIPTION", "items": [${data_item}], "user": { "username": "${ten_kh}", "email": "", "portrait": "" }, "refund_amount": 0, "tracking_number": "", "ordersn": "${order_sn}", "shopid": ${get_identitykey_id}, "dispute_reason": "OTHER", "needs_logistics": false, "amount_before_discount": 0 }
    Log     ${data}
    Create Session    lolo1    ${endpoint_shopee_tool}
    ${resp1}=    Post Request    lolo1    ${endpoint_make_return_order}   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${createTime}      Get data from response json     ${resp1.json()}      $..createTime
    Lấy danh sách đơn hàng return       ${createTime}       ${get_identitykey_id}       ${shopee_api_partner_id}

Lấy danh sách đơn hàng return
    [Arguments]    ${createTime}        ${get_identitykey_id}       ${shopee_api_partner_id}
    ${date} =      Get Current Date
    ${timestamp} =      Convert Date	${date}     	epoch
    ${headers}    Create Dictionary    Content-Type=application/json
    ${data}    Set Variable    {"pagination_offset": 0, "pagination_entries_per_page": 20, "create_time_from": ${createTime}, "create_time_to": ${timestamp}, "timestamp": ${timestamp}, "shopid": ${get_identitykey_id}, "partner_id": ${shopee_api_partner_id} }
    Log    ${data}
    Create Session    lolo1    ${endpoint_shopee_tool}
    ${resp1}=    Post Request    lolo1    ${endpoint_get_return_order}     data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${return_sn}    Get data from response json     ${resp1.json()}      $..returnsn
    set test variable    ${return_sn}       ${return_sn}

Cập nhật trạng thái đơn hàng
    [Documentation]     1. CHƯA XỬ LÝ: order_status = READY_TO_SHIP  tracking_no =rỗng
    ...    2. ĐÃ XỬ LÝ : order_status = READY_TO_SHIP, và tracking_no =  khác rỗng
    ...    3. ĐANG GIAO:  "SHIPPED" hoặc "TO_CONFIRM_RECEIVE"
    ...    4. ĐÃ GIAO : order_status: = "COMPLETED", và
    ...    LogisticsStatus = "LOGISTICS_DELIVERY_DONE"
    ...    5. YÊU CẦU HỦY: order_status: = "IN_CANCEL"

    [Arguments]    ${get_ma_dh_shopee}    ${order_Status}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${data_update_stt}    Set Variable    { "orderSn": "${get_ma_dh_shopee}", "orderStatus": "${order_Status}" }
    Log    ${data_update_stt}
    Create Session    lolo1    ${endpoint_shopee_tool}
    ${resp1}=    Post Request    lolo1    ${endpoint_shopee_update_order_status}   data=${data_update_stt}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Tạo thông tin giao hàng shopee logistics
    [Arguments]    ${get_ma_dh_shopee}      ${logisticsStatus}      ${shop_id}=2962
    ${headers}    Create Dictionary    Content-Type=application/json
    ${data}    Set Variable    { "orderSn": "${get_ma_dh_shopee}", "logisticsStatus": "${logisticsStatus}" , "shopId": "${shop_id}"}
    Log     ${data}
    Create Session    lolo1    ${endpoint_shopee_tool}
    ${resp1}=    Post Request    lolo1    ${endpoint_shopee_create_logistics}   data=${data}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    201

Lấy chi tiết thông tin trạng thái đơn hàng
    [Documentation]   Lấy thông tin trạng thái đơn hàng và created at
    [Arguments]         ${order_sn}     ${shop_id}=2962
    ${headers}      create dictionary    Content-Type=application/json
    ${data}     set variable    {"shopid":"${shop_id}","ordersn_list":["${order_sn}"]}
    log    ${data}
    create session    lolo1     ${endpoint_shopee_tool}
    ${resp1}=   post request    lolo1   ${endpoint_get_order}   data=${data}    headers=${headers}
    log    ${resp1.request.body}
    log    ${resp1.json()}
    log    ${resp1.status_code}
    should be equal as strings    ${resp1.status_code}      200
    ${get_order_status}     Get data from response json     ${resp1.json()}      $..order_status
    set test variable    ${get_order_status}    ${get_order_status}
    ${get_created_at}       Get data from response json     ${resp1.json()}      $..created_at
    set test variable    ${get_created_at}      ${get_created_at}
    ${get_shipping_carrier}     Get data from response json     ${resp1.json()}      $..shipping_carrier
    set test variable    ${get_shipping_carrier}    ${get_shipping_carrier}
    ${get_tracking_no}     Get data from response json     ${resp1.json()}      $..tracking_no
    set test variable    ${get_tracking_no}    ${get_tracking_no}
    ${get_item_name}      Get data from response json     ${resp1.json()}      $..item_name
    set test variable    ${get_item_name}       ${get_item_name}
    ${get_total_amount}     Get data from response json     ${resp1.json()}      $..total_amount
    set test variable    ${get_total_amount}      ${get_total_amount}


Post Webhook trạng thái đơn
    [Documentation]     1. CHƯA XỬ LÝ: order_status = READY_TO_SHIP  tracking_no =rỗng
    ...    2. ĐÃ XỬ LÝ : order_status = READY_TO_SHIP, và tracking_no =  khác rỗng
    ...    3. ĐANG GIAO:  "SHIPPED" hoặc "TO_CONFIRM_RECEIVE"
    ...    4. ĐÃ GIAO : order_status: = "COMPLETED", và
    ...    LogisticsStatus = "LOGISTICS_DELIVERY_DONE"
    ...    5. YÊU CẦU HỦY: order_status: = "IN_CANCEL"

    [Arguments]    ${input_shopee}     ${order_sn}     ${order_Status}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${timestamp}=    get timestamp
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data_webhook_update_stt}    Set Variable    { "shop_id": ${get_identitykey_id}, "code": 3, "data": { "ordersn": "${order_sn}", "status": "${order_Status}", "update_time" : ${timestamp} }, "timestamp": ${timestamp} }
    Log    ${data_webhook_update_stt}
    Create Session    lolo1    ${endpoint_shopee_webhook_tool}
    ${resp1}=    Post Request    lolo1    ${endpoint_shopee_webhook_update_stt}   data=${data_webhook_update_stt}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Get item name of shopee sandbox by SKU product
    [Arguments]     ${shopee_name}    ${ItemSku}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${shopee_name}
    ${get_shopee_channel_id}    catenate    ${get_shopee_channel_id}
    ${BRANCH_ID}                catenate    ${BRANCH_ID}
    ${endpoint_product_shopee}      replace string        ${endpoint_product_shopee}   {0}   ${get_shopee_channel_id}
    ${endpoint_product_shopee}      replace string        ${endpoint_product_shopee}   {1}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_shopee}
    ${get_name}      Get data from response json    ${get_resp}    $..Data[?(@.ItemSku=='${ItemSku}')].ItemName
    [Return]    ${get_name}

Get thông tin đơn hàng trên KV Pos
    [Arguments]     ${ordersn}     ${input_shopee}=${shopee_shop}    # ex: ordersn= KOL1644312720297
    ${headers}    Create Dictionary    Content-Type=application/json
    ${timestamp}=    get timestamp
     ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data_get_oders}    Set Variable    { "page": 1, "limit": 20, "search": "${ordersn}", "CreatedAtStart": ${timestamp}, "CreatedAtEnd": ${timestamp}, "BranchId": "${get_identitykey_id}", "tab": "unprocessed", "exact": true }
    Log    ${data_get_oders}
    Create Session    lolo1    ${endpoint_kvpos_oders}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_get_oders}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]    ${resp1.json()}

Lấy tất cả đơn hàng đã sẵn sàng giao trong DS Đã xử lý
    Get BearerToken as suite variable    admin
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"processed","exact":true,"OrderProcess":2}
    Log    ${data_cancel_oder}
    Create Session    lolo1    ${endpoint_kvpos_oders}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${get_oder_sn}     Get Value From Json    ${resp1.json()}    $..OrderId
    log    ${get_oder_sn}
    [Return]     ${get_oder_sn}

Tạo đơn hàng có trạng thái UNPAID trên sàn Shopee Pos Online
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    ${tracking_No}=${EMPTY}
    #Chuyển bị data 'thông tin người dùng'
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    # Tạo đơn đặt hàng mới
    ${length}     Get Length    ${list_sku_san_pham}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
        ${get_item_id}   ${get_parent_item_id}     ${get_item_sku}    Get item id, parent item id and item sku in Shopee by Shopee Product Sku thr API    ${input_shopee}    ${list_sku_san_pham[${index}]}
        ${item_name}    Get item name of shopee sandbox by SKU product    ${input_shopee}    ${get_item_sku}
        IF     '${get_item_id}'=='${get_parent_item_id}'
            Append To List     ${data_item}     { "itemId": ${get_item_id}, "itemSku": "${get_item_sku}", "itemName": "${item_name}", "variationOriginalPrice": ${list_gia_san_pham[${index}]}, "variationQuantityPurchased": ${list_so_luong_san_pham[${index}]} }
        ELSE
            Append To List     ${data_item}     {"itemId":${get_parent_item_id},"itemSku":"${get_item_sku}", "itemName": "${item_name}","variationId":${get_item_id}, "variationSku":"${get_item_sku}","variationOriginalPrice": ${list_gia_san_pham[${index}]},"variationQuantityPurchased": ${list_so_luong_san_pham[${index}]}}
        END
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${get_shopee_channel_id}      ${get_identitykey_id}     Get shopee channel id and identitykey id thr API    ${input_shopee}
    ${data}         Catenate    { "recipientAddress": { "name": "${ten_kh}", "phone": "${dien_thoai}", "city": "${dia_chi}", "district": "${phuong_xa}", "state": "${dia_chi}", "fullAddress": "${dia_chi}" }, "messageToSeller": "${phuong_xa}", "note": "${phuong_xa}", "orderItems": [${data_item}], "trackingNo": "${trackingNo}", "buyerUsername": "${ten_kh}", "shopId": ${get_identitykey_id} }
    Log    ${data}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${endpoint_shopee_tool}   verify=True
    ${resp}=    Post Request    lolo    ${endpoint_shopee_create_order}   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    201
    #lấy ra orderSn
    ${get_ma_dh_shopee}      Get data from response json     ${resp.json()}      $..orderSn
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}
    ...    dia_chi=${dia_chi}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_shopee=${get_ma_dh_shopee}
    ...    item_id=${get_item_id}
    log to console    Đơn hàng có OrderSN '${get_ma_dh_shopee}' đã được tạo thành công
    [Return]    ${info}
    ${order_sn}     get from dictionary    ${info}      ma_dh_shopee
    set test variable    ${order_sn}        ${order_sn}
Lấy tất cả đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    Get BearerToken as suite variable    admin
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data_cancel_oder}    Set Variable    {"page":1,"limit":20,"BranchId":"2911,3035,3036,3034","tab":"processed","exact":true,"OrderProcess":1}
    Log    ${data_cancel_oder}
    Create Session    lolo1    ${endpoint_kvpos_oders}
    ${resp1}=    Post Request    lolo1    ${endpoint_oders_get}   data=${data_cancel_oder}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${get_oder_sn}     Get Value From Json    ${resp1.json()}    $..OrderId
    log    ${get_oder_sn}
    [Return]     ${get_oder_sn}