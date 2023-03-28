*** Settings ***
<<<<<<< HEAD
Resource          ../api_access.robot
Resource          ../api_shopee.robot
Resource          api_pos.robot
=======
>>>>>>> feature/KOL-6000
Resource          ../api_lazada.robot
Library           DateTime
Library           StringFormat
Library           ../../Common/Lib/authorize.py

*** Variables ***

*** Keywords ***
<<<<<<< HEAD

=======
>>>>>>> feature/KOL-6000
Lấy thông tin hàng hóa đã sao chép tại danh mục hàng hóa
    [Arguments]     ${ten_hang_hoa}
    ${pr_id}    get product id     ${ten_hang_hoa}
    ${path}    set variable    /branchs/${BRANCH_ID}/masterproducts?format=json&Includes=ProductAttributes&MasterProductId=${pr_id}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
<<<<<<< HEAD
    Create Session    lolo1    ${API_URL}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp1}=    get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy thông tin hàng hóa trên danh sách liên kết
    [Documentation]    các hàng hóa cùng phân loại thì có cùng ParentItemId
    [Arguments]        ${so_luong}=20     ${channel_id}=${channel_id}
    # lấy thông tin hàng hóa trang 1
    ${path}    set variable    /omnichannel/getproductbychannelid?ChannelId=${channel_id}&BranchId=${BRANCH_ID}&channelType=5&%24top=${so_luong}&%24skip=0
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1    ${CHANNEL_API}     verify=False   timeout=${timeout}     max_retries=${max_retries}
=======
    Create Session    lolo1    ${API_URL}     verify=True   timeout=${timeout}     max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Lấy thông tin hàng hóa trong bảng giá
    [Arguments]        ${so_luong}=20     ${id_bang_gia}=${id_bang_gia}
    # lấy thông tin hàng hóa trang 1
    ${path}    set variable    /api/pricebook/getlistitems?PriceBookIds=${id_bang_gia}&%24inlinecount=allpages&%24top=${so_luong}
    ${headers}    Create Dictionary     Authorization=${bearertoken}      retailer=${RETAILER_NAME}
<<<<<<< HEAD
    Create Session    lolo1    ${API_URL}     verify=False   timeout=${timeout}     max_retries=${max_retries}
=======
    Create Session    lolo1    ${API_URL}     verify=True   timeout=${timeout}     max_retries=${max_retries}
>>>>>>> feature/KOL-6000
    ${resp1}=    get Request    lolo1    ${path}      headers=${headers}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    [Return]     ${resp1}

Sao chép tất cả hàng hóa trên 1 shop
    [Arguments]     ${shop_name}    # ${sku_hh_san}
<<<<<<< HEAD
    ${channel_id}    get lazada channel id thr api    ${shop_name}
    ${path}    set variable     /omni/product/auto-mapping-kv
    ${data}     set variable    {"BranchIds":[],"ChannelIds":[${channel_id}],"q":"","ItemIds":[],"autoMapping":true}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    FOR    ${i}    IN RANGE    5
    ${resp1}=    Post Request    lolo1    ${path}      headers=${headers}    data=${data}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${check}    run keyword and return status    should contain     ${resp1.text}    COMPLETED
    exit for loop if     ${check}
    run keyword if     '${check}'=='False'     sleep    5
    run keyword if     '${i}'=='4'    Fail
=======
    ${channel_id}           get lazada channel id thr api    ${shop_name}
    ${path}                 set variable     /omni/product/auto-mapping-kv
    ${data}                 set variable    {"BranchIds":[],"ChannelIds":[${channel_id}],"q":"","ItemIds":[],"autoMapping":true}
    ${headers}              Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session          lolo1           ${endpoint_kvpos_oders}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    FOR    ${i}    IN RANGE    ${retry}
        ${resp1}=    Post request    lolo1    ${path}      headers=${headers}    data=${data}
        Log    ${resp1.text}
        Should Be Equal As Strings    ${resp1.status_code}    200
        ${check}    run keyword and return status    should contain     ${resp1.text}    COMPLETED
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'     sleep    ${retry_interval}
        run keyword if     '${i}'=='4'    Fail    Không thể sao chép hàng hóa
