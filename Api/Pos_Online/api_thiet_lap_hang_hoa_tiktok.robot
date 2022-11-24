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
Sao chép 1 hàng hóa trên sàn
    [Documentation]     chỉ chọn hàng hóa có duy nhất 1 sku, không chọn hàng hóa có nhiều sku, vì sẽ gây nhầm lẫn khi chọn item_id để sao chép hàng hóa
    [Arguments]     ${shop_name}    ${sku_hh_san}
    ${resp}    api get thông tin hàng hóa trên sàn tiktok      ${shop_name}    ${sku_hh_san}
    ${item_id}    set variable     ${resp.json()['Data'][0]['ItemId']}
    ${path}    set variable     /omni/product/auto-mapping-kv
    ${data}     set variable    {"BranchIds":[],"ChannelIds":[${channel_id}],"q":"","ItemIds":["${item_id}"],"autoMapping":true}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    content-type=application/json    retailer=${RETAILER_NAME}    Accept=application/json
    Create Session    lolo1    ${endpoint_kvpos_oders}     verify=False   timeout=${timeout}     max_retries=${max_retries}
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