*** Settings ***
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           JSONLibrary
Library           ../../Common/Lib/authorize.py
Resource          api_dang_nhap.robot
Resource          api_man_hinh_tong_quan.robot
Resource          api_hang_hoa.robot
Resource          api_don_hang.robot
Resource          api_nha_cung_cap.robot
Resource          ../../Common/Lib/list_dictionary.robot

*** Variables ***
${endpoint_shopee_create_order}                     /api/v1/orders/create
${endpoint_shopee_update_order_status}              /api/v1/orders/update/status
${endpoint_shopee_webhook_tool}                     ${endpoint_webhook_tool}
${endpoint_shopee_webhook_update_stt}               /api/webhookshopee
${endpoint_cancel_oder_raw}                         /orders/{}/cancel
${endpoint_get_order}                               api/v1/orders/detail
${endpoint_make_return_order}                       /api/v1/returns/make-return-order
${endpoint_get_return_order}                        /api/v1/returns/get
*** Keywords ***
Click sẵn sàng giao cho đơn hàng shopee tại tab đã xứ lý
    [Arguments]    ${ma_don_hang}
    ${body}    set variable     {"OrderProcess":2}
    ${resp}    Tìm kiếm đơn hàng theo tab     ${ma_don_hang}    processed
    ${id_don_hang}    set variable    ${resp.json()['_id']}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    Content-Type=application/json
    Create Session    session1    ${endpoint_kvpos_oders}     headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    put request    session1    /orders/${id_don_hang}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Lấy thông tin chi tiết đơn hàng tại tab chưa xử lý
    [Arguments]    ${ma_don_hang}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}   #Content-Type=application/json; charset=utf-8
    Create Session    session1    ${endpoint_kvpos_oders}     headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request     session1    /orders/${ma_don_hang}?tab=unprocessed
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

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
    ${channel_id}     get Channel Id sàn shopee   ${input_shopee}
    ${data_webhook_update_stt}    Set Variable    { "shop_id": ${channel_id}, "code": 3, "data": { "ordersn": "${order_sn}", "status": "${order_Status}", "update_time" : ${timestamp} }, "timestamp": ${timestamp} }
    Log    ${data_webhook_update_stt}
    Create Session    lolo1    ${endpoint_shopee_webhook_tool}   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_shopee_webhook_update_stt}   data=${data_webhook_update_stt}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.text}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Cập nhật trạng thái đơn hàng
    [Documentation]     1. CHƯA XỬ LÝ: order_status = READY_TO_SHIP  tracking_no =rỗng
    ...    2. ĐÃ XỬ LÝ : order_status = READY_TO_SHIP, và tracking_no =  khác rỗng
    ...    3. ĐANG GIAO:  "SHIPPED" hoặc "TO_CONFIRM_RECEIVE"
    ...    4. ĐÃ GIAO : order_status: = "COMPLETED", và
    ...    LogisticsStatus = "LOGISTICS_DELIVERY_DONE"
    ...    5. YÊU CẦU HỦY: order_status: = "IN_CANCEL"

    [Arguments]    ${get_ma_dh_shopee}    ${order_Status}
    ${headers}    Create Dictionary    Content-Type=application/json
    ${data_update_stt}    Set Variable    { "orderSn": "${get_ma_dh_shopee}", "orderStatus": "${order_Status}", "tracking_no":"123" }
    Log    ${data_update_stt}
    Create Session    lolo1    ${endpoint_shopee_tool}   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Post Request    lolo1    ${endpoint_shopee_update_order_status}   data=${data_update_stt}    headers=${headers}
    Log    ${resp1.request.body}
    Log    ${resp1.json()}
    log    ${resp1.status_code}
    Should Be Equal As Strings    ${resp1.status_code}    200

