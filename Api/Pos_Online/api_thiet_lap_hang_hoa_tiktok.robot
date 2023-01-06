*** Settings ***
Resource          ../api_access.robot
Resource          ../api_shopee.robot
Resource          api_pos.robot
Resource          ../api_tiktok.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py

*** Variables ***
*** Keywords ***
Lấy thông tin hàng hóa trên danh sách liên kết với nhiều shop tiktok
    [Documentation]    các hàng hóa cùng phân loại thì có cùng ParentItemId
    [Arguments]        ${so_luong}=20
    # lấy thông tin hàng hóa trang 1
    ${path}    set variable    /omnichannel/getproductbylistchannelid?ChannelIdLst=61496&ChannelIdLst=61397&ChannelIdLst=71832&ChannelIdLst=61407&%24top=50&%24skip=0
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1     ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy thông tin hàng hóa đã sao chép tại danh mục hàng hóa
    [Arguments]    ${ten_hang_hoa}
    ${pr_id}    get product id     ${ten_hang_hoa}
    ${path}    set variable    /branchs/${BRANCH_ID}/masterproducts?format=json&Includes=ProductAttributes&MasterProductId=${pr_id}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1    ${API_URL}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy thông tin hàng hóa trên danh sách liên kết
    [Documentation]    các hàng hóa cùng phân loại thì có cùng ParentItemId
    [Arguments]        ${so_luong}=20     ${channel_id}=${channel_id}
    # lấy thông tin hàng hóa trang 1
    ${path}    set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24top=${so_luong}&%24skip=0      #&IsConnected=true
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1    ${CHANNEL_API}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Sao chép nhiều hàng hóa trên sàn theo parent item id
    [Arguments]     ${shop_name}    ${parent_item_id}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết
    ${itemID_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemId
    ${itemID_list}    convert to string     ${itemID_list}
    ${itemID_list}     replace string    ${itemID_list}     '    "
    ${path}    set variable     /omni/product/auto-mapping-kv
    ${data}     set variable    {"BranchIds":[],"ChannelIds":${channel_id},"q":"","ItemIds":${itemID_list},"autoMapping":true}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    FOR    ${i}    IN RANGE    5
        ${resp1}=    Post Request    lolo1    ${path}      headers=${headers}    data=${data}
        Log    ${resp1.text}
        Should Be Equal As Strings    ${resp1.status_code}    200
        ${check}    run keyword and return status    should contain     ${resp1.text}    COMPLETED
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'     sleep    5
        run keyword if     '${i}'=='4'    fail     Không thể sao chép hàng hóa có ${sku_hh_san} - ${item_id}
    END
    # check kq
    [Return]     ${resp1}

Sao chép 1 hàng hóa trên sàn
    [Documentation]     chỉ chọn hàng hóa có duy nhất 1 sku, không chọn hàng hóa có nhiều sku, vì sẽ gây nhầm lẫn khi chọn item_id để sao chép hàng hóa
    [Arguments]     ${shop_name}    ${sku_hh_san}
    ${resp}    api get thông tin hàng hóa trên sàn tiktok      ${shop_name}    ${sku_hh_san}
    ${item_id}    set variable     ${resp.json()['Data'][0]['ItemId']}
    ${path}    set variable     /omni/product/auto-mapping-kv
    ${data}     set variable    {"BranchIds":[],"ChannelIds":[${channel_id}],"q":"","ItemIds":["${item_id}"],"autoMapping":true}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    FOR    ${i}    IN RANGE    5
        ${resp1}=    Post Request    lolo1    ${path}      headers=${headers}    data=${data}
        Log    ${resp1.text}
        Should Be Equal As Strings    ${resp1.status_code}    200
        ${check}    run keyword and return status    should contain     ${resp1.text}    COMPLETED
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'     sleep    1s
        run keyword if     '${i}'=='4'    fail     Không thể sao chép hàng hóa có ${sku_hh_san} - ${item_id}
    END
    # check kq
    [Return]     ${resp1}

Sao chép hàng hóa trên sàn với hàng hóa trùng SKU
    [Arguments]     ${shop_name}    ${sku_hh_san}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết
    ${itemID_list}    get value from json    ${resp1.json()}    $.Data..ItemId
    ${itemID_list}    convert to string     ${itemID_list}
    ${itemID_list}     replace string    ${itemID_list}     '    "
    ${path}    set variable     /omni/product/auto-mapping-kv
    ${data}     set variable    {"BranchIds":[],"ChannelIds":${channel_id},"q":"","ItemIds":${itemID_list},"autoMapping":true}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    FOR    ${i}    IN RANGE    15
        ${resp1}=    Post Request    lolo1    ${path}      headers=${headers}    data=${data}
        Log    ${resp1.text}
        Should Be Equal As Strings    ${resp1.status_code}    200
        ${check}    run keyword and return status    should contain     ${resp1.text}    COMPLETED
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'     sleep    5
        run keyword if     '${i}'=='9'    fail     Không thể sao chép hàng hóa có ${sku_hh_san}
    END
    # check kq
    [Return]     ${resp1}

Sao chép tất cả hàng hóa trên 1 shop
    [Arguments]     ${shop_name}    # ${sku_hh_san}
    ${channel_id}    get tiktok channel id thr api    ${shop_name}
    ${path}    set variable     /omni/product/auto-mapping-kv
    ${data}     set variable    {"BranchIds":[],"ChannelIds":[${channel_id}],"q":"","ItemIds":[],"autoMapping":true}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    FOR    ${i}    IN RANGE    5
        ${resp1}=    Post Request    lolo1    ${path}      headers=${headers}    data=${data}
        Log    ${resp1.text}
        Should Be Equal As Strings    ${resp1.status_code}    200
        ${check}    run keyword and return status    should contain     ${resp1.text}    COMPLETED
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'     sleep    5
    END

Thay đổi channel id
    [Arguments]     ${shop_name}    # ${sku_hh_san}
    ${channel_id}    get tiktok channel id thr api    ${shop_name}
    set test variable     ${channel_id}    ${channel_id}
