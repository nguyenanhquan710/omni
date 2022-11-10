*** Settings ***
Resource          ../api_access.robot
Resource          ../api_tiki.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py
*** Variables ***
#${endpoint_tiki_pos_tool}                   https://kvpos.com:53030
${endpoit_create_order_tiki}            /mock/orders

*** Keywords ***
Tạo đơn hàng Tiki qua API POS OL
    [Arguments]    ${input_shop_tiki}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_dat_hang}      ${fulfillment_type}       ${order_Status}
    ${rand_str}       generate random string    10
    ${rand_num}       generate random string    8    [NUMBERS]
    ${ten_kh}       catenate    AUTO_NAME_${rand_str}
    ${dia_chi}      catenate    AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate    AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate    AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate    AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate    03${rand_num}
    ${length}     Get Length    ${SKU_sp_tren_san_tiki}
    ${current_date}     get current date
    ${date}     Convert Date      ${current_date}         result_format=%Y-%m-%d %H:%M:%S
    ${time}    add time to date     ${date}     2 days
    ${data_item}      Create List
    ${tong_gia_don_hang}    set variable    0
    FOR    ${index}      IN RANGE    ${length}
        ${tong_gia_don_hang}    evaluate    ${tong_gia_don_hang}+${gia_san_pham[${index}]}*${so_luong_dat_hang[${index}]}
        ${get_item_id}        Get id and item id in Tiki by item sku thr API     ${input_shop_tiki}     ${SKU_sp_tren_san_tiki[${index}]}
        Append To List     ${data_item}       { "product": { "id": "${get_item_id}", "type": "simple", "sku": "${SKU_sp_tren_san_tiki[${index}]}", "name": "${ten_sp_tren_san_tiki[${index}]}", "catalog_group_name": "Làm đẹp - Sức khỏe", "inventory_type": "backorder", "imeis": [], "serial_numbers": [], "thumbnail": "https://salt.tikicdn.com/cache/280x280/ts/product/91/4c/f8/89ea620cfe70b2d4726af29b1c0438db.jpg", "seller_product_code": "MSP0002", "seller_supply_method": null }, "seller": { "id": 135844, "name": "Tiki Marketplace Test 3" }, "confirmation": { "status": "waiting", "confirmed_at": null, "available_confirm_sla": "${time}", "pickup_confirm_sla": null, "histories": [] }, "parent_item_id": 0, "price": ${gia_san_pham[${index}]}, "qty": ${so_luong_dat_hang[${index}]}, "fulfilled_at": null, "is_virtual": false, "is_ebook": false, "is_bookcare": false, "is_free_gift": false, "is_fulfilled": false, "backend_id": 0, "applied_rule_ids": [], "invoice": { "price": ${gia_san_pham[${index}]}, "quantity": ${so_luong_dat_hang[${index}]}, "subtotal": 0, "row_total": 0, "discount_amount": 0, "discount_tikixu": 0, "discount_promotion": 0, "discount_percent": 0, "discount_coupon": 0, "discount_other": 0, "discount_tikier": 0, "discount_tiki_first": 0, "discount_data": {}, "is_seller_discount_coupon": false, "is_taxable": false, "fob_price": 0, "seller_fee": 0, "seller_income": 0, "fees": [] }, "inventory_requisition": null, "inventory_withdrawals": [], "seller_inventory_id": null, "seller_inventory_name": null, "seller_income_detail": { "item_price": ${gia_san_pham[${index}]}, "item_qty": ${so_luong_dat_hang[${index}]}, "shipping_fee": 0, "seller_fees": [ { "id": 348978408, "fee_type_key": "percent_per_item_sales_value", "fee_type_name": "Chiết khấu", "status": 1, "quantity": ${so_luong_dat_hang[${index}]}, "base_amount": 5, "total_amount": 0, "discount_amount": 0, "final_amount": 0 } ], "sub_total": 50000, "seller_income": 50000, "discount": { "discount_shipping_fee": { "sellerDiscount": 0, "fee_amount": 0, "qty": 0, "apply_discount": [], "seller_subsidy": 0, "tiki_subsidy": 0 }, "discount_coupon": { "seller_discount": 0, "platform_discount": 0, "total_discount": 0 }, "discount_tikixu": { "amount": 0 } } } }
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    Log    ${data_item}
    ${get_identitykey_id}     Get tiki identitykey id thr API      ${input_shop_tiki}
    ${data_str}    Set Variable     { "fulfillment_type": "${fulfillment_type}", "status": "${order_Status}", "items": [${data_item}], "status_histories": [], "is_virtual": false, "siblings": [], "tikixu_point_earning": 0, "is_flower_gift": false, "dropship_already": false, "shipment_status_histories": [], "billing_address": { "full_name": "${ten_kh}", "street": "${dia_chi}", "ward": "${phuong_xa}", "ward_tiki_code": "VN034024017", "district": "${khu_vuc}", "district_tiki_code": "VN034024", "region": "${thanh_pho}", "region_tiki_code": "VN034", "country": "Việt Nam", "country_id": "VN" }, "main_substate_text_en": "Order verified", "type": "simple", "state_histories": [], "inventory_status": "backorder", "platform": "mobile-ios", "seller_warehouse": { "id": 244007, "name": "Ha Noi 4 ", "code": "WH000244007", "street": "132/3 Lien Road", "owner": "seller", "warehouse_type": "pickup", "region_code": "VN025", "region_id": 291, "region_name": "Đà Nẵng", "district_code": "VN025004", "district_id": 375, "district_name": "Quận Liên Chiểu", "ward_code": "VN025004004", "ward_id": 1890, "ward_name": "Phường Hòa Khánh Nam", "country_code": "vn", "longitude": 108.15036, "latitude": 16.05089, "active": true }, "linked_code": "", "has_backorder_items": true, "multiseller_confirmation": { "seller_id": 135844, "need_other_sellers_confirm": false }, "original_code": "", "shipping": { "partner_id": null, "partner_name": null, "tracking_code": null, "status": null, "pickup_shipping_code": null, "pickup_partner_code": null, "return_shipping_code": null, "return_partner_code": null, "delivery_shipping_code": null, "delivery_partner_code": null, "plan": { "id": 1, "name": "TikiFAST Giao Tiết Kiệm", "is_free_shipping": false, "promised_delivery_date": "2022-03-28 23:59:59", "description": "Giao vào Thứ hai, 28/03" }, "address": { "full_name": "${ten_kh}", "street": "${dia_chi}", "ward": "${phuong_xa}", "ward_tiki_code": "VN034024017", "district": "${khu_vuc}", "district_tiki_code": "VN034024", "region": " ${thanh_pho}", "region_tiki_code": "VN034", "country": "Việt Nam", "country_id": "VN", "email": null, "phone": "" }, "shipping_detail": null }, "children": [], "shipment_mappings": [], "backend_id": 0, "main_substate": "order_verified", "payment": { "method": "cod", "is_prepaid": false, "status": "success", "description": "Thanh toán tiền mặt khi nhận hàng" }, "is_bookcare": false, "relation_code": "", "is_rma": false, "delivery": { "delivery_confirmed": false, "delivery_confirmed_at": null, "delivery_confirmed_by_customer": false, "delivery_confirmed_by_customer_at": null, "delivery_note": null, "delivery_confirmation": [] }, "main_state": "awaiting_confirmation", "tiki_warehouse": { "id": 17, "name": "Ha Noi 5", "code": "hn4" }, "labels": [], "applied_rule_ids": [], "is_vat_exporting": false, "main_state_text": "Chờ xác nhận", "main_substate_text": "Tiki đã tiếp nhận đơn hàng", "invoice": { "items_count": 1, "items_quantity": ${so_luong_dat_hang[${index}]}, "subtotal": 50000, "grand_total": ${tong_gia_don_hang}, "collectible_amount": 0, "discount_amount": 0, "discount_tikixu": 0, "discount_promotion": 0, "discount_percent": 0, "discount_coupon": 0, "discount_other": 0, "gift_card_amount": 0, "gift_card_code": null, "coupon_code": null, "shipping_amount_after_discount": 0, "shipping_discount_amount": 0, "handling_fee": 0, "other_fee": 0, "total_seller_fee": 0, "total_seller_income": 50000, "purchased_at": "2022-04-22 18:05:02", "tax_info": null }, "main_state_text_en": "Awaiting Confirmation", "customer": { "id": 21095932, "full_name": "${ten_kh}" } }
    log    ${data_str}
    ${headers}    Create Dictionary     Content-Type=application/json       kv-shop-id=${get_identitykey_id}
    Create Session    lolo     ${endpoint_tiki_pos_tool}       verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoit_create_order_tiki}       data=${data_str}     headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    ${get_ma_dh_tiki}      Get data from response json     ${resp.json()}       $..data.code
    ${info}    create dictionary
    ...    item_id=${get_item_id}
    ...    ten_kh=${ten_kh}
    ...    dia_chi=${dia_chi}
    ...    thanh_pho=${thanh_pho}
    ...    khu_vuc=${khu_vuc}
    ...    phuong_xa=${phuong_xa}
    ...    dien_thoai=${dien_thoai}
    ...    ma_dh_tiki=${get_ma_dh_tiki}
    ...    item_id=${get_item_id}
    ...    tong_gia_dh=${tong_gia_don_hang}
    ...    date=${current_date}
    ...    so_luong_item=${length}
    log to console    Đơn hàng có OrderSN '${get_ma_dh_tiki}' đã được tạo thành công
    [Return]    ${info}

