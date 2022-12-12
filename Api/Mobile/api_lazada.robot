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

*** Keywords ***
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