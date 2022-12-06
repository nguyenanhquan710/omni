*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
*** Variables ***
*** Keywords ***
Get Bearer token from app
    [Arguments]     ${retailer}    ${user_name}    ${password}
    ${body}    set variable    {"Password":"${password}","Retailer":"${retailer}","UseTokenCookie":true,"UserName":"${user_name}"}
    ${headers}    Create Dictionary    Content-Type=application/json    Retailer=${retailer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    /auth?provider=credentials    data=${body}
    log    ${response.json()}
    Log    ${response.cookies}
    Should Be Equal As Strings    ${response.status_code}    200
    ${BearerToken}    get value from json      ${response.json()}    $.BearerToken
    ${BearerToken}    set variable      Bearer ${BearerToken}[0]
    log    ${BearerToken}
    set test variable            ${resp.cookies}    ${response.cookies}
    [Return]     ${BearerToken}