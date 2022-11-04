*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           DateTime
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot
*** Variables ***
*** Keywords ***
Chỉnh sửa nội dung thông tin gian hàng qua API
    [Arguments]     ${ten_gian_hang}    ${dien_thoai}    ${dia_chi}
    ${bearer}    get bearer token from app     ${Retailer}     ${User_Name}     ${pass_word}
    ${body}    catenate    { "Address": "${dia_chi}", "Location": "", "Phone": "${dien_thoai}", "IsDeleteLogo": false, "Name": "${ten_gian_hang}" }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    Content-Type=multipart/form-data
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/settings/retail    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.text}    Thiết lập đã được cập nhật thành công

Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng
    [Documentation]    ${status}=false : tắt;    ${status}=true : bật
    [Arguments]     ${status}
    ${bearer}    get bearer token from app     ${Retailer}     ${User_Name}     ${pass_word}
    ${body}    catenate    {"Setting": { "Id": 1001122209, "Key": "AllowOrderWhenOutStock", "Value": "${status}", "isActive": true} }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    Content-Type=application/json
    log    ${headers}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/settings   data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200

Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn
    [Documentation]    ${status}=false : tắt;    ${status}=true : bật
    [Arguments]     ${status}
    ${bearer}    get bearer token from app     ${Retailer}     ${User_Name}     ${pass_word}
    ${body}    catenate    { "Setting": { "Id": 1001261079, "Key": "DefaultSelectDelivery", "Value": "${status}", "isActive": true } }
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    Content-Type=application/json
    log    ${headers}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /fp/settings   data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200