Get thông tin đơn hàng Posonline Tiki qua API
    [Arguments]      ${input_shop_tiki}       ${order_sn}
    ${get_identitykey_id}     Get tiki identitykey id thr API          ${input_shop_tiki}
    ${headers}     Create dictionary        kv-shop-id=${get_identitykey_id}      Authorization=123
    Create session       lolo       ${endpoint_tiki_pos_tool}      headers=${headers}   verify=False     timeout=${timeout}     max_retries=${max_retries}
    ${resp}     get request     lolo       /rest/integration/v2/orders/${order_sn}
    log    ${resp.request.body}
    log    ${resp.json()}
    log    ${resp.status_code}
    should be equal as strings     ${resp.status_code}      200
    ${get_created_at}    Get data from response json       ${resp.json()}       $..created_at
    set test variable      ${get_created_at}       ${get_created_at}
    ${get_available_confirm_sla}    Get data from response json    ${resp.json()}       $..available_confirm_sla
    set test variable      ${get_available_confirm_sla}     ${get_available_confirm_sla}
    ${get_ten_KH}                   Get data from response json     ${resp.json()}       $..full_name
    set test variable      ${get_ten_KH}       ${get_ten_KH}
    [Return]    ${resp}

Xác nhận đơn hàng tiki chưa xử lý trên posonline
    [Arguments]    ${order_id}     ${confirm}=true
    ${channel_id}     Get tiki channel id thr API    ${tiki_shop}
    Lấy thông tin cấu hình thiết lập    tiki    channel_id=${channel_id}
    ${identityKey}  set variable    ${response.json()['IdentityKey']}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}       catenate          {"orders":[{"ShopId":"${identityKey}","OrderId":"${order_id}","Confirmed":${confirm}}]}
    Create Session    api    ${endpoint_kvpos_oders}  verify=False    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Post Request    api    /orders/tiki/dropship/confirm   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Xác nhận danh sách đơn hàng dropship tiki trên posonline
    [Arguments]    ${list_order_id}     ${confirm}=true
    ${channel_id}     Get tiki channel id thr API    ${tiki_shop}
    Lấy thông tin cấu hình thiết lập    tiki    channel_id=${channel_id}
    ${identityKey}  set variable    ${response.json()['IdentityKey']}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${count}      get length    ${list_order_id}
    ${list_order_str}   catenate    ${EMPTY}
    FOR     ${i}    IN RANGE    ${count}
            ${list_order_str}   catenate    ${list_order_str}{"ShopId":"${identityKey}","OrderId":"${list_order_id[${i}]}","Confirmed":${confirm}},
    END
    ${list_order_str}    get substring   ${list_order_str}    0    -1
    log    ${list_order_str}
    ${data}       catenate          {"orders":[${list_order_str}]}
    Create Session    api    ${endpoint_kvpos_oders}  verify=False    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Post Request    api    /orders/tiki/dropship/confirm   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Xác nhận đơn hàng seller delivery tiki chưa xử lý trên posonline
    [Documentation]    item_enough    full: còn hàng  -  none: hết hàng
    [Arguments]    ${order_id}      ${item_enough}=full
    ${channel_id}     Get tiki channel id thr API    ${tiki_shop}
    Lấy thông tin cấu hình thiết lập    tiki    channel_id=${channel_id}
    ${identityKey}  set variable    ${response.json()['IdentityKey']}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}       catenate          {"orders":[{"ShopId":"${identityKey}","OrderId":"${order_id}","FulfillmentType":"seller_delivery","AvailableItemIds":[],"ItemEnough": "${item_enough}"}]}
    Create Session    api    ${endpoint_kvpos_oders}  verify=False    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Post Request    api    /orders/tiki/confirm   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Xác nhận danh sách đơn hàng seller delivery tiki chưa xử lý trên posonline
    [Documentation]    item_enough    full: còn hàng  -  none: hết hàng
    [Arguments]    ${list_order_id}     ${item_enough}=full
    ${channel_id}     Get tiki channel id thr API    ${tiki_shop}
    Lấy thông tin cấu hình thiết lập    tiki    channel_id=${channel_id}
    ${identityKey}  set variable    ${response.json()['IdentityKey']}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${count}      get length    ${list_order_id}
    ${list_order_str}   catenate    ${EMPTY}
    FOR     ${i}    IN RANGE    ${count}
            ${list_order_str}   catenate    ${list_order_str}{"ShopId":"${identityKey}","OrderId":"${list_order_id[${i}]}","FulfillmentType":"seller_delivery","AvailableItemIds":[],"ItemEnough": "${item_enough}"},
    END
    ${list_order_str}    get substring   ${list_order_str}    0    -1
    log    ${list_order_str}
    ${data}       catenate          {"orders":[${list_order_str}]}
    Create Session    api    ${endpoint_kvpos_oders}  verify=False    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Post Request    api    /orders/tiki/confirm   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Chuyển sang trạng thái đã sẵn sàng giao cho đơn hàng tiki
    [Arguments]    ${order_id}
    ${response}     Lấy đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    ${id}           Get data from response json    ${response.json()}    $..orders[?(@.OrderId=='${order_id}')]._id
    Log    ${id}
    ${data}       Catenate     {"OrderProcess":2}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    Create Session    api    ${endpoint_kvpos_oders}  verify=False    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Put Request    api    /orders/${id}   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

