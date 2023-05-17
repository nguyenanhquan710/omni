*** Settings ***
Resource          api_access.robot
Resource          api_danhmuc_hanghoa.robot
Library           DateTime
Library           StringFormat
Library           String
Library           ../Common/Lib/authorize.py
Resource          ../Api/api_thietlap.robot

*** Variables ***
${endpoint_tiktok_get_product_detail}               /api/products/details
${endpoint_tiktok}                                  /tiktoks
${endpoint_product_tiktok}                          /omnichannel/getproductbychannelid?ChannelId={0}&BranchId={1}&channelType=5&ItemSku={2}
${endpoint_delete_mapping}                          /omnichannel/deleteProductMapping?kvuniqueparam=2020

*** Keywords ***
tạo đơn đặt hàng tiktok cho testcase đối soát
    [Arguments]     ${input_tiktok}    ${list_sku_san_pham}    ${payment_method}=CASH_ON_DELIVERY  ${order_status}=111     ${sub_total}=default   ${platform_discount}=0   ${shipping_fee_seller_discount}=0
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${length}       get length      ${list_sku_san_pham}
    ${data_item}        Create List
    FOR     ${index}    IN RANGE    ${length}
            ${resp}     api get thông tin hàng hóa trên sàn tiktok      ${input_tiktok}    ${list_sku_san_pham}[${index}]
            ${product_name}     set variable    ${resp.json()['Data'][0]['ItemName']}
            ${price}     set variable    ${resp.json()['Data'][0]['Price']}
            ${get_item_id}     set variable     ${resp.json()['Data'][0]['ItemId']}
            ${get_parent_item_id}     set variable     ${resp.json()['Data'][0]['ParentItemId']}
            ${get_map_id}     set variable     ${resp.json()['Data'][0]['Id']}
            append to list    ${data_item}    { "product_id": "${get_parent_item_id}", "product_name": "${product_name}", "quantity": 1, "seller_sku": "", "sku_display_status": ${order_status}, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/27c0818bb43940e5b4a07f0e90486714~tplv-o3syd03w52-origin-jpeg.jpeg?", "sku_name": "${list_sku_san_pham}[${index}]", "sku_original_price": ${price}, "sku_platform_discount": 0, "sku_sale_price": 1, "sku_seller_discount": 0, "sku_type": 3 }
    END
    log     ${data_item}
    ${sub_total}    set variable if    '${sub_total}'!='default'    ${sub_total}     ${price}
    ${data_item}    Convert List to String    ${data_item}
    ${data_str}     set variable     { "order_id": "", "order_status": ${order_status}, "buyer_message": "", "buyer_uid": "7494476762061441701", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}], "order_line_list": [ { "order_line_id": "576515151586167461", "sku_id": "1729428676191619870" } ], "package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 0, "original_total_product_price": 1, "platform_discount": 0, "seller_discount": 0, "shipping_fee": 0, "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": 0, "sub_total": ${sub_total}, "taxes": 0, "total_amount": ${price} }, "payment_method": "CASH_ON_DELIVERY", "receiver_address_updated": 0, "recipient_address": { "address_detail": "Địa chỉ 1", "address_line_list": [ "địa chỉ 2", "ee", "" ], "city": "${thanh_pho}", "district": "${khu_vuc}", "full_address": "${thanh_pho} - ${khu_vuc}", "name": "${ten_kh}", "phone": "${dien_thoai}", "region": "${phuong_xa}", "region_code": "VN", "state": "Ha Noi", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "TT1007500600", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=True
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200
    ${get_order_id}        Get data from response json     ${resp.json()}      $..order_id
    log to console      đã tạo đơn ${get_order_id}
    Return From Keyword    ${get_order_id}

Cập nhật đơn đặt hàng tiktok cho testcase đối soát  #order_status = 112
    [Documentation]      ${sub_total}= tiền KHách cần trả, giảm giá hóa đơn = Tổng tiền hàng trừ đi tiền khách cần trả =
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}       ${order_id}     ${order_status}=112     ${sub_total}=default
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${length}       get length      ${list_sku_san_pham}
    ${data_item}        Create List
    FOR     ${index}    IN RANGE    ${length}
            ${resp}     api get thông tin hàng hóa trên sàn tiktok      ${input_tiktok}    ${list_sku_san_pham}[${index}]
            ${ten_hh_san}     set variable    ${resp.json()['Data'][0]['ItemName']}
            ${get_item_id}     set variable     ${resp.json()['Data'][0]['ItemId']}
            ${get_parent_item_id}     set variable     ${resp.json()['Data'][0]['ParentItemId']}
            ${get_map_id}     set variable     ${resp.json()['Data'][0]['Id']}
            ${price}     set variable    ${resp.json()['Data'][0]['Price']}
            append to list    ${data_item}    {"product_id": "${get_parent_item_id}", "product_name": "${ten_hh_san}", "quantity": 1, "seller_sku": "", "sku_display_status": ${order_status}, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/27c0818bb43940e5b4a07f0e90486714~tplv-o3syd03w52-origin-jpeg.jpeg?", "sku_name": "${list_sku_san_pham}[${index}]", "sku_original_price": ${price}, "sku_platform_discount": 0, "sku_sale_price": ${price}, "sku_seller_discount": 0, "sku_type": 3}], "order_line_list": [ { "order_line_id": "576515151586167461", "sku_id": "${get_item_id}" }
    END
    log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${sub_total}    set variable if    '${sub_total}'!='default'    ${sub_total}     ${price}
    ${data_str}     set variable     {"order_id": "${order_id}","order_status": ${order_status}, "buyer_message": "", "buyer_uid": "7494476762061441701", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}],"package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 0, "original_total_product_price": ${price}, "platform_discount": 0, "seller_discount": 0, "shipping_fee": 0, "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": 0, "sub_total": ${sub_total}, "taxes": 0, "total_amount": ${price}}, "payment_method": "CASH_ON_DELIVERY", "receiver_address_updated": 0, "recipient_address": { "address_detail": "${dia_chi}", "address_line_list": [], "city": "${khu_vuc}", "district": "${phuong_xa}", "full_address": "${dia_chi}", "name": "${ten_kh}", "phone": "${dien_thoai}", "region": "VN", "region_code": "VN", "state": "${thanh_pho}", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "111", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=True
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200

