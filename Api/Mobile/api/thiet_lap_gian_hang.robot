*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           BuiltIn
Library           DateTime
Resource          ../../../Resources/Environment_Data/Env_Product/${env}.robot
Library          ../../../Common/Lib/url_encode.py
Resource          api_dang_nhap.robot
*** Variables ***
*** Keywords ***
Chỉnh sửa nội dung thông tin gian hàng qua API
    [Arguments]     ${ten_gian_hang}    ${dien_thoai}    ${dia_chi}
    ${bearer}    get bearer token from app    ${Retailer}    ${UserName}    ${pass_word}

    ${body}    set variable    {"Product":{"AllowsSale":true,"BasePrice":${gia_ban}.0,"CategoryId":${CategoryId},"Code":"${ma_hh}","Cost":${gia_von}.0,"Description":"","HasVariants":false,"Id":0,"IsBatchExpireControl":false,"IsLotSerialControl":false,"IsMedicineProduct":false,"IsRewardPoint":true,"IsTimeType":false,"IsTopping":false,"MaxQuantity":9.99999999E8,"MinQuantity":0.0,"Name":"${ten_hh}","OnHand":${ton_kho}.0,"ProductAttributes":[],"ProductType":2,"RewardPoint":0,"TradeMarkName":"","Weight":0.0}}
    log    ${body}
    ${headers}    Create Dictionary    Retailer=${Retailer}    Authorization=${bearer}    content-type=application/json; charset=utf-8
    Create Session    session1    ${Endpoint_mobile}    headers=${headers}    verify=True
    ${response}    post request    session1    /fp/products    data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
    ${id_hh}    get value from json      ${response.json()}    $.Id