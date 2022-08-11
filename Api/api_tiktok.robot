*** Settings ***
Resource          api_access.robot
Resource          api_danhmuc_hanghoa.robot
Library           DateTime
Library           StringFormat
Library           ../Common/Lib/authorize.py
Resource          ../Api/api_thietlap.robot

*** Variables ***
${tiktok_host}                                      https://open-api.tiktokglobalshop.com
${endpoint_tiktok_get_product_detail}               /api/products/details
${endpoint_tiktok}                                  /tiktoks
${endpoint_product_tiktok}                          /omnichannel/getproductbychannelid?ChannelId={0}&BranchId={1}&channelType=5
${endpoint_mapping_tiki}                            /omnichannel/addproductandmapping?kvuniqueparam=2020
${endpoint_delete_mapping}                          /omnichannel/deleteProductMapping?kvuniqueparam=2020

*** Keywords ***
Get tiktok channel id thr API
    [Arguments]     ${input_tiktok}
    ${get_resp}     Get Request and return body                   ${endpoint_tiktok}
    ${jsonpath_shopee_id}    Catenate                             $..Data[?(@.Name=='${input_tiktok}')].Id
    ${get_tiktok_channel_id}    Get data from response json       ${get_resp}   ${jsonpath_shopee_id}
    Return From Keyword                                           ${get_tiktok_channel_id}

Get tiktok identitykey id thr API
   [Arguments]     ${input_tiktok}
   ${get_resp}     Get Request and return body                     ${endpoint_tiktok}
   ${jsonpath_identityke_id}    Catenate                           $..Data[?(@.Name=='${input_tiktok}')].IdentityKey
   ${get_tiktok_identitykey_id}    Get data from response json     ${get_resp}   ${jsonpath_identityke_id}
   return from keyword                                             ${get_tiktok_identitykey_id}

Get item sku tiktok by kv product sku
    [Arguments]     ${input_tiktok}     ${input_ma_hh}
    ${get_channel_id}       Get tiktok channel id thr API          ${input_tiktok}
    ${endpoint_product_tiktok}      StringFormat.Format String     ${endpoint_product_tiktok}    ${get_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body                      ${endpoint_product_tiktok}
    ${get_item_sku}      Get data from response json               ${get_resp}    $..Data[?(@.KvProductSku=='${input_ma_hh}')].ItemSku
    Return From Keyword                                            ${get_item_sku}

Delete product mapping Tiktok thr API
   [Arguments]     ${input_tiktok}     ${input_product}
    ${get_map_id}     ${get_item_id}      Get map id, item id in Tiktok by product code thr API     ${input_tiktok}    ${input_product}
    ${get_channel_id}   Get tiktok channel id thr API                     ${input_tiktok}
    ${get_product_id}   Get product id thr API                            ${input_product}
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_id},"ChannelProductId":${get_item_id}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}      Content-Type=application/json;
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}       verify=True
    ${resp}=    Post Request    lolo    ${endpoint_delete_mapping}        data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Get map id, item id in Tiktok by product code thr API
    [Arguments]     ${input_tiktok}    ${input_product}
    ${get_channel_id}   Get tiktok channel id thr API              ${input_tiktok}
    ${endpoint_product_tiktok}      StringFormat.Format String     ${endpoint_product_tiktok}    ${get_channel_id}    ${BRANCH_ID}
    ${get_resp}   Get Request and return body                      ${endpoint_product_tiktok}
    ${get_item_id}     Get data from response json                ${get_resp}     $..Data[?(@.ItemSku=='${input_product}')].ItemId
    ${get_map_id}      Get data from response json                ${get_resp}    $..Data[?(@.ItemSku=='${input_product}')].Id
    Return From Keyword                                           ${get_item_id}     ${get_map_id}

Get ParentItemId in Tiktok by product code thr API
    [Arguments]     ${input_tiktok}    ${input_product}
    ${get_channel_id}   Get tiktok channel id thr API              ${input_tiktok}
    ${endpoint_product_tiktok}      StringFormat.Format String     ${endpoint_product_tiktok}    ${get_channel_id}    ${BRANCH_ID}
    ${get_resp}   Get Request and return body                      ${endpoint_product_tiktok}
    ${get_parent_item_id}      Get data from response json                ${get_resp}     $..Data[?(@.ItemSku=='${input_product}')].ParentItemId
    Return From Keyword                                            ${get_parent_item_id}

API GET thông tin hàng hóa trên sàn tiktok
    [Arguments]        ${input_tiktok}
    ${get_channel_id}    Get tiktok channel id thr API              ${input_tiktok}
    ${headers}     Create Dictionary    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     Retailer=${RETAILER_NAME}    BranchId=${BRANCH_ID}
    ${path}        catenate    /omnichannel/getproductbychannelid?ChannelId=${get_channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24skip=0
    Create Session    API      ${API_URL}     headers=${headers}    verify=True
    ${response}=      get Request    API      ${path}
    log         ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}