Xóa mapping hàng hóa trên sàn tiktok qua danh mục hàng hóa
    [Documentation]     Key này không tắt tự động mapping hh khi trùng SKU => nếu bật tính năng này thì keyword này sẽ fail
    [Arguments]       ${ma_hh_KV}    ${item_id}=no    ${check_msg}=no
    #/omnichannel/mappingproducts
    ${kv_pr_id}    get product id     ${ma_hh_KV}
    ${body}    set variable     {"take":20,"skip":0,"page":1,"pageSize":20,"productIds":[${kv_pr_id}],"skip":0,"top":20}
    ${path}    set variable     /omnichannel/mappingproducts
    ${headers}    create dictionary      Authorization=${bearertoken}    Content-Type=application/json;    retailer=${RETAILER_NAME}    accept=application/json,text/plain,*/*
    create session    ss1     ${CHANNEL_API}    headers=${headers}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}    Post request     ss1     ${path}    data=${body}
    log     ${resp.text}
    Log    ${resp.request.body}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    # lấy ProductMappings ID
    ${Id_pr_mapping_1}    set variable     ${resp.json()['Data'][0]['ProductMappings'][0]['Id']}
    ${Id_pr_mapping_2}    run keyword if     '${item_id}'!='no'    get value from json      ${resp.json()}    $..Data..ProductMappings[?(@.ProductChannelId=='${item_id}')].Id
    ${Id_pr_mapping}    set variable if     '${item_id}'!='no'      ${Id_pr_mapping_2}[0]    ${Id_pr_mapping_1}
    ${headers}=    Create Dictionary    branchid=${BRANCH_ID}       retailer=${RETAILER_NAME}     Authorization=${bearertoken}     accept=application/json,text/plain,*/*
    ${body}    set variable     {"ProductMappingId":"${Id_pr_mapping}"}
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Delete Request    lolo     //omnichannel/deleteProductMappingById?ProductMappingId=${Id_pr_mapping}       headers=${headers}    data=${body}
    Log    ${resp.request.body}
    Log    ${resp.text}
    log    ${resp.status_code}
    run keyword if    '${check_msg}'=='no'    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]     ${resp}

Kiểm tra đồng bộ Tồn trên Tiktok bằng parent item id
    [Arguments]    ${tiktok_shop}     ${sl_ton_list}     @{parent_item_id}
    ${fail_retry}   evaluate    ${retry}-1
    FOR    ${item}    IN     @{parent_item_id}
        FOR    ${i}    IN RANGE     ${retry}
            ${timestamp}     get timestamp
            ${path}          Catenate    ${endpoint_tiktok_get_product_detail}?app_key=${tiktok_app_key}&product_id=${item}&shop_id=${tiktok_api_shop_id}&timestamp=${timestamp}
            ${sign}          Get Signature Tiktok    ${path}    ${tiktok_app_secret}
            ${path}          Catenate    ${path}&sign=${sign}&access_token=${tiktok_bearer_token}
            Create Session   API    ${tiktok_host}   verify=True   timeout=${timeout}     max_retries=${max_retries}
            ${response}=     Get Request    API   ${path}
            Log    ${response.text}
            ${ton_tiktok}    Get data from response json   ${response.json()}     $..available_stock
            log     ${ton_tiktok}
            ${check}    run keyword and return status    list should contain value    ${sl_ton_list}     ${ton_tiktok}
            run keyword if    '${check}'=='False'    sleep       ${retry_interval}
            exit for loop if     ${check}
            run keyword if     '${i}'=='${fail_retry}'    fail    chưa đồng bộ tồn "${sl_ton_list} not contain  ${ton_tiktok}
        END
    END

Kiểm tra đồng bộ Tồn trên Tiktok khi tắt phân bổ tồn
    [Arguments]    ${tiktok_shop}     ${sl_ton}     @{parent_item_id}
    ${fail_retry}   evaluate    ${retry}-1
    FOR    ${item}    IN     @{parent_item_id}
        FOR    ${i}    IN RANGE     ${retry}
            ${timestamp}     get timestamp
            ${path}          Catenate    ${endpoint_tiktok_get_product_detail}?app_key=${tiktok_app_key}&product_id=${item}&shop_id=${tiktok_api_shop_id}&timestamp=${timestamp}
            ${sign}          Get Signature Tiktok    ${path}    ${tiktok_app_secret}
            ${path}          Catenate    ${path}&sign=${sign}&access_token=${tiktok_bearer_token}
            Create Session   API    ${tiktok_host}   verify=True   timeout=${timeout}     max_retries=${max_retries}
            ${response}=     Get Request    API   ${path}
            Log    ${response.text}
            ${ton_tiktok}    Get data from response json   ${response.json()}     $..available_stock
            log     ${ton_tiktok}
            ${check}    run keyword and return status    should be equal as strings    ${sl_ton}     ${ton_tiktok}
            run keyword if    '${check}'=='False'    sleep       ${retry_interval}
            exit for loop if     ${check}
            run keyword if     '${i}'=='${fail_retry}'    fail    chưa đồng bộ tồn "${sl_ton} not contain  ${ton_tiktok}
        END
    END

