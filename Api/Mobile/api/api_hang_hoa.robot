*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Resource          ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource          api_dang_nhap.robot
*** Variables ***
${Endpoint_mobile}                            https://api-mobileprem.kiotonline.com
*** Keywords ***
Get ID nhóm hàng theo tên
    [Arguments]     ${ten_nhom_hang}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}     Create Dictionary    Content-Type=application/json    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    get request    session1    /fp/categories
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_nhom}    get value from json    ${response.json()}    $.Data[?(@.Name=='${ten_nhom_hang}')].Id
    ${CategoryId}     set variable    ${id_nhom}[0]
    [Return]    ${CategoryId}

Tạo hàng hóa trên app
    [Documentation]    nếu nhóm hàng chưa được tạo thì api NÀY sẽ FAIL
    [Arguments]    ${ten_hh}    ${nhom_hang}    ${ma_hh}=auto    ${gia_von}=60000    ${gia_ban}=85000    ${ton_kho}=120
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${ma_hh}    run keyword if     '${ma_hh}'=='auto'     generate random string     12    [LETTERS][NUMBERS]
    ${CategoryId}    Get ID nhóm hàng theo tên     ${nhom_hang}
    ${body}    set variable    {"Product":{"AllowsSale":true,"BasePrice":${gia_ban}.0,"CategoryId":${CategoryId},"Code":"${ma_hh}","Cost":${gia_von}.0,"Description":"","HasVariants":false,"Id":0,"IsBatchExpireControl":false,"IsLotSerialControl":false,"IsMedicineProduct":false,"IsRewardPoint":true,"IsTimeType":false,"IsTopping":false,"MaxQuantity":9.99999999E8,"MinQuantity":0.0,"Name":"${ten_hh}","OnHand":${ton_kho}.0,"ProductAttributes":[],"ProductType":2,"RewardPoint":0,"TradeMarkName":"","Weight":0.0}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    /fp/products    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_hh}    get value from json      ${response.json()}    $.Id
    ${ma_hh}    get value from json      ${response.json()}    $.Code
    ${id_hh}    set variable      ${id_hh}[0]
    ${ma_hh}    set variable      ${ma_hh}[0]
    log to console     Tạo hàng hóa "${ten_hh}" có id "${id_hh}" thành công
    [Return]    ${id_hh}    ${ma_hh}    ${gia_ban}

Xóa hàng hóa trên app
    [Documentation]    TRÊN APP chưa có api get id hàng hóa, nên key này chỉ dùng đc sau khi tạo hh
    [Arguments]    ${id_hh}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    DELETE REQUEST    session1    /fp/products/${id_hh}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    should contain     ${response.json()}     Xóa dữ liệu thành công
    log to console     Xóa dữ liệu thành công
