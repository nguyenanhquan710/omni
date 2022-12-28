*** Settings ***
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           ../../Common/Lib/authorize.py
Resource          api_dang_nhap.robot
Resource          api_man_hinh_tong_quan.robot
Resource          api_hang_hoa.robot
Resource          api_don_hang.robot
Resource          api_nha_cung_cap.robot
Resource          ../../Common/Lib/list_dictionary.robot

*** Variables ***

*** Keywords ***
Click Sẵn sàng giao cho đơn hàng Tiktok tại tab đã xử lý
    [Arguments]       ${ma_don_hang}
    ${body}    set variable     {"OrderProcess":2}
    ${resp}    Tìm kiếm đơn hàng theo tab     ${ma_don_hang}    processed
    ${id_don_hang}    set variable    ${resp.json()['_id']}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json
    Create Session    session1    ${endpoint_kvpos_oders}     headers=${headers}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    put request    session1    /orders/${id_don_hang}    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}

Click xác nhận đơn cho đơn hàng Tiktok tại tab chưa xử lý
    [Documentation]     Pick_up_type= 1: Hãng vận chuyển đến lấy hàng       Pick_up_type=2 tự amng hàng đến bưu cục
    [Arguments]     ${shop_name}    ${order_id}    ${pick_up_type}=1
    #prepare data
    ${resp}    Tìm kiếm đơn hàng theo tab    ${order_id}     unprocessed
    ${package_id}    set variable     ${resp.json()['PackageList'][0]['package_id']}
    ${body}    set variable     {"orders":[{"Items":[{"PackageId":"${package_id}","PickUpType":${pick_up_type}}],"OrderId":"${order_id}","ShopId":"${tiktok_api_shop_id}","ShopName":"${shop_name}"}]}

    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${endpoint_kvpos_oders}    headers=${headers}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /tiktok/orders/rts
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
#    should contain     ${response.text}     ${shop_name}


Call webhook tiktok
    [Arguments]      ${get_order_id}     ${input_tiktok}    ${order_status}=111
    ${timestamp}     get timestamp
    ${get_tiktok_identitykey_id}         set variable     ${tiktok_api_shop_id}
    #${headers}       create directory       Content-Type=application/json
    create session      lolo      ${endpoint_webhook_tool}         verify=True
    ${resp}=    post request      lolo     /api/webhooktiktok      data={"from": "auto", "type": 1, "shop_id": "${get_tiktok_identitykey_id}", "timestamp": ${timestamp}, "data": {"order_id": "${get_order_id}", "order_status": "${order_status}", "update_time":${timestamp}}}
    log    ${resp.status_code}
    Log    ${resp.request.body}
    should be equal as strings    ${resp.status_code}     200

Tạo order settlements cho đơn tiktok
    [Arguments]     ${order_id}    ${input_tiktok}     ${payment_fee}=100   ${platform_commission}=100    ${flat_fee}=100     ${sales_fee}=100    ${affiliate_commission}=100    ${vat}=100   ${shipping_fee_adjustment}=100  ${shipping_fee}=100    ${settlement_amount}=100
    ${body}    set variable     { "order_id" : "${order_id}", "settlement_list" : [ { "product_name" : "", "sett_status" : 4, "settlement_info" : { "affiliate_commission" : "${affiliate_commission}", "currency" : "VND", "payment_fee" : "${payment_fee}", "platform_commission" : "${platform_commission}", "flat_fee": "${flat_fee}", "sales_fee": "${sales_fee}", "platform_promotion" : "0", "refund" : "0", "settlement_amount" : "${settlement_amount}", "settlement_time" : 1651017600, "shipping_fee" : "${shipping_fee}", "shipping_fee_adjustment": "${shipping_fee_adjustment}", "shipping_fee_subsidy" : "0", "user_pay" : "0", "vat" : "${vat}" }, "sku_id" : "0", "sku_name" : "", "unique_key" : 333 } ] }
    ${get_tiktok_identitykey_id}         set variable     ${tiktok_api_shop_id}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearer}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}
    ${resp} =    post request    lolo    /mock/order/settlements     data=${body}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200

