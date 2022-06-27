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
${Endpoint_mobile}                              https://api-mobileprem.kiotonline.com
${endpoint_create_customer}                     /fp/customers?Offline=false&Force=false
${endpoint_get_cus_by_phone}                    /fp/customers?Isactive=true&skip=0&top=25&Orderby=-Id&FindString={}&Includes=TotalInvoiced
*** Keywords ***
Get ID Khách hàng theo số điện thoại Kh
    [Arguments]     ${sdt}
    create session    ss1    ${Endpoint_mobile}
    ${endpoint_get_cus_by_phone}    replace string using regexp     ${endpoint_get_cus_by_phone}    {}    ${sdt}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary      Retailer=${Retailer}        Authorization=${bearer}
    ${response}    GET REQUEST    ss1    ${endpoint_get_cus_by_phone}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${cus_id}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Id
    ${cus_id}    set variable    ${cus_id}[0]
    [Return]     ${cus_id}

Get thông tin KH theo số điện thoại
    [Arguments]     ${sdt}
    create session    ss1    ${Endpoint_mobile}
    ${endpoint_get_cus_by_phone}    replace string using regexp     ${endpoint_get_cus_by_phone}    {}    ${sdt}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary      Retailer=${Retailer}        Authorization=${bearer}    verify=True
    ${response}    GET REQUEST    ss1    ${endpoint_get_cus_by_phone}    headers=${headers}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${cus_id}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Id
    ${cus_id}    set variable    ${cus_id}[0]
    ${cus_code}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Code
    ${cus_code}    set variable    ${cus_code}[0]
    ${cus_name}    jsonlibrary.get value from json     ${response.json()}    $..Data[?(@.ContactNumber=='${sdt}')].Name
    ${cus_name}    set variable    ${cus_name}[0]
    ${cus_inf}    create list      ${cus_id}    ${cus_code}    ${cus_name}
    [Return]     ${cus_inf}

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
