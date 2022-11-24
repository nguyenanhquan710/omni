*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           Collections
Library           BuiltIn
Resource          api_dang_nhap.robot
Resource          ../api_access.robot

*** Variables ***
${URI_get_product}      /v1/ko/consumer/theme/storefront/${RetailerId_Web}/${BranchId_Web}/_all

*** Keywords ***
Get thông tin hàng hóa theo tên hàng
    [Arguments]        ${ten_hang}
    ${ten_hang_hoa_random}    generate random string      8     [LETTERS][NUMBERS]
    ${ten_hang_hoa}     catenate       ${ten_hang}${ten_hang_hoa_random}
    ${headers}    Create dictionary       Content-Type=application/json     accept=application/json, text/plain, */*
    ${body}       catenate     { "handler_id": "${handler_id} ", "text_search": "${ten_hang_hoa}", "from": 0, "size": 10 }
    log     ${body}
    Create session      lolo     ${Web_URL}        headers=${headers}
    ${respons}    Post request        lolo     ${URI_get_product}    data=${body}
    log     ${respons.json()}
    log     ${respons.status_code}
    log     ${respons.text}
    should be equal as strings        ${respons.status_code}      200
    should contain                    ${respons.text}             ${ten_hang_hoa}
    ${gia_ban}      get data from response json      ${respons.json()}      $..products[?(@.name == '${ten_hang_hoa}')].price
    ${ton_kho}      get data from response json      ${respons.json()}      $..products[?(@.name == '${ten_hang_hoa}')].on_hand
    ${thuoc_tinh}   get data from response json      ${respons.json()}      $..products[?(@.name == '${ten_hang_hoa}')].ref_attributes..value
    ${don_vi_tinh}  get value from json              ${respons.json()}      $..products[?(@.name == '${ten_hang_hoa}')].ref_attributes[?(@.name=='Đơn vị')].options
    ${info}    Create dictionary
    ...     gia_ban_hh_mykiot=${gia_ban}
    ...     ton_kho_hh_mykiot=${ton_kho}
    ...     thuoc_tinh_hh_mykiot=${thuoc_tinh}
    ...     don_vi_tinh_hh_mykiot=${don_vi_tinh}
    [Return]    ${info}