Cập nhật đơn đặt hàng tiktok qua API
    [Arguments]      ${input_tiktok}      ${ma_sp_kv}        ${order_id}     ${order_status}=112     ${payment_method}=CASH_ON_DELIVERY       ${sub_total}=1   ${platform_discount}=0   ${shipping_fee_seller_discount}=0
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${resp}     Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn      ${ma_sp_kv}
    ${product_name}     set variable    ${resp.json()['Data'][0]['ProductMappings'][0]['ProductKvFullName']}
    ${sku_name}     set variable    ${resp.json()['Data'][0]['ProductMappings'][0]['ProductChannelSku']}
    ${get_item_id}     set variable     ${resp.json()['Data'][0]['ProductMappings'][0]['ProductChannelId']}
    ${get_parent_item_id}     set variable     ${resp.json()['Data'][0]['ProductMappings'][0]['ParentProductChannelId']}
    ${get_map_id}     set variable      ${resp.json()['Data'][0]['ProductMappings'][0]['Id']}
    ${total_price}     set variable        ${resp.json()['Data'][0]['BasePrice']}
    ${data_item}    set variable     {"product_id": "${get_parent_item_id}", "product_name": "${product_name}", "quantity": 1, "seller_sku": "", "sku_display_status": 111, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/27c0818bb43940e5b4a07f0e90486714~tplv-o3syd03w52-origin-jpeg.jpeg?", "sku_name": "${sku_name}", "sku_original_price": ${total_price}, "sku_platform_discount": 0, "sku_sale_price": ${total_price}, "sku_seller_discount": 0, "sku_type": 3}], "order_line_list": [ { "order_line_id": "576515151586167461", "sku_id": "${get_item_id}" }
    ${data_str}     set variable     {"order_id": "${order_id}","order_status": ${order_status}, "buyer_message": "", "buyer_uid": "7494476762061441701", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}],"package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 0, "original_total_product_price": ${total_price}, "platform_discount": ${platform_discount}, "seller_discount": 0, "shipping_fee": 0, "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": ${shipping_fee_seller_discount}, "sub_total": ${total_price}, "taxes": 0, "total_amount": ${total_price} }, "payment_method": "${payment_method}", "receiver_address_updated": 0, "recipient_address": { "address_detail": "${dia_chi}", "address_line_list": [], "city": "${khu_vuc}", "district": "${phuong_xa}", "full_address": "${dia_chi}", "name": "${ten_kh}", "phone": "${dien_thoai}", "region": "VN", "region_code": "VN", "state": "${thanh_pho}", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "111", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         set variable     ${tiktok_api_shop_id}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearer}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=True
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200
    ${get_order_id}        Get data from response json     ${resp.json()}      $..order_id
    log to console      đã tạo đơn ${get_order_id}
    Return From Keyword    ${get_order_id}