Thêm liên kết hàng hóa lên sàn Tiktok tại tab liên kết kênh bán
    [Arguments]    ${sku_hh_san}    ${ma_hh_kv}
    #autocompletechannelproduct
    ${resp}    Lấy thông tin sản phẩm trên sàn qua liên kết kênh bán     ${sku_hh_san}
    ${id}    set variable    ${resp.json()[0]['Id']}
    ${ItemId}    set variable    ${resp.json()[0]['ItemId']}
    ${ParentItemId}    set variable    ${resp.json()[0]['ParentItemId']}
    ${ItemName}    set variable    ${resp.json()[0]['ItemName']}
    ${RetailerId}    set variable    ${resp.json()[0]['RetailerId']}
    ${ChannelId}    set variable    ${resp.json()[0]['ChannelId']}
    ${kv_pr_id}    get product id     ${ma_hh_kv}
    ${kv_pr_name}    get product name and price frm api    ${sku_hh_san}
    #addproductmapping
    ${body}    set variable    {"ProductMapping":{"Id":"${id}","ProductKvId":${kv_pr_id},"ProductKvSku":"${ma_hh_kv}","ProductKvFullName":"${kv_pr_name}[0]","RetailerId":${RetailerId},"RetailerCode":"${RETAILER_NAME}","ProductChannelId":"${ItemId}","ParentProductChannelId":"${ParentItemId}","ProductChannelSku":"${sku_hh_san}","ChannelId":${ChannelId},"ProductChannelName":"${ItemName}","ProductChannelType":2}}
    ${path}    set variable     /omnichannel/addproductmapping
    ${headers}    create dictionary      Authorization=${bearertoken}    Content-Type=application/json;    retailer=${RETAILER_NAME}     accept=application/json, text/plain, */*
    create session    ss1     ${CHANNEL_API}    headers=${headers}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}    Post request     ss1     ${path}    data=${body}
    log    ${resp.text}
    Log    ${resp.request.body}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Kiểm tra đồng bộ Tồn trên Tiktok với liên kết 1 vs N khi mapping trùng SKU
    [Arguments]      ${tiktok_shop}    ${ma_sku_hh_san}    ${sl_ton}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}    ${ma_sku_hh_san}
    @{item_id}    get value from json     ${resp.json()}    $.Data..ParentItemId
    ${fail_retry}   evaluate    ${retry}-1
    FOR    ${item}    IN     @{item_id}
        FOR    ${i}    IN RANGE     ${retry}
            ${timestamp}     get timestamp
            ${path}          Catenate    ${endpoint_tiktok_get_product_detail}?app_key=${tiktok_app_key}&product_id=${item}&shop_id=${tiktok_api_shop_id}&timestamp=${timestamp}
            ${sign}          Get Signature Tiktok    ${path}    ${tiktok_app_secret}
            ${path}          Catenate    ${path}&sign=${sign}&access_token=${tiktok_bearer_token}
            Create Session   API    ${tiktok_host}   verify=True   timeout=${timeout}     max_retries=${max_retries}
            ${response}=     Get Request    API   ${path}
            Log    ${response.text}
            ${ton_tiktok}    Get data from response json   ${response.json()}     $..available_stock
            log     ${ton_tiktok}
            ${check}    run keyword and return status     list should contain value    ${sl_ton}     ${ton_tiktok}
            run keyword if    '${check}'=='False'    sleep       ${retry_interval}
            exit for loop if     ${check}
            run keyword if     '${i}'=='${fail_retry}'    fail    chưa đồng bộ tồn "${sl_ton} not contain  ${ton_tiktok}
        END
    END

Xóa mapping hàng hóa trên sàn tiktok
    [Documentation]     CHÚ Ý SAU kyeword này sẽ tắt tự động mapping hh, vì không tắt mapping hh không xóa được mapping hh nếu trừng SKU
    ...    để xóa mapping 1-n nên truyền item id của sp thêm vào arguments vì đối với sp trùng sku trên sàn rất khó để xóa đúng sp cần xóa liên kết
    [Arguments]     ${input_tiktok}     ${ma_Sku_sp_san}    ${item_id}=no    ${auto_mapping_pr}=no
    run keyword if      '${auto_mapping_pr}'=='no'    Lấy thông tin cấu hình thiết lập                                tiktok
    run keyword if      '${auto_mapping_pr}'=='no'    Tùy chỉnh đồng bộ mapping hàng hóa                              tiktok              auto_mapping_product=${False}
    ${get_channel_id}   Get tiktok channel id thr API                     ${input_tiktok}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok             ${input_tiktok}      ${ma_Sku_sp_san}    #thay bằng tên HH nếu mapping trùng sku 1- n
    ${get_product_kv_id}    get value from json     ${resp.json()}    $.Data..KvProductId
    ${get_item_id_1}    get value from json     ${resp.json()}    $.Data..ItemId
    ${get_item_id}    set variable if     '${item_id}'!='no'     ${item_id}     ${get_item_id_1}[0]
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_kv_id}[0],"ChannelProductId":"${get_item_id}"}
    Log    ${data_str}
    ${headers}=    Create Dictionary    branchid=${BRANCH_ID}       retailer=${RETAILER_NAME}     Authorization=${bearertoken}    Content-Type=application/json;    accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo     /omnichannel/deleteProductMapping   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    run keyword if      '${auto_mapping_pr}'=='no'    Should Be Equal As Strings    ${resp.status_code}    200
    ${resp_2}    API GET thông tin hàng hóa trên sàn tiktok             ${input_tiktok}      ${ma_Sku_sp_san}
    run keyword if     '${auto_mapping_pr}'=='no'     should contain     ${resp_2.text}    KvProductSku":""
    return from keyword      ${resp}

Get tiktok channel id thr API
    [Arguments]     ${input_tiktok}
    ${get_resp}     Get Request and return body                   ${endpoint_tiktok}    URL=${CHANNEL_API}
    ${jsonpath_tiktok_id}    Catenate                             $..Data[?(@.Name=='${input_tiktok}')].Id
    ${get_tiktok_channel_id}    Get data from response json       ${get_resp}   ${jsonpath_tiktok_id}
    Return From Keyword                                           ${get_tiktok_channel_id}

Get tiktok identitykey id thr API
   [Arguments]     ${input_tiktok}
   ${get_resp}     Get Request and return body                     ${endpoint_tiktok}       URL=${CHANNEL_API}
   ${jsonpath_identityke_id}    Catenate                           $..Data[?(@.Name=='${input_tiktok}')].IdentityKey
   ${get_tiktok_identitykey_id}    Get data from response json     ${get_resp}   ${jsonpath_identityke_id}
   return from keyword                                             ${get_tiktok_identitykey_id}

Get item sku tiktok by kv product sku
    [Arguments]     ${input_tiktok}     ${input_ma_hh}
    ${get_channel_id}       Get tiktok channel id thr API          ${input_tiktok}
    ${endpoint_product_tiktok}      StringFormat.Format String     ${endpoint_product_tiktok}    ${get_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body                      ${endpoint_product_tiktok}    URL=${CHANNEL_API}
    ${get_item_sku}      Get data from response json               ${get_resp}    $..Data[?(@.KvProductSku=='${input_ma_hh}')].ItemSku
    Return From Keyword                                            ${get_item_sku}

Delete product mapping Tiktok thr API
   [Arguments]     ${input_tiktok}     ${ma_Sku_sp_san}   ${ma_sp_KV}
    ${get_item_id}     ${get_map_id}       Get map id, item id in Tiktok by product code thr API     ${input_tiktok}    ${ma_Sku_sp_san}
    ${get_channel_id}   Get tiktok channel id thr API                     ${input_tiktok}
    ${get_product_id}   Get product id thr API                            ${ma_sp_KV}
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_id},"ChannelProductId":"${get_item_id}"}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}      Content-Type=application/json;    accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}       verify=True
    ${resp}=    Post Request    lolo    ${endpoint_delete_mapping}        data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Xóa mapping hàng hóa theo Itemid Tiktok thr API
   [Arguments]     ${input_tiktok}    ${Item_id_sp_san}     #${ma_hh_kv}
    ${get_channel_id}   Get tiktok channel id thr API                     ${input_tiktok}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok             ${input_tiktok}      ${Item_id_sp_san}
    ${get_kvproductid}    get value from json    ${resp.json()}    $.Data..KvProductId
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_kvproductid}[0],"ChannelProductId":${Item_id_sp_san}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}      Content-Type=application/json;    accept=application/json
    Create Session    lolo    ${CHANNEL_API}    cookies=${resp.cookies}       verify=False
    ${resp}=    Post Request    lolo    ${endpoint_delete_mapping}        data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Get map id, item id in Tiktok by product code thr API
    [Arguments]     ${input_tiktok}    ${input_product}       #${input_product}= mã sp sàn
    ${get_channel_id}   Get tiktok channel id thr API              ${input_tiktok}
    ${endpoint_product_tiktok}      StringFormat.Format String     ${endpoint_product_tiktok}    ${get_channel_id}    ${BRANCH_ID}  ${input_product}
    ${get_resp}   Get Request and return body                      ${endpoint_product_tiktok}    URL=${CHANNEL_API}
    ${get_item_id}     Get data from response json                ${get_resp}     $..Data[?(@.ItemSku=='${input_product}')].ItemId
    ${get_map_id}      Get data from response json                ${get_resp}    $..Data[?(@.ItemSku=='${input_product}')].Id
    Return From Keyword                                           ${get_item_id}     ${get_map_id}

Get ParentItemId in Tiktok by product code thr API           #${input_product}= mã sp sàn
    [Arguments]     ${input_tiktok}    ${input_product}
    ${get_channel_id}   Get tiktok channel id thr API              ${input_tiktok}
    ${endpoint_product_tiktok}      StringFormat.Format String     ${endpoint_product_tiktok}    ${get_channel_id}    ${BRANCH_ID}    ${input_product}
    ${get_resp}   Get Request and return body                      ${endpoint_product_tiktok}    URL=${CHANNEL_API}
    ${get_parent_item_id}      Get data from response json                ${get_resp}     $..Data[?(@.ItemSku=='${input_product}')].ParentItemId
    Return From Keyword                                            ${get_parent_item_id}

API GET thông tin hàng hóa trên sàn tiktok
    [Arguments]        ${input_tiktok}    ${item_sku}=no
    ${get_channel_id}    Get tiktok channel id thr API              ${input_tiktok}
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}  accept=application/json
    ${path1}        catenate    /omnichannel/getproductbychannelid?ChannelId=${get_channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24skip=0
    ${path2}        catenate    /omnichannel/getproductbychannelid?ChannelId=${get_channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24top=10&%24skip=0&ItemSku=${item_sku}
    ${path}    set variable if     '${item_sku}[0]'=='no'    ${path1}    ${path2}
    Create Session    API      ${CHANNEL_API}     headers=${headers}    verify=True
    ${response}=      get Request    API      ${path}
    log         ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok
    [Documentation]    ADD mapping hàng hóa tại danh sách hàng liên kết
    [Arguments]         ${input_tiktok}     ${ma_Sku_sp_san}     ${ma_hh_KV}     ${ItemId_1}=no
    ${get_channel_id}   Get tiktok channel id thr API                     ${input_tiktok}
    ${response}         API GET thông tin hàng hóa trên sàn tiktok        ${input_tiktok}     ${ma_Sku_sp_san}
    ${ten_sp_tren_san}    get value from json      ${response.json()}    $..Data[?(@.ItemSku=='${ma_Sku_sp_san}')].ItemName
    ${get_map_id}    set variable    ${response.json()['Data'][0]['Id']}
    ${ItemId}       get value from json            ${response.json()}    $..Data[?(@.ItemSku=='${ma_Sku_sp_san}')].ItemId
    ${ten_sp_tren_san}    set variable             ${ten_sp_tren_san}[0]
    ${ItemId_2}      set variable if     ${ItemId}    ${ItemId}[0]     0
    run keyword if       '${ItemId_2}'=='0'    Fail    Hàng hóa trên sàn có '${ma_Sku_sp_san}' không tồn tại
    ${ItemId}     set variable if     '${ItemId_1}'!='no'    ${ItemId_1}    ${ItemId_2}
    ${ParentItemId}       get value from json      ${response.json()}    $..Data[?(@.ItemId=='${ItemId}')].ParentItemId
    ${ParentItemId}       set variable             ${ParentItemId}[0]
    ${retailerID}   get retailerid
    ${kv_pr_id}     get product id     ${ma_hh_KV}
    ${ten_hh_kv}    ${none}    get product name and price frm api     ${ma_hh_KV}
    ${body}    catenate    {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https://seller-vn.tiktok.com/product/edit/${ParentItemId}","Id":"${get_map_id}","ItemId":"${ItemId}","ItemName":"${ten_sp_tren_san}","ItemSku":"${ma_Sku_sp_san}","ParentItemId":"${ParentItemId}","ChannelType":2,"Type":1,"RetailerId":${retailerID},"RetailerCode":"${RETAILER_NAME}","BranchId":${branch_id},"ChannelId":${get_channel_id},"IsConnected":false,"KvProductId":${kv_pr_id},"KvProductSku":"${ma_hh_KV}","ErrorMessage":"","Status":"UNLIST","isSearch":true,"productSearchParam":"${ma_hh_KV}","KvProductFullName":"${ten_hh_kv}"}}
    log        ${body}
    ${headers}   create dictionary    Retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     branchid=${BRANCH_ID}    accept=application/json
    create session    session1    ${CHANNEL_API}    headers=${headers}    verify=True
    ${response}        post request      session1     /omnichannel/addproductandmapping    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

API Mapping hàng hóa trên sàn không có SKU với sản phẩm KV sàn tiktok
    [Documentation]    ADD mapping hàng hóa tại danh sách hàng liên kết
    [Arguments]         ${input_tiktok}      ${Item_id_sp_san}    ${ma_hh_KV}
    ${get_channel_id}   Get tiktok channel id thr API                     ${input_tiktok}
    ${response}         API GET thông tin hàng hóa trên sàn tiktok        ${input_tiktok}     ${Item_id_sp_san}
    Log    ${response.text}
    ${ten_sp_tren_san}    get value from json      ${response.json()}    $.Data..ItemName
    ${ItemId}       get value from json            ${response.json()}    $.Data..ItemId
    ${ten_sp_tren_san}    set variable             ${ten_sp_tren_san}[0]
    ${ItemId_2}      set variable if     ${ItemId}    ${ItemId}[0]     0
    ${ParentItemId}       get value from json      ${response.json()}    $.Data..ParentItemId
    ${ParentItemId}       set variable             ${ParentItemId}[0]
    ${retailerID}   get retailerid
    ${kv_pr_id}     get product id     ${ma_hh_KV}
    ${ten_hh_kv}    ${none}    get product name and price frm api     ${ma_hh_KV}
    ${body}    catenate    {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https://seller-vn.tiktok.com/product/edit/${ParentItemId}","ItemId":"${ItemId_2}","ItemName":"${ten_sp_tren_san}","ParentItemId":"${ParentItemId}","ChannelType":2,"Type":1,"RetailerId":${retailerID},"RetailerCode":"${RETAILER_NAME}","BranchId":${branch_id},"ChannelId":${get_channel_id},"IsConnected":false,"KvProductId":${kv_pr_id},"KvProductSku":"${ma_hh_KV}","ErrorMessage":"","Status":"UNLIST","isSearch":true,"productSearchParam":"${ma_hh_KV}","KvProductFullName":"${ten_hh_kv}"}}
    log        ${body}
    ${headers}   create dictionary    Retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     branchid=${BRANCH_ID}    accept=application/json
    create session    session1    ${CHANNEL_API}    headers=${headers}    verify=False
    ${response}        post request      session1     /omnichannel/addproductandmapping    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Get item information via tiktok api
    [Arguments]      ${input_tiktok}     ${input_product}
    ${timestamp}     Get Timestamp
    ${tiktok_shop_id}        Get tiktok identitykey id thr API        ${input_tiktok}
    ${get_parent_item_id}    Get ParentItemId in Tiktok by product code thr API       ${input_tiktok}     ${input_product}
    ${path}          Catenate    ${endpoint_tiktok_get_product_detail}?app_key=${tiktok_app_key}&product_id=${get_parent_item_id}&shop_id=${tiktok_shop_id}&timestamp=${timestamp}
    ${sign}          Get Signature Tiktok    ${path}    ${tiktok_app_secret}
    ${path}          Catenate    ${path}&sign=${sign}&access_token=${tiktok_bearer_token}
    Create Session   API    ${tiktok_host}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Get Request    API   ${path}
    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Get item information by item id via tiktok api
    [Arguments]      ${input_tiktok}     ${item_id}
    ${timestamp}     Get Timestamp
    ${tiktok_shop_id}        Get tiktok identitykey id thr API        ${input_tiktok}
    ${path}          Catenate    ${endpoint_tiktok_get_product_detail}?app_key=${tiktok_app_key}&product_id=${item_id}&shop_id=${tiktok_shop_id}&timestamp=${timestamp}
    ${sign}          Get Signature Tiktok    ${path}    ${tiktok_app_secret}
    ${path}          Catenate    ${path}&sign=${sign}&access_token=${tiktok_bearer_token}
    Create Session   API    ${tiktok_host}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Get Request    API   ${path}
    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Xóa hàng hóa tiktok
    [Arguments]     ${input_tiktok}     @{item_id}
    ${timestamp}     Get Timestamp
    ${tiktok_shop_id}        Get tiktok identitykey id thr API        ${input_tiktok}
    ${path}          Catenate    /api/products?app_key=${tiktok_app_key}&shop_id=${tiktok_shop_id}&timestamp=${timestamp}
    ${sign}          Get Signature Tiktok    ${path}    ${tiktok_app_secret}
    ${path}          Catenate    ${path}&sign=${sign}&access_token=${tiktok_bearer_token}
    ${headers}       Create Dictionary    content-type=application/json
    Create Session   API    ${tiktok_host}   verify=True  headers=${headers}  timeout=${timeout}     max_retries=${max_retries}
    ${body}          set variable    {"product_ids":${item_id}}
    ${body}          replace string    ${body}    '     "
    log    ${body}
    ${response}=     Delete Request    API   ${path}   data=${body}
    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200

Get product name in Tiktok by product code thr API
    [Arguments]    ${input_tiktok}     ${input_product}     #${input_product}= mã sp sàn
    ${response}     Get item information via tiktok api     ${input_tiktok}     ${input_product}
    ${product_name}     get value from json     ${response.json()}    $..product_name
    ${product_name}     set variable    ${product_name}[0]
    [Return]    ${product_name}

Tạo đơn đặt hàng tiktok qua API    #order_status = 111
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}   ${payment_method}=CASH_ON_DELIVERY  ${order_status}=111     ${sub_total}=1   ${platform_discount}=0   ${shipping_fee_seller_discount}=0
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${length}       get length      ${list_sku_san_pham}
    ${data_item}        Create List
    FOR     ${index}    IN RANGE    ${length}
            ${resp}     api get thông tin hàng hóa trên sàn tiktok      ${input_tiktok}    ${list_sku_san_pham}[${index}]
            ${product_name}     set variable    ${resp.json()['Data'][0]['ItemName']}
            ${get_item_id}     set variable     ${resp.json()['Data'][0]['ItemId']}
            ${get_parent_item_id}     set variable     ${resp.json()['Data'][0]['ParentItemId']}
            ${get_map_id}     set variable     ${resp.json()['Data'][0]['Id']}
            append to list    ${data_item}    {"product_id": "${get_parent_item_id}", "product_name": "${product_name}", "quantity": 1, "seller_sku": "", "sku_display_status": 111, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/27c0818bb43940e5b4a07f0e90486714~tplv-o3syd03w52-origin-jpeg.jpeg?", "sku_name": "${list_sku_san_pham[${index}]}", "sku_original_price": 10000, "sku_platform_discount": 0, "sku_sale_price": 10000, "sku_seller_discount": 0, "sku_type": 3}], "order_line_list": [ { "order_line_id": "576515151586167461", "sku_id": "${get_item_id}" }
    END
    log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${data_str}     set variable     {"order_status": ${order_status}, "buyer_message": "", "buyer_uid": "${rand_num}", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}],"package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 0, "original_total_product_price": 100000, "platform_discount": ${platform_discount}, "seller_discount": 0, "shipping_fee": 0, "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": ${shipping_fee_seller_discount}, "sub_total": ${sub_total}, "taxes": 0, "total_amount": 100000 }, "payment_method": "${payment_method}", "receiver_address_updated": 0, "recipient_address": { "address_detail": "${dia_chi}", "address_line_list": [], "city": "${khu_vuc}", "district": "${phuong_xa}", "full_address": "${dia_chi}", "name": "${ten_kh}", "phone": "${dien_thoai}", "region": "VN", "region_code": "VN", "state": "${thanh_pho}", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "111", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=True
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200
    ${get_order_id}        Get data from response json     ${resp.json()}      $..order_id
    log to console      đã tạo đơn ${get_order_id}
    Return From Keyword    ${get_order_id}

Tạo đơn đặt hàng tiktok với thông tin khách hàng
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}    ${ten_kh}   ${dia_chi}   ${thanh_pho}   ${khu_vuc}   ${phuong_xa}  ${dien_thoai}   ${buyer_uid}   ${payment_method}=CASH_ON_DELIVERY  ${order_status}=111     ${sub_total}=1   ${platform_discount}=0   ${shipping_fee_seller_discount}=0
    ${length}       get length      ${list_sku_san_pham}
    ${data_item}        Create List
    FOR     ${index}    IN RANGE    ${length}
            ${resp}     api get thông tin hàng hóa trên sàn tiktok      ${input_tiktok}    ${list_sku_san_pham}[${index}]
            ${product_name}     set variable    ${resp.json()['Data'][0]['ItemName']}
            ${get_item_id}     set variable     ${resp.json()['Data'][0]['ItemId']}
            ${get_parent_item_id}     set variable     ${resp.json()['Data'][0]['ParentItemId']}
            ${get_map_id}     set variable     ${resp.json()['Data'][0]['Id']}
            append to list    ${data_item}    {"product_id": "${get_parent_item_id}", "product_name": "${product_name}", "quantity": 1, "seller_sku": "", "sku_display_status": 111, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/27c0818bb43940e5b4a07f0e90486714~tplv-o3syd03w52-origin-jpeg.jpeg?", "sku_name": "${list_sku_san_pham[${index}]}", "sku_original_price": 10000, "sku_platform_discount": 0, "sku_sale_price": 10000, "sku_seller_discount": 0, "sku_type": 3}], "order_line_list": [ { "order_line_id": "576515151586167461", "sku_id": "${get_item_id}" }
    END
    log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${data_str}     set variable     {"order_status": ${order_status}, "buyer_message": "", "buyer_uid": "${buyer_uid}", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}],"package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 0, "original_total_product_price": 100000, "platform_discount": ${platform_discount}, "seller_discount": 0, "shipping_fee": 0, "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": ${shipping_fee_seller_discount}, "sub_total": ${sub_total}, "taxes": 0, "total_amount": 100000 }, "payment_method": "${payment_method}", "receiver_address_updated": 0, "recipient_address": { "address_detail": "${dia_chi}", "address_line_list": [], "city": "${khu_vuc}", "district": "${phuong_xa}", "full_address": "${dia_chi}", "name": "${ten_kh}", "phone": "${dien_thoai}", "region": "VN", "region_code": "VN", "state": "${thanh_pho}", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "111", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=True
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200
    ${get_order_id}        Get data from response json     ${resp.json()}      $..order_id
    log to console      đã tạo đơn ${get_order_id}
    Return From Keyword    ${get_order_id}

Tạo đơn đặt hàng tiktok qua API_1   #order_status = 111
    [Arguments]    ${list_sku_sp_san}    ${input_tiktok}    ${order_status}=111      ${sub_total}=100000     ${shipping_fee}=1000    ${payment_method}=CASH_ON_DELIVERY
    ${random_string}    generate random string    10
    ${random_no}        generate random string    10    [NUMBERS]
    ${dia_chi}          catenate        AUTO_ADDRESS_ ${random_string}
    ${city}             catenate        AUTO_City_ ${random_string}
    ${district}         catenate        AUTO_district_ ${random_string}
    ${name}             catenate        AUTO_name_ ${random_string}
    ${tracking_number}  catenate         ${random_no}
    ${phone_number}     catenate         ${random_no}
    ${length}           get length    ${list_sku_sp_san}
    ${data_item}        Create List
    FOR     ${index}    IN RANGE    ${length}
            ${resp}     api get thông tin hàng hóa trên sàn tiktok      ${input_tiktok}   ${list_sku_sp_san}[${index}]
            log    ${resp.text}
            ${product_name}     set variable    ${resp.json()['Data'][0]['ItemName']}
            ${get_item_id}     set variable     ${resp.json()['Data'][0]['ItemId']}
            ${seller_SKU}      set variable     ${resp.json()['Data'][0]['ItemSku']}
            ${item_image}      set variable     ${resp.json()['Data'][0]['ItemImages']}
            ${get_parent_item_id}     set variable     ${resp.json()['Data'][0]['ParentItemId']}
            ${get_map_id}     set variable     ${resp.json()['Data'][0]['Id']}
            append to list    ${data_item}    {"product_id": "${get_parent_item_id}", "product_name": "${product_name}", "quantity": 1, "seller_sku": "${seller_SKU}", "sku_display_status": 111, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "${item_image}", "sku_name": "${list_sku_sp_san[${index}]}", "sku_original_price": 10000, "sku_platform_discount": 0, "sku_sale_price": 10000, "sku_seller_discount": 0, "sku_type": 3}
    END
    log     ${data_item}
    ${data_item}    set variable    ${data_item}[0]
    log     ${data_item}
    ${data_str}     set variable     {"order_id": "","order_status": ${order_status}, "buyer_message": "", "buyer_uid": "7494476762061441701", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}],"order_line_list":[{"order_line_id": "576515151586167461", "sku_id": "${get_item_id}"}],"package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 2315720, "original_total_product_price": 100000, "platform_discount": 0, "seller_discount": 0, "shipping_fee": "${shipping_fee}", "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": 2315720, "sub_total": ${sub_total}, "taxes": 0, "total_amount": 100000 }, "payment_method": "${payment_method}", "receiver_address_updated": 0, "recipient_address": { "address_detail": "${dia_chi}", "address_line_list": [], "city": "${city}", "district": "${district}", "full_address": "${dia_chi}", "name": "${name}", "phone": "${phone_number}", "region": "VN", "region_code": "VN", "state": "${city}", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "${tracking_number}", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}   Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=False
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=False
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200
    ${get_order_id}        Get data from response json     ${resp.json()}      $..order_id
    log to console      đã tạo đơn ${get_order_id}
    Return From Keyword    ${get_order_id}

Tạo đơn đặt hàng tiktok chỉ có itemid
    [Arguments]    ${parent_id}   ${input_tiktok}    ${order_status}=111      ${sub_total}=100000     ${shipping_fee}=1000    ${payment_method}=CASH_ON_DELIVERY
    ${random_string}    generate random string    10
    ${random_no}        generate random string    10    [NUMBERS]
    ${dia_chi}          catenate        AUTO_ADDRESS_ ${random_string}
    ${city}             catenate        AUTO_City_ ${random_string}
    ${district}         catenate        AUTO_district_ ${random_string}
    ${name}             catenate        AUTO_name_ ${random_string}
    ${tracking_number}  catenate         ${random_no}
    ${phone_number}     catenate         ${random_no}
    ${length}           get length       ${parent_id}
    ${data_item}        Create List
    FOR     ${index}    IN RANGE    ${length}
            ${resp}     api get thông tin hàng hóa trên sàn tiktok       ${input_tiktok}     ${parent_id[${index}]}
            log    ${resp.text}
            ${get_item_id}     set variable      ${resp.json()['Data'][0]['ItemId']}
            ${get_parent_item_id}     set variable   ${resp.json()['Data'][0]['ParentItemId']}
            append to list    ${data_item}    {"product_id": "${get_parent_item_id}", "product_name": "", "quantity": 1, "seller_sku": "", "sku_display_status": 111, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "", "sku_name": "", "sku_original_price": 100000, "sku_platform_discount": 0, "sku_sale_price": 10000, "sku_seller_discount": 0, "sku_type": 3}
    END
    log     ${data_item}
    ${data_item}    set variable    ${data_item}[0]
    log     ${data_item}
    ${data_str}     set variable     {"order_id": "","order_status": ${order_status}, "buyer_message": "", "buyer_uid": "7494476762061441701", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}],"order_line_list":[{"order_line_id": "576515151586167461", "sku_id": "${get_item_id}"}],"package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 23157, "original_total_product_price": 100000, "platform_discount": 0, "seller_discount": 0, "shipping_fee": "${shipping_fee}", "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": 2315720, "sub_total": ${sub_total}, "taxes": 0, "total_amount": 100000 }, "payment_method": "${payment_method}", "receiver_address_updated": 0, "recipient_address": { "address_detail": "${dia_chi}", "address_line_list": [], "city": "${city}", "district": "${district}", "full_address": "${dia_chi}", "name": "${name}", "phone": "${phone_number}", "region": "VN", "region_code": "VN", "state": "${city}", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "${tracking_number}", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}   Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=False
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=True
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200
    ${get_order_id}        Get data from response json     ${resp.json()}      $..order_id
    log to console      đã tạo đơn ${get_order_id}
    [Return]    ${get_order_id}    ${name}      ${dia_chi}    ${district}       ${phone_number}    ${sub_total}

API Get thông tin chi tiết đơn đặt hàng tiktok
    [Arguments]  ${id_don_hang}     ${input_ma_dh}      # mã đơn hàng chỉ nhập phần sau dấu _ ex: KOL1661138557742     không nhập DHSPE_KOL1661138557742
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}        catenate        orders/${id_don_hang}/details?format=json&Includes=Product&Includes=ProductFormulaHistory&%24inlinecount=allpages
    ${path}    replace string using regexp        ${path}     {}     ${input_ma_dh}
    log    ${path}
    Create Session    API    ${API_URL}    headers=${headers}    verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     get Request    API    ${path}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

Kiểm tra thông tin đơn hàng vừa tạo
    [Arguments]         ${ma_dh_kv}    ${phone_number}    ${sub_total}    ${name}    ${dia_chi}
    ${resp}    Lấy thông tin đơn đặt hàng   ${ma_dh_kv}
    #${tt_dh}       API Get thông tin chi tiết đơn đặt hàng tiktok      ${id_don_hang}    ${ma_dh_kv}
    should be equal as strings    ${resp.json()['InvoiceDeliveries'][0]['ContactNumber']}        ${phone_number}
    ${SubTotal1}    convert to integer    ${resp.json()['SubTotal']}
    should be equal as strings    ${SubTotal1}          ${sub_total}
    should be equal as strings    ${resp.json()['InvoiceDeliveries'][0]['Receiver']}          ${name}
    should be equal as strings    ${resp.json()['InvoiceDeliveries'][0]['Address']}         ${dia_chi}

Tạo order settlements cho đơn tiktok
    [Arguments]     ${order_id}    ${input_tiktok}     ${payment_fee}=100   ${platform_commission}=100    ${flat_fee}=100     ${sales_fee}=100    ${affiliate_commission}=100    ${vat}=100   ${shipping_fee_adjustment}=100  ${shipping_fee}=100    ${settlement_amount}=100
    ${body}    set variable     { "order_id" : "${order_id}", "settlement_list" : [ { "product_name" : "", "sett_status" : 4, "settlement_info" : { "affiliate_commission" : "${affiliate_commission}", "currency" : "VND", "payment_fee" : "${payment_fee}", "platform_commission" : "${platform_commission}", "flat_fee": "${flat_fee}", "sales_fee": "${sales_fee}", "platform_promotion" : "0", "refund" : "0", "settlement_amount" : "${settlement_amount}", "settlement_time" : 1651017600, "shipping_fee" : "${shipping_fee}", "shipping_fee_adjustment": "${shipping_fee_adjustment}", "shipping_fee_subsidy" : "0", "user_pay" : "0", "vat" : "${vat}" }, "sku_id" : "0", "sku_name" : "", "unique_key" : 333 } ] }
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}
    ${resp} =    post request    lolo    /mock/order/settlements     data=${body}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200

Tạo order settlements khi thanh toán hết tiền bằng nhiều lần cho đơn tiktok
    [Arguments]     ${order_id}    ${input_tiktok}     ${so_lan_thanh_toan}    ${payment_fee}=0   ${platform_commission}=0    ${flat_fee}=0
         ...        ${sales_fee}=0    ${affiliate_commission}=0    ${vat}=0   ${shipping_fee_adjustment}=0  ${shipping_fee}=0    ${settlement_amount}=0
    @{list_data}    create list
    FOR     ${i}    IN RANGE     ${so_lan_thanh_toan}
        ${check1}    evaluate     ${so_lan_thanh_toan}-1
        ${check2}    evaluate     ${settlement_amount}%${so_lan_thanh_toan}
        ${fee1}    run keyword if    '${check2}'=='0'    evaluate     ${settlement_amount}/${so_lan_thanh_toan}
        ${fee}    set variable if     '${i}'=='${check1}'and'${check2}'!='0'    ${check2}    ${fee1}
        ${unique_key_1}    generate random string     3    123456789
        ${unique_key}     set variable if     '${i}'=='${check1}'    ${unique_key_1}     333
        ${data}   set variable    { "product_name" : "", "sett_status" : 4, "settlement_info" : { "affiliate_commission" : "${affiliate_commission}", "currency" : "VND", "payment_fee" : "${payment_fee}", "platform_commission" : "${platform_commission}", "flat_fee": "${flat_fee}", "sales_fee": "${sales_fee}", "platform_promotion" : "0", "refund" : "0", "settlement_amount" : "${fee}", "settlement_time" : 1651017600, "shipping_fee" : "${shipping_fee}", "shipping_fee_adjustment": "${shipping_fee_adjustment}", "shipping_fee_subsidy" : "0", "user_pay" : "0", "vat" : "${vat}" }, "sku_id" : "0", "sku_name" : "", "unique_key" : ${unique_key} }
        append to list     ${list_data}    ${data}
    END
    LOG     ${list_data}
    ${list_data}    convert to string    ${list_data}
    ${list_data}    remove string     ${list_data}    '
    ${body}    set variable     { "order_id" : "${order_id}", "settlement_list" : ${list_data} }
    log    ${body}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}
    ${resp} =    post request    lolo    /mock/order/settlements     data=${body}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200

Cập nhật đơn đặt hàng tiktok qua API      #order_status = 112
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}       ${order_id}     ${order_status}=112
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${length}       get length      ${list_sku_san_pham}
    ${data_item}        Create List
    FOR     ${index}    IN RANGE    ${length}
            ${resp}     api get thông tin hàng hóa trên sàn tiktok      ${input_tiktok}    ${list_sku_san_pham}[${index}]
            ${ten_hh_san}     set variable    ${resp.json()['Data'][0]['ItemName']}
            ${get_item_id}     set variable     ${resp.json()['Data'][0]['ItemId']}
            ${get_parent_item_id}     set variable     ${resp.json()['Data'][0]['ParentItemId']}
            ${get_map_id}     set variable     ${resp.json()['Data'][0]['Id']}
            append to list    ${data_item}    {"product_id": "${get_parent_item_id}", "product_name": "${ten_hh_san}", "quantity": 1, "seller_sku": "", "sku_display_status": ${order_status}, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/27c0818bb43940e5b4a07f0e90486714~tplv-o3syd03w52-origin-jpeg.jpeg?", "sku_name": "${list_sku_san_pham}[${index}]", "sku_original_price": 10000, "sku_platform_discount": 0, "sku_sale_price": 10000, "sku_seller_discount": 0, "sku_type": 3}], "order_line_list": [ { "order_line_id": "576515151586167461", "sku_id": "${get_item_id}" }
    END
    log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${data_str}     set variable     {"order_id": "${order_id}","order_status": ${order_status}, "buyer_message": "", "buyer_uid": "7494476762061441701", "cancel_order_sla": 1653709017, "delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}],"package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 0, "original_total_product_price": 100000, "platform_discount": 0, "seller_discount": 0, "shipping_fee": 0, "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": 0, "sub_total": 1, "taxes": 0, "total_amount": 100000 }, "payment_method": "CASH_ON_DELIVERY", "receiver_address_updated": 0, "recipient_address": { "address_detail": "${dia_chi}", "address_line_list": [], "city": "${khu_vuc}", "district": "${phuong_xa}", "full_address": "${dia_chi}", "name": "${ten_kh}", "phone": "${dien_thoai}", "region": "VN", "region_code": "VN", "state": "${thanh_pho}", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "111", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=True
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200

Cập nhật đơn đặt hàng tiktok qua API với cancel reason     #order_status = 112
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}       ${order_id}     ${order_status}=112     ${cancel_reason}=Giao gói hàng thất bại     ${cancel_user}=SYSTEM
    ${rand_str}     generate random string      10
    ${rand_num}     generate random string      8     [NUMBERS]
    ${ten_kh}       catenate        AUTO_NAME_${rand_str}
    ${dia_chi}      catenate        AUTO_ADDRESS_${rand_str}
    ${thanh_pho}    catenate        AUTO_CITY_${rand_str}
    ${khu_vuc}      catenate        AUTO_lOC_${rand_str}
    ${phuong_xa}    catenate        AUTO_ADDRESS2_${rand_str}
    ${dien_thoai}   catenate        03${rand_num}
    ${length}       get length      ${list_sku_san_pham}
    ${data_item}        Create List
    FOR     ${index}    IN RANGE    ${length}
            ${get_item_id}     ${get_map_id}     Get map id, item id in Tiktok by product code thr API        ${input_tiktok}    ${list_sku_san_pham[${index}]}
            ${get_parent_item_id}                Get ParentItemId in Tiktok by product code thr API           ${input_tiktok}    ${list_sku_san_pham[${index}]}
            append to list    ${data_item}    {"product_id": "${get_parent_item_id}", "product_name": "váy công sở", "quantity": 1, "seller_sku": "", "sku_display_status": ${order_status}, "sku_ext_status": 0, "sku_id": "${get_item_id}", "sku_image": "https://p16-oec-va.ibyteimg.com/tos-maliva-i-o3syd03w52-us/27c0818bb43940e5b4a07f0e90486714~tplv-o3syd03w52-origin-jpeg.jpeg?", "sku_name": "SP0001", "sku_original_price": 10000, "sku_platform_discount": 0, "sku_sale_price": 10000, "sku_seller_discount": 0, "sku_type": 3}], "order_line_list": [ { "order_line_id": "576515151586167461", "sku_id": "${get_item_id}" }
    END
    log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${data_str}     set variable     {"order_id": "${order_id}","order_status": ${order_status}, "buyer_message": "", "buyer_uid": "7494476762061441701", "cancel_order_sla": 1653709017,"cancel_reason":"${cancel_reason}","cancel_user":"${cancel_user}","delivery_option": "STANDARD", "ext_status": 0, "fulfillment_type": 0, "item_list": [${data_item}],"package_list": [ { "package_id": "1152951557126326949" } ], "payment_info": { "currency": "VND", "original_shipping_fee": 0, "original_total_product_price": 100000, "platform_discount": 0, "seller_discount": 0, "shipping_fee": 0, "shipping_fee_platform_discount": 0, "shipping_fee_seller_discount": 0, "sub_total": 1, "taxes": 0, "total_amount": 100000 }, "payment_method": "CASH_ON_DELIVERY", "receiver_address_updated": 0, "recipient_address": { "address_detail": "${dia_chi}", "address_line_list": [], "city": "${khu_vuc}", "district": "${phuong_xa}", "full_address": "${dia_chi}", "name": "${ten_kh}", "phone": "${dien_thoai}", "region": "VN", "region_code": "VN", "state": "${thanh_pho}", "town": "", "zipcode": "" }, "rts_sla": 1652672217, "shipping_provider": "TT Virtual JNT express", "shipping_provider_id": "6617675021119438849", "tracking_number": "111", "tts_sla": 1652845017 }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary     kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}    verify=True
    ${resp} =    post request    lolo    /mock/orders     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200

Call webhook tiktok
    [Arguments]      ${get_order_id}     ${input_tiktok}    ${order_status}=111
    ${timestamp}     get timestamp
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    #${headers}       create directory       Content-Type=application/json
    create session      lolo      ${endpoint_webhook_tool}         verify=True
    log      {"from": "auto", "type": 1, "shop_id": "${get_tiktok_identitykey_id}", "timestamp": ${timestamp}, "data": {"order_id": "${get_order_id}", "order_status": "${order_status}", "update_time":${timestamp}}}
    ${resp}=    post request      lolo     /api/webhooktiktok      data={"from": "auto", "type": 1, "shop_id": "${get_tiktok_identitykey_id}", "timestamp": ${timestamp}, "data": {"order_id": "${get_order_id}", "order_status": "${order_status}", "update_time":${timestamp}}}
    log    ${resp.status_code}
    Log    ${resp.request.body}
    should be equal as strings    ${resp.status_code}     200

Tạo - sửa đơn trả hàng hoàn tiền tiktok
    [Arguments]    ${order_id}    ${reverse_status_value}      ${input_tiktok}=${tiktok_shop}       ${reverse_type}=2
    ${time_stam}    get timestamp
    ${date}    get time
    ${time_return}    add time to date        ${date}    1 days
    ${time_return}    convert date     ${time_return}       result_format=%d.%m.%Y
    ${return_order_line_gmt_create}    convert_date_string_to_timestamp    ${time_return}
#    ${reverse_request_time}    set variable    1269265858
    ${data_str}    set variable    { "currency": "IDR", "order_id": ${order_id}, "refund_total": "5000", "return_item_list": [ { "product_images": "", "return_product_id": "", "return_product_name": "", "return_quantity": "", "seller_sku": "", "sku_id": "", "sku_name": "" } ], "return_reason": "Package wasn't received", "return_tracking_id": "E0h1y0j4l1F8G3U6X7p8", "reverse_order_id": "", "reverse_record_list": [ { "additional_image_list": "", "additional_message": "I want to return", "description": "", "reason_text": "Package wasn't received", "update_time": ${return_order_line_gmt_create} } ], "reverse_request_time": ${return_order_line_gmt_create} , "reverse_status_value": ${reverse_status_value}, "reverse_type": ${reverse_type}, "reverse_update_time": ${return_order_line_gmt_create} }
    log     ${data_str}
    ${get_tiktok_identitykey_id}         Get tiktok identitykey id thr API       ${input_tiktok}
    ${headers}     Create dictionary      kv-shop-id=${get_tiktok_identitykey_id}         Authorization=${bearertoken}      Authorization=${bearertoken}    content-type=application/json;charset=UTF-8    verify=True
    create session      lolo     ${endpoint_tiktok_tool}      headers=${headers}
    ${resp} =    post request    lolo    mock/order/create-update-reverse-order     data=${data_str}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings     ${resp.status_code}     200
    ${reverse_order_id}     set variable     ${resp.json()['data']['reverse_order_id']}
    [Return]      ${reverse_order_id}