*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           Collections
Library           BuiltIn
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot
Resource          api_hang_hoa.robot
Resource          ../api_access.robot
*** Variables ***

*** Keywords ***
Tạo đơn hàng trên website có thông tin khách hàng mới tạo
    [Arguments]     ${productName}      ${sdt_kh}=no
    ${id_hang_hoa}      Get ID hàng hóa theo tên hàng hóa       ${productName}
    Get thông tin hàng hóa trên app             ${id_hang_hoa}
    ${sdt_random}    generate random string         7    [NUMBERS]
    ${sdt_random}   catenate    090${sdt_random}
    ${sdt}      set variable if     '${sdt_kh}'=='no'       ${sdt_random}       ${sdt_kh}
    ${ten_kh}    generate random string      4    [NUMBERS]abcdef
    ${ten_kh}    catenate     KHMK${ten_kh}
    log    ${ten_kh}
    ${body}    catenate    {"branchId":"${BranchId_Web}","description":"","retailer":"","retailerId":"${RetailerId_Web}","method":"CASH","orderDelivery":{"receiver":"${ten_kh}","contactNumber":"${sdt}","address":"","LocationName":"","WardName":""},"orderDetails":[{"productId":"${id_hang_hoa}","productName":"${productName}","quantity":1,"price":${gia_ban},"note":""}],"platform":"ko"}
    log    ${body}
    ${headers}    Create Dictionary        Content-Type=application/json     accept=application/json, text/plain, */*
    log    ${headers}
    Create Session    session1    ${Web_URL}     headers=${headers}     verify=False       max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /v1/ko/consumer/create-order   data=${body}
    Log    ${response.status_code}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_don_hang}    get value from json    ${response.json()}    $..id
    ${ten_kh}    get value from json    ${response.json()}    $..customerName
    ${ten_hh}    get value from json    ${response.json()}    $..productName
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}[0]
    ...    dien_thoai=${sdt}
    ...    id_don_hang=${id_don_hang}[0]
    ...    ten_hh=${ten_hh}[0]
    [Return]    ${info}

Tạo đơn hàng có nhiều hàng hóa trên website
    [Arguments]     @{list_productName}      ${sdt_kh}=no
    ${data_item_id}        Create List
    ${data_item_giaban}    Create List
    ${lenght}    get length    ${list_productName}
    FOR    ${i}    IN RANGE    ${lenght}
        ${id_hang_hoa}      Get ID hàng hóa theo tên hàng hóa       ${list_productName}[${i}]
        log    ${id_hang_hoa}
        append to list      ${data_item_id}         ${id_hang_hoa}
        Get thông tin hàng hóa trên app             ${id_hang_hoa}
        log    ${gia_ban}
        append to list      ${data_item_giaban}     ${gia_ban}
        log    ${data_item_id}
        log    ${data_item_giaban}
    END
    ${sdt_random}    generate random string         7    [NUMBERS]
    ${sdt_random}   catenate    090${sdt_random}
    ${sdt}      set variable if     '${sdt_kh}'=='no'       ${sdt_random}       ${sdt_kh}
    ${ten_kh}    generate random string      4    [NUMBERS]abcdef
    ${ten_kh}    catenate     KHMK${ten_kh}
    log    ${ten_kh}
    ${data_item}      Create List
    FOR    ${i}      IN RANGE    ${lenght}
         Append To List     ${data_item}     {"productId":${data_item_id}[${i}],"productName":"${list_productName}[${i}]","quantity":1,"price":${data_item_giaban}[${i}],"note":""}
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${body}     catenate      {"branchId":"${BranchId_Web}","description":"","retailer":"","retailerId":"${RetailerId_Web}","method":"CASH","orderDelivery":{"receiver":"${ten_kh}","contactNumber":"${sdt}","address":"","LocationName":"","WardName":""},"orderDetails":[${data_item}],"platform":"ko"}
    log    ${body}
    ${headers}    Create Dictionary        Content-Type=application/json     accept=application/json, text/plain, */*
    log    ${headers}
    Create Session    session1    ${Web_URL}     headers=${headers}     verify=False       max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /v1/ko/consumer/create-order   data=${body}
    Log    ${response.status_code}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_don_hang}    get value from json    ${response.json()}    $..id
    ${ten_kh}    get value from json    ${response.json()}    $..customerName
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}[0]
    ...    dien_thoai=${sdt}
    ...    id_don_hang=${id_don_hang}[0]
    [Return]    ${info}