In phiếu giao cho đơn hàng tiki
    [Documentation]     tikiLabel:   Nhãn vận chuyển=shipping_stamp_url , Phiếu danh sách sản phẩm=shipping_label_url , cả 2=shipping_stamp_url,shipping_label_url
    ...                 platform:    Tiki=TikiOrder
    [Arguments]    ${order_id}    ${platform}   ${tikiLabels}=shipping_stamp_url,shipping_label_url
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${params}     Create Dictionary     orderIds=${order_id}    platform=${platform}    tikiLabels=${tikiLabels}
    Create Session    api    ${endpoint_kvpos_oders}  verify=False    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Get Request    api    /orders/airway-bills  params=${params}  headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Lấy danh sách đã liên kết hàng hóa Tiki
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}  accept=application/json
    ${path}     set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24top=50&%24skip=0&IsConnected=true
    Create Session    API      ${CHANNEL_API}     headers=${headers}    verify=True
    ${response}=      get Request    API    ${path}
    log         ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Lấy danh sách chưa liên kết hàng hóa Tiki
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}  accept=application/json
    ${path}     set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24top=50&%24skip=0&IsConnected=false
    Create Session    API      ${CHANNEL_API}     headers=${headers}    verify=True
    ${response}=      get Request    API    ${path}
    log         ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi
    [Arguments]     ${input_tiki}    ${ma_don_hang}
    ${path}    set variable     /omnichannel/getChannelOrderSyncError?channelIds=${channel_id}&top=20&skip=0&channelType=&orderCode=${ma_don_hang}&otherSearchTerm=&branchIds=&keySearchProduct=
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}       timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    # check kq
    should contain     ${resp1.text}     "Code":"DHTTS_${ma_don_hang}"
    [Return]     ${resp1}