Tạo đơn đặt hàng tiktok qua API
    [Arguments]      ${input_tiktok}      ${ma_sp_kv}        ${payment_method}=CASH_ON_DELIVERY  ${order_status}=111     ${sub_total}=1   ${platform_discount}=0   ${shipping_fee_seller_discount}=0
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${resp}     Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn      ${ma_sp_kv}
    ${product_name}     set variable    ${resp.json()['Data'][0]['ProductMappings'][0]['ProductKvFullName']}
    ${sku_name}     set variable    ${resp.json()['Data'][0]['ProductMappings'][0]['ProductChannelSku']}
    ${get_item_id}     set variable     ${resp.json()['Data'][0]['ProductMappings'][0]['ProductChannelId']}
    ${get_parent_item_id}     set variable     ${resp.json()['Data'][0]['ProductMappings'][0]['ParentProductChannelId']}
    ${get_map_id}     set variable      ${resp.json()['Data'][0]['ProductMappings'][0]['Id']}
    ${total_price}     set variable        ${resp.json()['Data'][0]['BasePrice']}
    ${data_item}    set variable     {"product_id": "${get_parent_item_id}", "product_name": "${product_name}", "quantity": 1, "seller_sku": "", "sku_display_status": 111, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/27c0818bb43940e5b4a07f0e90486714~tplv-o3syd03w52-origin-jpeg.jpeg?", "sku_name": "${sku_name}", "sku_original_price": ${total_price}, "sku_platform_discount": 0, "sku_sale_price": ${total_price}, "sku_seller_discount": 0, "sku_type": 3}], "order_line_list": [ { "order_line_id": "576515151586167461", "sku_id": "${get_item_id}" }
    ${data_str}     set variable     {"order_status": ${order_status}, "buyer_message": "", "buyer_uid": "7494476762061441701", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}],"package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 0, "original_total_product_price": ${total_price}, "platform_discount": ${platform_discount}, "seller_discount": 0, "shipping_fee": 0, "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": ${shipping_fee_seller_discount}, "sub_total": ${total_price}, "taxes": 0, "total_amount": ${total_price} }, "payment_method": "${payment_method}", "receiver_address_updated": 0, "recipient_address": { "address_detail": "${dia_chi}", "address_line_list": [], "city": "${khu_vuc}", "district": "${phuong_xa}", "full_address": "${dia_chi}", "name": "${ten_kh}", "phone": "${dien_thoai}", "region": "VN", "region_code": "VN", "state": "${thanh_pho}", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "111", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         set variable     ${tiktok_api_shop_id}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearer}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=True
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200
    ${get_order_id}        Get data from response json     ${resp.json()}      $..order_id
    log to console      đã tạo đơn ${get_order_id}
    Return From Keyword    ${get_order_id}

get Channel Id sàn Tiktok
    [Arguments]    ${shop_name}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request    session1    /fp/omnichannel/retailer-channels?includeChannelInActive=1
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}     ${shop_name}
    ${channel_id}    get regexp matches     ${response.text}     .ChannelId.:(\\d+),"RetailerId":\\d+,"Name":"${shop_name}"    1
    log    ${channel_id}[0]
    [Return]    ${channel_id}[0]

Mapping hàng hóa 1 -1 sàn Tiktok
    [Arguments]    ${shop_name}     ${sku_hh_san}    ${ma_hh_kv}
    ${channel_id}    get Channel Id sàn Tiktok     ${shop_name}
    ${pr_kv_id}    Get ID hàng hóa KV theo mã hàng hóa       ${ma_hh_kv}
    # lấy thông tin hh sàn
    ${resp}    Lấy thông tin hàng hóa trên sàn Tiktok chưa có liên kết với KV     ${tiktok_shop}     ${sku_hh_san}
    ${check}    run keyword and return status        log    ${resp.json()[0]['ParentItemId']}
    run keyword if    '${check}'=='False'    fail     Hàng hóa ${sku_hh_san} đã mapping với ${ma_hh_kv}
    ${parent_item_id}    set variable     ${resp.json()[0]['ParentItemId']}
    ${body}    set variable     {"ChannelId":${channel_id},"ProductKvId":${pr_kv_id},"OrderId":"","ProductChannelTrackKey":"${parent_item_id}","InvoiceId":""}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/omnichannel/mapping-kv-product    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    # check_kq
    ${resp}    Lấy thông tin hàng hóa KV có mapping với hàng hóa sàn      ${ma_hh_kv}
    should contain    ${resp.text}    "ProductChannelSku":"${sku_hh_san}"

Lấy thông tin hàng hóa trên sàn Tiktok chưa có liên kết với KV
    [Documentation]     Chú ý chỉ lấy được tên hàng hóa chưa có liên kết, nếu hàng hóa này có liên kết với hàng hóa KV rồi sẽ không tìm thấy hàng hóa
    [Arguments]     ${shop_name}    ${sku_hh_san}
    ${channel_id}    get Channel Id sàn Tiktok    ${shop_name}
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    Content-Type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    get request     session1    /fp/omnichannel/autocompletechannelproduct?channelId=${channel_id}&skip=0&term=${sku_hh_san}&top=20
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}