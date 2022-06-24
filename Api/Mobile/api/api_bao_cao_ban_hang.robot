*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           DateTime
Resource          ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot
*** Variables ***
${Endpoint_mobile}                            https://api-mobileprem.kiotonline.com
#${endpoint_saleByTime}                        /fp/reports/saleByTime?EndDate=${current_date}T23%3A59%3A59&StartDate=${current_month}-01T00%3A00%3A00
*** Keywords ***
Get báo cáo saleByTime
    [Arguments]
    ${current_date}     Get Current Date
    ${current_date}     convert date    ${current_date}         result_format=['%Y/%m/%d']
    ${current_month}    convert date    ${current_date}         result_format=['%Y/%m']
    ${current_date}     remove string    ${current_date}        [    ]      '
    ${current_month}    remove string    ${current_month}       [    ]      '
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    get request    session1    /fp/reports/saleByTime?EndDate=${current_date}T23%3A59%3A59&StartDate=${current_month}-01T00%3A00%3A00
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${today}    get value from json      ${response.json()}    $.Data[:1].Subject
    [Return]    ${today}