Tạo đơn đặt hàng shopee với hàng hóa đã mapping với hàng hóa KV
    [Arguments]    ${input_shopee}    ${ma_hh_kv}      ${so_luong_san_pham}   ${gia_san_pham}    ${order_Status}    ${tracking_No}=${EMPTY}
    #Chuyển bị data 'thông tin người dùng'
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    09${rand_num}
    # Tạo đơn đặt hàng mới
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn       ${ma_hh_kv}
    ${get_parent_item_id}    set variable     ${resp.json()['Data'][0]['ProductMappings'][0]['ParentProductChannelId']}
    ${get_item_sku}     set variable     ${resp.json()['Data'][0]['ProductMappings'][0]['ProductChannelSku']}
    ${get_item_id}      set variable    ${resp.json()['Data'][0]['ProductMappings'][0]['ProductChannelId']}
    ${item_name}        set variable     ${resp.json()['Data'][0]['ProductMappings'][0]['ProductChannelName']}
    ${data_item}        catenate    {"itemId":${get_parent_item_id},"itemSku":"${get_item_sku}", "itemName": "${item_name}","variationId":${get_item_id}, "variationSku":"${get_item_sku}","variationOriginalPrice": ${gia_san_pham},"variationQuantityPurchased": ${so_luong_san_pham}}
    Log     ${data_item}
    ${channel_id}     get Channel Id sàn shopee   ${input_shopee}
    ${data}         Catenate    { "recipientAddress": { "name": "${ten_kh}", "phone": "${dien_thoai}", "city": "${dia_chi}", "district": "${phuong_xa}", "state": "${dia_chi}", "fullAddress": "${dia_chi}" }, "messageToSeller": "${phuong_xa}", "note": "${phuong_xa}", "orderItems": [${data_item}], "trackingNo": "${trackingNo}", "buyerUsername": "${ten_kh}", "shopId": ${shopee_api_shop_id} }
    Log    ${data}
    ${headers}    Create Dictionary    Content-Type=application/json
    Create Session    lolo    ${endpoint_shopee_tool}   verify=False   timeout=${timeout}     max_retries=${max_retries}     verify=False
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

Xóa maping hàng hóa 1-1 bằng sản phẩm KV
    [Arguments]     ${ma_hh_kv}
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn     ${ma_hh_kv}
    ${mapping_id_check}    run keyword and return status     set variable      ${resp.json()['Data'][0]['ProductMappings'][0]['Id']}
    ${mapping_id}      set variable if    '${mapping_id_check}'=='True'    ${resp.json()['Data'][0]['ProductMappings'][0]['Id']}    0
    run keyword if     '${mapping_id}'=='0'    fail     hàng hóa ${ma_hh_kv} không có mapping hàng hóa
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    #Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    delete request    session1    /fp/omnichannel/deleteProductMappingById?ProductMappingId=${mapping_id}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}     "status":"OK"
    [Return]     ${response}

Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn
    [Arguments]    ${ma_hh_kv}
    ${pr_kv_id}    Get ID hàng hóa KV theo mã hàng hóa       ${ma_hh_kv}
    ${body}    set variable     {"productIds":[${pr_kv_id}]}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/omnichannel/mappingproducts    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Lấy thông tin hàng hóa trên sàn shopee chưa có liên kết với KV
    [Documentation]     Chú ý chỉ lấy được tên hàng hóa chưa có liên kết, nếu hàng hóa này có liên kết với hàng hóa KV rồi sẽ không tìm thấy hàng hóa
    [Arguments]     ${shop_name}    ${sku_hh_san}
    ${channel_id}    get Channel Id sàn shopee    ${shop_name}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request     session1    /fp/omnichannel/autocompletechannelproduct?channelId=${channel_id}&skip=0&term=${sku_hh_san}&top=20
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

get Channel Id sàn shopee
    [Arguments]    ${shop_name}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /fp/omnichannel/retailer-channels?includeChannelInActive=1
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}     ${shop_name}
    ${channel_id}    get regexp matches     ${response.text}     .ChannelId.:(\\d+),"RetailerId":\\d+,"Name":"${shop_name}"    1
    log    ${channel_id}[0]
    [Return]    ${channel_id}[0]

Mapping hàng hóa 1 -1 sàn shopee
    [Arguments]    ${shop_name}     ${sku_hh_san}    ${ma_hh_kv}
    ${channel_id}    get Channel Id sàn shopee     ${shop_name}
    ${pr_kv_id}    Get ID hàng hóa KV theo mã hàng hóa       ${ma_hh_kv}
    # lấy thông tin hh sàn
    ${resp}    Lấy thông tin hàng hóa trên sàn shopee chưa có liên kết với KV     ${shopee_shop}     ${sku_hh_san}
    ${check}    run keyword and return status        log    ${resp.json()[0]['ParentItemId']}
    run keyword if    '${check}'=='False'    fail     Hàng hóa ${sku_hh_san} đã mapping với ${ma_hh_kv}
    ${parent_item_id}    set variable     ${resp.json()[0]['ParentItemId']}
    ${body}    set variable     {"ChannelId":${channel_id},"ProductKvId":${pr_kv_id},"OrderId":"","ProductChannelTrackKey":"${parent_item_id}","InvoiceId":""}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/omnichannel/mapping-kv-product    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    # check_kq
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn      ${ma_hh_kv}
    should contain    ${resp.text}    "ProductChannelSku":"${sku_hh_san}"
