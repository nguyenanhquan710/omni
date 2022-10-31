*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
*** Variables ***
*** Keywords ***
Get Bearer token from app
    [Arguments]     ${Retailer}    ${UserName}    ${pass_word}
    ${body}    set variable    {"Password":"${pass_word}","Retailer":"${Retailer}","UseTokenCookie":true,"UserName":"${UserName}"}
    ${headers}    Create Dictionary    Content-Type=application/json    Retailer=${Retailer}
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