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
${ten_hh_co_anh}                    hh co anh
${hh_nhieu_thuoc_tinh}              hh nhieu thuoc tinh
${hh_don_vi_tinh}                   hàng đơn vị tính 1
@{list_productName}                 test don hang           Kẹo chipchip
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
    Tạo đơn hàng có nhiều hàng hóa trên website     @{list_productName}

[Đồng bộ đơn hàng] Đơn hàng có HH có ảnh
    [Tags]    KOL-15003     smoke     api-mobile    free
    Tạo đơn hàng có ảnh trên website và kiểm tra đơn đồng bộ về KO có ảnh        ${ten_hh_co_anh}

[Đồng bộ đơn hàng] Đơn hàng có Hàng hóa nhiều Thuộc tính
    [Tags]    KOL-15013     smoke     api-mobile    free
    Tạo đơn hàng trên website và kiểm tra đồng bộ đơn hàng thành công        ${hh_nhieu_thuoc_tinh}

[Đồng bộ đơn hàng] Đơn hàng có Hàng hóa nhiều Đơn vị tính
    [Tags]    KOL-15015     smoke     api-mobile    free
    Tạo đơn hàng trên website và kiểm tra đồng bộ đơn hàng thành công        ${hh_don_vi_tinh}

[Đồng bộ đơn hàng] Đơn hàng chọn nhận tại cửa hàng
    [Tags]    KOL-15035     smoke     api-mobile    free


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

Tạo đơn hàng có ảnh trên website và kiểm tra đơn đồng bộ về KO có ảnh
    [Arguments]     ${productName}      ${sdt_kh}=no
    ${info}    Tạo đơn hàng trên website có thông tin khách hàng mới tạo     ${productName}      ${sdt_kh}
    ${ten_kh}       get from dictionary    ${info}      ten_kh
    ${sdt}          get from dictionary    ${info}      dien_thoai
    ${id_don_hang}  get from dictionary    ${info}      id_don_hang
    ${response}     Get thông tin đơn hàng theo id      ${id_don_hang}
    ${image}        get value from json     ${response.json()}    $..Image
    should contain    ${image}[0]       .jpeg

Tạo đơn hàng trên website và kiểm tra đồng bộ đơn hàng thành công
    [Arguments]    ${productName}      ${sdt_kh}=no
    ${info}     Tạo đơn hàng trên website có thông tin khách hàng mới tạo    ${productName}      ${sdt_kh}
    ${ten_kh}       get from dictionary    ${info}      ten_kh
    ${sdt}          get from dictionary    ${info}      dien_thoai
    ${id_don_hang}  get from dictionary    ${info}      id_don_hang
    ${ten_hh}     get from dictionary    ${info}      ten_hh
    ${response}     Get thông tin đơn hàng theo id      ${id_don_hang}
    ${contact_number}    get value from json     ${response.json()}    $..ContactNumber
    ${customer_name}     get value from json     ${response.json()}    $..Customer.Name
    ${ten_hang_hoa}      get value from json     ${response.json()}    $..ProductName
    should be equal as strings    ${contact_number}[0]     ${sdt}
    should be equal as strings    ${customer_name}[0]      ${ten_kh}
    should be equal as strings    ${ten_hang_hoa}[0]       ${ten_hh}

Tạo đơn hàng website và kiểm tra đơn đồng bộ về KO sẽ là tắt giao hàng
    [Arguments]    ${productName}      ${sdt_kh}=no
    ${info}     Tạo đơn hàng trên website có thông tin khách hàng mới tạo    ${productName}      ${sdt_kh}
    ${ten_kh}       get from dictionary    ${info}      ten_kh
    ${sdt}          get from dictionary    ${info}      dien_thoai
    ${id_don_hang}  get from dictionary    ${info}      id_don_hang
    ${ten_hh}     get from dictionary    ${info}      ten_hh
    ${response}     Get thông tin đơn hàng theo id      ${id_don_hang}
    ${contact_number}    get value from json     ${response.json()}    $..ContactNumber
    ${customer_name}     get value from json     ${response.json()}    $..Customer.Name
    ${ten_hang_hoa}      get value from json     ${response.json()}    $..ProductName
    should be equal as strings    ${contact_number}[0]     ${sdt}
    should be equal as strings    ${customer_name}[0]      ${ten_kh}
    should be equal as strings    ${ten_hang_hoa}[0]       ${ten_hh}
