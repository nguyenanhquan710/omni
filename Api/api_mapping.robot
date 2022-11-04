*** Settings ***
Library           Collections
Library           RequestsLibrary
Library           OperatingSystem
Library           String
Library           StringFormat
Library           JSONLibrary
Library           DateTime
Resource          ../Common/Lib/computation.robot
Resource          api_access.robot
Resource          api_danhmuc_hanghoa.robot
Resource          api_nha_cung_cap.robot
Resource          api_khachhang.robot
Resource          ../Common/Lib/list_dictionary.robot
Resource          ../Common/Prepare/Hang_hoa/Sources/hanghoa.robot

*** Keywords ***
Get product mapping info
    [Arguments]    ${product_id}
    ${data}    Set Variable    {"take":20,"skip":0,"page":1,"pageSize":20,"productIds":[${product_id}],"$skip":0,"$top":20}
    ${headers}    Create Dictionary    Authorization=${bearertoken}     Content-Type=application/json   retailer=${RETAILER_NAME}   BranchId=${BRANCH_ID}
    Create Session    request    ${API_URL}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${resp}=    Post Request    request    omnichannel/mappingproducts    data=${data}    headers=${headers}
    Log    ${resp.text}
    Log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200
    [Return]    ${resp}