Xóa đơn hàng lỗi ra khỏi Danh sách đơn đặt hàng lỗi
    [Arguments]    ${input_tiki}    ${ma_don_hang}
    ${resp}    Tìm kiếm đơn đặt hàng trên danh sách đồng bộ lỗi     ${input_tiki}      ${ma_don_hang}
    ${id_don_loi}    set variable     ${resp.json()['Data'][0]['Id']}
    # delete req
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}    timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Delete     lolo1    /order/errors/${id_don_loi}     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

Xóa hóa đơn ra khỏi Danh sách hóa đơn lỗi
    [Arguments]    ${input_tiki}    ${ma_don_hang}
    ${resp}    Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi     ${input_tiki}      ${ma_don_hang}
    ${id_don_loi}    set variable     ${resp.json()['Data'][0]['Id']}
    # delete req
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}        timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Delete     lolo1    /invoice/errors/${id_don_loi}     headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200

Tìm kiếm hóa đơn trên danh sách đồng bộ lỗi
    [Arguments]     ${input_tiki}    ${ma_don_hang}    #${ma_don_hang}    Chỉ chứa order_sn ví dụ: KOL1666840798443
    ${path}    set variable     /omnichannel/getChannelInvoiceSyncError?channelType=&skip=0&top=20&channelIds=${channel_id}&invoiceCode=${ma_don_hang}&otherSearchTerm=&branchIds=&keySearchProduct=
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json    retailer=${RETAILER_NAME}    Accept=*/*
    Create Session    lolo1    ${CHANNEL_API}       timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    Get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    # check kq
    should contain     ${resp1.text}     "Code":"DHTIKI_${ma_don_hang}"
    [Return]     ${resp1}