>>>>>>> feature/KOL-6000
    END

Sao chép nhiều hàng hóa trên sàn theo parent item id
    [Arguments]     ${shop_name}    ${parent_item_id}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết
    ${itemID_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemId
    ${itemID_list}    convert to string     ${itemID_list}
    ${itemID_list}     replace string    ${itemID_list}     '    "
    ${path}    set variable     /omni/product/auto-mapping-kv
    ${data}     set variable    {"BranchIds":[],"ChannelIds":${channel_id},"q":"","ItemIds":${itemID_list},"autoMapping":true}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    FOR    ${i}    IN RANGE    5
    ${resp1}=    Post Request    lolo1    ${path}      headers=${headers}    data=${data}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${check}    run keyword and return status    should contain     ${resp1.text}    COMPLETED
    exit for loop if     ${check}
    run keyword if     '${check}'=='False'     sleep    5
    run keyword if     '${i}'=='4'    fail     Không thể sao chép hàng hóa có ${sku_hh_san} - ${item_id}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    FOR    ${i}    IN RANGE    ${retry}
        ${resp1}=    Post Request    lolo1    ${path}      headers=${headers}    data=${data}
        Log    ${resp1.text}
            Should Be Equal As Strings    ${resp1.status_code}    200
        ${check}    run keyword and return status    should contain     ${resp1.text}    COMPLETED
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'     sleep    ${retry_interval}
        run keyword if     '${i}'=='4'    fail     Không thể sao chép hàng hóa có ${item_id}
>>>>>>> feature/KOL-6000
    END
    [Return]     ${resp1}

Sao chép hàng hóa trên sàn theo ItemId
    [Arguments]     ${shop_name}    ${Item_Id}
    ${channel_id}    get lazada channel id thr api      ${shop_name}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết    channel_id=${channel_id}
    ${path}    set variable     /omni/product/auto-mapping-kv
    ${data}     set variable    {"BranchIds":[],"ChannelIds":[${channel_id}],"q":"","ItemIds":["${Item_Id}"],"autoMapping":true}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
<<<<<<< HEAD
    Create Session    lolo1    ${endpoint_kvpos_oders}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    FOR    ${i}    IN RANGE    1
    ${resp1}=    Post Request    lolo1    ${path}      headers=${headers}    data=${data}
    Log    ${resp1.text}
    Should Be Equal As Strings    ${resp1.status_code}    200
    ${check}    run keyword and return status    should contain     ${resp1.text}    COMPLETED
    exit for loop if     ${check}
    run keyword if     '${check}'=='False'     sleep    5
    run keyword if     '${i}'=='4'    fail     Không thể sao chép hàng hóa có ${sku_hh_san} - ${item_id}
=======
    Create Session    lolo1    ${endpoint_kvpos_oders}     verify=True   timeout=${timeout}     max_retries=${max_retries}
    FOR    ${i}    IN RANGE    ${retry}
        ${resp1}=    Post Request    lolo1    ${path}      headers=${headers}    data=${data}
        Log    ${resp1.text}
        Should Be Equal As Strings    ${resp1.status_code}    200
        ${check}    run keyword and return status    should contain     ${resp1.text}    COMPLETED
        ${resp2}     API GET thông tin hàng hóa trên sàn Lazada       ${shop_name}    ${Item_Id}
        ${check2}     run keyword and return status    should not contain      ${resp2.text}    "KvProductSku":""
        exit for loop if     ${check}
        exit for loop if     ${check2}
        run keyword if     '${check}'=='False'and '${check2}'=='False'     sleep    ${retry_interval}
        run keyword if     '${i}'=='4'    fail     Không thể sao chép hàng hóa có ${sku_hh_san} - ${item_id}
>>>>>>> feature/KOL-6000
    END
    [Return]     ${resp1}

Thay đổi channel id
    [Arguments]     ${shop_name}    # ${sku_hh_san}
    ${channel_id}    get lazada channel id thr api    ${shop_name}
<<<<<<< HEAD
    set test variable     ${channel_id}    ${channel_id}
=======
    set test variable     ${channel_id}    ${channel_id}
>>>>>>> feature/KOL-6000
