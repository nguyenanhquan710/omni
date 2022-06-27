*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           JSONLibrary
Resource          ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot

*** Variables ***
${Endpoint_mobile}                            https://api-mobileprem.kiotonline.com
${endpoint_create_customer}                   /fp/customers?Offline=false&Force=false
*** Keywords ***
Tạo khách hàng mới
    [Arguments]
    ${random_number}       generate random string    10    [NUMBERS]
    ${random_name}         generate random string    10
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
#    ${data}    set variable    {'BranchId': '${BranchId}', 'ContactNumber': '${random_number}', 'Id': '-1', 'Name': '${random_name}', 'RetailerId': ' ${RetailerId} '}
    ${cust}     set variable    Cust
    ${data}    create dictionary    BranchId = ${BranchId}   ContactNumber = ${random_number}    Id = -1    Name = ${random_name}       RetailerId = ${RetailerId}
    ${form-data}        create dictionary    Cust=${data}
#    ${data}     convert string to json    ${data}
#    ${form-data}   evaluate    {'Cust=':${data}}
    log     ${form-data}
    ${headers}    Create Dictionary    Content-Type=application/form-data      Retailer=${Retailer}        Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    ${endpoint_create_customer}    data=${form-data}     headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
