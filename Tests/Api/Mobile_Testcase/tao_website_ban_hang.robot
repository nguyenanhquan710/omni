*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api_bao_cao_ban_hang.robot
Resource      ../../../Api/Mobile/api_khach_hang.robot
Resource      ../../../Api/Mobile/api_don_hang.robot
Resource      ../../../Api/Mobile/api_man_hinh_tong_quan.robot
Resource      ../../../Api/Mobile/api_thiet_lap_gian_hang.robot
Resource      ../../../Api/Mobile/api_thu_chi.robot
Resource      ../../../Common/Lib/common_keywords.robot
Resource      ../../../Api/api_thietlap.robot

*** Variables ***
${hh_test_don_hang}                 test don hang
${kh_test_don_hang}                 kh test don hang
${sdt_kh_test_don_hang}             0123456789
${hh_test_mykiot}                   Kẹo chipchip

*** Test Cases ***
[Đồng bộ đơn hàng] Đơn hàng đủ thông tin Khách hàng
    [Tags]    KOL-14994     smoke     api-mobile    free
    Tạo đơn hàng và xác nhận thông tin người mua tại tab địa chỉ nhận hàng       ${hh_test_don_hang}

[Đồng bộ đơn hàng] Đơn hàng có Khách hàng trùng SDT với KH KO
    [Tags]    KOL-14995     smoke     api-mobile    free
    Tạo đơn hàng và xác nhận thông tin người mua tại tab địa chỉ nhận hàng       ${hh_test_don_hang}        ${sdt_kh_test_don_hang}

[Đồng bộ đơn hàng] Đơn hàng có Khách hàng không trùng SDT với KH KO
    [Tags]    KOL-14996     smoke     api-mobile    free
    Tạo đơn hàng và xác nhận thông tin người mua tại tab địa chỉ nhận hàng       ${hh_test_don_hang}
    Kiểm tra khách hàng được tạo mới qua đơn hàng trên My Kiot                   ${sdt}

[Đồng bộ đơn hàng] Đơn hàng có nhiều hàng hóa
    [Tags]    KOL-14999     smoke     api-mobile    free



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
    ${info}    create dictionary
    ...    ten_kh=${ten_kh}[0]
    ...    dien_thoai=${sdt}
    ...    id_don_hang=${id_don_hang}[0]
    [Return]    ${info}

Tạo đơn hàng và xác nhận thông tin người mua tại tab địa chỉ nhận hàng
    [Arguments]     ${productName}      ${sdt_kh}=no
    ${info}    Tạo đơn hàng trên website có thông tin khách hàng mới tạo     ${productName}      ${sdt_kh}
    ${ten_kh}       get from dictionary    ${info}      ten_kh
    ${sdt}          get from dictionary    ${info}      dien_thoai
    ${id_don_hang}  get from dictionary    ${info}      id_don_hang
    set test variable   ${sdt}    ${sdt}
    ${response}     Get thông tin đơn hàng theo id      ${id_don_hang}
    ${contact_number}    get value from json     ${response.json()}    $..ContactNumber
    ${customer_name}     get value from json     ${response.json()}    $..Customer.Name
    should be equal as strings    ${contact_number}[0]      ${sdt}
    should be equal as strings    ${customer_name}[0]      ${ten_kh}

Kiểm tra khách hàng được tạo mới qua đơn hàng trên My Kiot
    [Arguments]    ${sdt}
    ${cus_inf}    Get thông tin KH theo số điện thoại     ${sdt}
    ${cus_id}     set variable    ${cus_inf}[0]
    should not be equal    ${cus_id}        0

Tạo đơn hàng có nhiều hàng hóa trên website
    [Arguments]     @{list_productName}      ${sdt_kh}=no
    ${data_item_id}        Create List
    ${data_item_giaban}    Create List
    ${lenght}    get length    ${list_productName}
    FOR    ${i}    IN RANGE    ${lenght}
        ${id_hang_hoa}      Get ID hàng hóa theo tên hàng hóa       ${list_productName}
        append to list      ${data_item_id}         ${id_hang_hoa}
        Get thông tin hàng hóa trên app             ${id_hang_hoa}
        append to list      ${data_item_giaban}     ${gia_ban}
    END
    ${sdt_random}    generate random string         7    [NUMBERS]
    ${sdt_random}   catenate    090${sdt_random}
    ${sdt}      set variable if     '${sdt_kh}'=='no'       ${sdt_random}       ${sdt_kh}
    ${ten_kh}    generate random string      4    [NUMBERS]abcdef
    ${ten_kh}    catenate     KHMK${ten_kh}
    log    ${ten_kh}
    ${data_item}      Create List
    FOR    ${index}      IN RANGE    ${length}
         Append To List     ${data_item}     {"OrderItemId":"","Sku":"${list_sku_san_pham[${index}]}","ShippingType":"dropshipping","Status":"${oder_status}","ShipmentProvider":"","VoucherSeller":"${VoucherSeller}"}
    END
    Log     ${data_item}
    ${data_item}    Convert List to String    ${data_item}
    ${body}     catenate      {"branchId":"${BranchId_Web}","description":"","retailer":"","retailerId":"${RetailerId_Web}","method":"CASH","orderDelivery":{"receiver":"${ten_kh}","contactNumber":"${sdt}","address":"","LocationName":"","WardName":""},"orderDetails":[{"productId":1003449502,"productName":"test don hang","quantity":1,"price":1000,"note":""},{"productId":1003314109,"productName":"Kẹo chipchip","quantity":1,"price":20000,"note":""}],"platform":"ko"}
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

