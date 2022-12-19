*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           JSONLibrary
Library           DateTime
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot

*** Variables ***
${endpoint_cashflows}                         /fp/cashflows
*** Keywords ***
Tạo phiếu thu tiền mặt
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${time}      get current date    result_format=%Y-%m-%d %H:%M
    ${time}     subtract time from date    ${time}      01:00:00
    ${body}    set variable    { "CashFlowGruopId": "1001212043", "PartnerType": "0", "PaymentDate": "${time}", "PaymentMethod": "Cash", "UsedForFinancialReporting": true, "Value": 11000 }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    ${endpoint_cashflows}      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200

Tạo phiếu chi qua ngân hàng
    ${bearer}    get bearer token from app    ${retailer}    ${user_name}    ${password}
    ${time}      get current date    result_format=%Y-%m-%d %H:%M
    ${time}     subtract time from date    ${time}      01:00:00
    ${body}    set variable    { "CashFlowGruopId": "1001212044", "PartnerType": "0", "PaymentDate": "${time}", "PaymentMethod": "Transfer", "UsedForFinancialReporting": true, "Value": -1000 }
    ${headers}    Create Dictionary    Retailer=${retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    post request    session1    ${endpoint_cashflows}      data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200