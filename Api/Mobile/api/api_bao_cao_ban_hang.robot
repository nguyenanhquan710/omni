*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Resource          ../../../Resources/Environment_Data/Env_Product/xteamauto01_app.robot
Resource          api_dang_nhap.robot
*** Variables ***
${Endpoint_mobile}                            https://api-mobileprem.kiotonline.com
${endpoint_saleByTime}                        /fp/reports/saleByTime?EndDate=2022-06-22T23%3A59%3A59&StartDate=2022-06-01T00%3A00%3A00
*** Keywords ***
Get báo cáo saleByTime
    [Arguments]
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    get request    session1    ${endpoint_saleByTime}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${today}    get value from json      ${response.json()}    $.Data[:1].Subject
    [Return]    ${today}