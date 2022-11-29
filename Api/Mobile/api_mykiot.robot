*** Settings ***
Library           JSONLibrary
Library           RequestsLibrary
Library           String
Library           StringFormat
Library           Collections
Library           BuiltIn
Resource          api_hang_hoa.robot
Resource          api_dang_nhap.robot
Resource          ../api_access.robot
Resource          ../../Resources/Environment_Data/Env_Product/${env}.robot


*** Variables ***
${URI_get_product}           /v1/ko/consumer/theme/storefront/${RetailerId_Web}/${BranchId_Web}/_all

*** Keywords ***
Get thông tin hàng hóa theo tên hàng
    [Arguments]        ${ten_hang_hoa}
    ${headers}    Create dictionary       Content-Type=application/json     accept=application/json, text/plain, */*
    ${body}       catenate     { "handler_id": "${handler_id_search}", "text_search": "${ten_hang_hoa}" }
    log     ${body}
    Create session      lolo     ${Web_URL}        headers=${headers}
    ${respons}    Post request        lolo     ${URI_get_product}    data=${body}
    log     ${respons.json()}
    log     ${respons.status_code}
    log     ${respons.text}
    should be equal as strings        ${respons.status_code}      200
    should contain                    ${respons.text}             ${ten_hang_hoa}
    ${gia_ban}          get data from response json      ${respons.json()}      $..products[?(@.name == '${ten_hang_hoa}')].price
    ${ton_kho}          get data from response json      ${respons.json()}      $..products[?(@.name == '${ten_hang_hoa}')].on_hand
    ${phan_loai_1}      get value from json      ${respons.json()}      $..products[?(@.name == '${ten_hang_hoa}')].ref_attributes[?(@.name == 'MÀU')].options
    ${phan_loai_2}      get value from json      ${respons.json()}      $..products[?(@.name == '${ten_hang_hoa}')].ref_attributes[?(@.name == 'SIZE')].options
    ${don_vi_tinh}      get value from json      ${respons.json()}      $..products[?(@.name == '${ten_hang_hoa}')].ref_attributes[?(@.name == 'Đơn vị')].options
    ${handler_id_hh}    get data from response json      ${respons.json()}       $..products[?(@.name == '${ten_hang_hoa}')].handlers[?(@.code == 'product_detail')].params.handler_id
    ${info}    Create dictionary
    ...     handler_id_hh_mykiot=${handler_id_hh}
    ...     gia_ban_hh_mykiot=${gia_ban}
    ...     ton_kho_hh_mykiot=${ton_kho}
    ...     phan_loai_1_hh_mykiot=${phan_loai_1}
    ...     phan_loai_2_hh_mykiot=${phan_loai_2}
    ...     don_vi_tinh_hh_mykiot=${don_vi_tinh}
    [Return]    ${info}

Get chi tiết hàng hóa trên mykiot
    [Arguments]        ${ten_hang_hoa}
    ${info}     wait until keyword succeeds          ${retry}x    ${retry_interval}        Get thông tin hàng hóa theo tên hàng      ${ten_hang_hoa}
    ${handler_id_hh}    get from dictionary     ${info}     handler_id_hh_mykiot
    ${headers}    Create dictionary     content-type=application/json     accept=application/json, text/plain, */*
    ${body}       Catenate    { "page": "detailpage", "handler_id": "${handler_id_hh}", "platform": "kiotonline", "namespace": "${Mykiot_Id} -${BRANCH_ID}" }
    Create session     lolo     ${Web_URL}     headers=${headers}
    ${respons}    Post request     lolo     ${URI_get_product}     data=${body}
    log     ${respons.json()}
    log     ${respons.status_code}
    log     ${respons.text}
    should be equal as strings     ${respons.status_code}     200
    should contain     ${respons.text}      ${ten_hang_hoa}
    ${categories}    get value from json    ${respons.json()}      $..data.categories..name
    [Return]    ${categories}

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