API GET thông tin chi tiết hàng hóa sàn tiktok
     [Arguments]        ${input_tiktok}    ${input_product}
     ${get_shop_id}     Get tiktok identitykey id thr API       ${input_tiktok}
     ${get_parent_item_id}    Get ParentItemId in Tiktok by product code thr API       ${input_tiktok}     ${input_product}
     ${timestamp}       get timestamp
     ${headers}         create dictionary        content-type=application/json;charset=UTF-8
     ${path}            catenate  /api/products/details?app_key=${app_key}&timestamp=${timestamp}&sign=${sign}&access_token=${tiktok_bearer_token}&shop_id=${get_shop_id}&product_id=${get_parent_item_id}
     create session     API       ${tiktok_api_endpoint}      headers=${headers}
     ${response}        get request   API       ${path}
     log         ${response.text}
     Should Be Equal As Strings    ${response.status_code}    200
     [Return]    ${response}

API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok
    [Documentation]    ADD mapping hàng hóa tại danh sách hàng liên kết
    [Arguments]         ${input_tiktok}     ${ma_Sku_sp_san}     ${ma_hh_KV}
    ${get_item_id}     ${get_map_id}     Get map id, item id in Tiktok by product code thr API     ${input_tiktok}    ${ma_Sku_sp_san}
    ${get_channel_id}   Get tiktok channel id thr API                     ${input_tiktok}
    ${response}         API GET thông tin hàng hóa trên sàn tiktok        ${input_tiktok}
    ${ten_sp_tren_san}    get value from json      ${response.json()}    $..Data[?(@.ItemSku=='${ma_Sku_sp_san}')].ItemName
    ${ItemId}       get value from json            ${response.json()}    $..Data[?(@.ItemSku=='${ma_Sku_sp_san}')].ItemId
    ${ParentItemId}       get value from json      ${response.json()}    $..Data[?(@.ItemSku=='${ma_Sku_sp_san}')].ParentItemId
    ${ten_sp_tren_san}    set variable             ${ten_sp_tren_san}[0]
    ${ParentItemId}       set variable             ${ParentItemId}[0]
    ${ItemId}      set variable if     ${ItemId}    ${ItemId}[0]     0
    run keyword if       '${ItemId}'=='0'    Fail    Hàng hóa trên sàn có '${ma_Sku_sp_san}' không tồn tại
    ${retailerID}   get retailerid
    ${kv_pr_id}     get product id     ${ma_hh_KV}
    ${ten_hh_kv}    ${none}    get product name and price frm api     ${ma_hh_KV}
    ${body}    catenate    {"ChannelProduct":{"BasePrice":0,"Price":0,"OnHand":0,"OnOrder":0,"Reserved":0,"EditChannelUrl":"https://seller-vn.tiktok.com/product/edit/${ParentItemId}","Id":"${get_map_id}","ItemId":"${get_item_id}","ItemName":"${ten_sp_tren_san}","ItemSku":"${ma_Sku_sp_san}","ParentItemId":"${ParentItemId}","ChannelType":2,"Type":1,"RetailerId":${retailerID},"RetailerCode":"${RETAILER_NAME}","BranchId":${branch_id},"ChannelId":${get_channel_id},"IsConnected":false,"KvProductId":${kv_pr_id},"KvProductSku":"${ma_hh_KV}","ErrorMessage":"","Status":"UNLIST","isSearch":true,"productSearchParam":"${ma_hh_KV}","KvProductFullName":"${ten_hh_kv}"}}
    log        ${body}
    ${headers}   create dictionary    Retailer=${RETAILER_NAME}    Authorization=${bearertoken}    content-type=application/json;charset=UTF-8     branchid=${BRANCH_ID}
    create session    session1    ${API_URL}    headers=${headers}    verify=True
    ${response}        post request      session1     /omnichannel/addproductandmapping    data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    should be equal as strings    ${response.text}           true

Get item information via tiktok api
    [Arguments]      ${product_id}
    ${timestamp}     Get Timestamp
    ${path}          Catenate    ${endpoint_tiktok_get_product_detail}?app_key=${tiktok_app_key}&product_id=${product_id}&shop_id=${tiktok_shop_id}&timestamp=${timestamp}
    ${sign}          Get Signature Tiktok    ${path}    ${tiktok_app_secret}
    ${path}          Catenate    ${path}&sign=${sign}&access_token=${tiktok_bearer_token}
    Create Session   API    ${tiktok_host}   verify=True
    ${response}=     Get Request    API   ${path}
    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}






