*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
*** Variables ***
*** Keywords ***
Xóa các kết nối Facebook Fanpage
    [Arguments]

Lấy thông tin kết nối Facebook Fanpage
    [Arguments]    ${retailerid}=${RETAILER_ID}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearertoken}    #Content-Type=application/json; charset=utf-8
    ...     Accept=application/json
    Create Session    session1    ${fb_pos_api_endpoint}    headers=${headers}    verify=True   timeout=${timeout}     max_retries=${max_retries}
    ${response}    Get request    session1    webhook_management/list?retailerid=${retailerid}    #data=${body}
    log    ${response.text}
    Should Be Equal As Strings    ${response.status_code}    200
    [Return]     ${response}
