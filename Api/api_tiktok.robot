*** Settings ***
Resource          api_access.robot
Library           DateTime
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
    ${get_resp}     Get Request and return body    ${endpoint_tiktok}
    ${jsonpath_shopee_id}    Catenate    $..Data[?(@.Name=='${input_tiktok}')].Id    #${input_shopee}
    ${get_tiktok_channel_id}    Get data from response json     ${get_resp}   ${jsonpath_shopee_id}
    Return From Keyword    ${get_tiktok_channel_id}

Get tiktok identitykey id thr API
   [Arguments]     ${input_tiktok}
   ${get_resp}     Get Request and return body    ${endpoint_tiktok}
   ${jsonpath_identityke_id}    Catenate    $..Data[?(@.Name=='${input_tiktok}')].IdentityKey
   ${get_tiktok_identitykey_id}    Get data from response json     ${get_resp}   ${jsonpath_identityke_id}
   return from keyword    ${get_tiktok_identitykey_id}

Get item sku tiktok by kv product sku
    [Arguments]     ${input_tiktok}     ${input_ma_hh}
    ${get_channel_id}       Get tiktok channel id thr API    ${input_tiktok}
    ${endpoint_product_tiktok}      StringFormat.Format String     ${endpoint_product_tiktok}    ${get_channel_id}   ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_tiktok}
    ${get_item_sku}      Get data from response json    ${get_resp}    $..Data[?(@.KvProductSku=='${input_ma_hh}')].ItemSku
    Return From Keyword       ${get_item_sku}

Delete product mapping Tiktok thr API
   [Arguments]     ${input_tiktok}     ${input_product}
    ${get_item_id}      Get item id in Tiktok by product code thr API     ${input_tiktok}    ${input_product}
    ${get_channel_id}   Get tiktok channel id thr API    ${input_tiktok}
    ${get_product_id}   Get product id thr API    ${input_product}
    ${data_str}    Set Variable     {"ChannelId":${get_channel_id},"KvProductId":${get_product_id},"ChannelProductId":${get_item_id}}
    Log    ${data_str}
    ${headers}=    Create Dictionary    Authorization=${bearertoken}    Content-Type=application/json;
    Create Session    lolo    ${API_URL}    cookies=${resp.cookies}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    lolo    ${endpoint_delete_mapping}   data=${data_str}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200

Get item id in Tiktok by product code thr API
    [Arguments]     ${input_tiktok}    ${input_product}
    ${get_channel_id}   Get tiktok channel id thr API     ${input_tiktok}
    ${endpoint_product_tiktok}      StringFormat.Format String     ${endpoint_product_tiktok}    ${get_channel_id}    ${BRANCH_ID}
    ${get_resp}   Get Request and return body    ${endpoint_product_tiktok}
    ${get_item_sku}     Get data from response json    ${get_resp}   $..Data[?(@.KvProductSku=='${input_product}')].ItemSku
    Return From Keyword   ${get_item_sku}

Get item information via tiktok api
    [Arguments]      ${product_id}
    ${timestamp}     Get Timestamp
    ${path}          Catenate    ${endpoint_tiktok_get_product_detail}?app_key=${tiktok_app_key}&product_id=${product_id}&shop_id=${tiktok_shop_id}&timestamp=${timestamp}
    ${sign}          Get Signature Tiktok    ${path}    ${tiktok_app_secret}
    ${path}          Catenate    ${path}&sign=${sign}&access_token=${tiktok_bearer_token}
    Create Session   API    ${tiktok_host}   verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}=     Get Request    API   ${path}
    Log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]    ${response}






