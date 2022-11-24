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
Resource      ../../../Api/Mobile/api_mykiot.robot

*** Variables ***
${hh_test_don_hang}                 test don hang
${kh_test_don_hang}                 kh test don hang
${sdt_kh_test_don_hang}             0123456789
${hh_test_mykiot}                   Kẹo chipchip
${hh_don_vi_tinh_phan_loai}         Hàng có đơn vị tính và phân loại
${hh_co_nhieu_don_vi_tinh}          Hàng có nhiều đơn vị tính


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

[Đồng bộ hàng hóa] Hàng có cả đơn vị tính + phân loại
    [Tags]    KOL-14983     smoke     api-mobile    free
    Tạo mới hàng hóa đơn vị tính + phân loại         ${hh_don_vi_tinh_phan_loai}      auto_test
    Kiểm tra thông tin hàng hóa có đơn vị tính và phân loại trên mykiot             ${ten_hang_hoa}

[Đồng bộ hàng hóa] Hàng hóa có nhiều đơn vị quy đổi
    [Tags]    KOL-14976     smoke     api-mobile    free
    Tạo mới hàng hóa có nhiều đơn vị tính           ${hh_co_nhieu_don_vi_tinh}        auto_test
    Kiểm tra thông tin hàng hóa có nhiều đơn vị tính trên mykiot       ${ten_hang_hoa}

[Đồng bộ hàng hóa] Hàng hóa có nhiều Phân loại hàng
    [Tags]    KOL-14971     smoke     api-mobile    free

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

Kiểm tra nhóm hàng KV đã được tạo
    [Arguments]    ${ten_nhom_hang}
    ${id_nhom_hang}    Get ID nhóm hàng theo tên    ${ten_nhom_hang}
    run keyword if    '${id_nhom_hang}'=='0'    Tạo nhóm hàng     ${ten_nhom_hang}

Tạo mới hàng hóa đơn vị tính + phân loại
    [Arguments]     ${ten_hang}     ${nhom_hang}
    ${ten_hang_hoa_random}    generate random string      8     [LETTERS][NUMBERS]
    ${ten_hang_hoa}     catenate       ${ten_hang}${ten_hang_hoa_random}
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if     '${id_hang_hoa}'!='0'      Xóa hàng hóa trên app       ${id_hang_hoa}
    Tạo hàng hóa đơn vị tính + phân loại trên app    ${ten_hang_hoa}    ${nhom_hang}    ma_hh=auto    gia_von=1000    gia_ban=10000    ton_kho=1000
    set test variable    ${ten_hang_hoa}     ${ten_hang_hoa}

Tạo mới hàng hóa có nhiều đơn vị tính
    [Arguments]     ${ten_hang}     ${nhom_hang}
    ${ten_hang_hoa_random}    generate random string      8     [LETTERS][NUMBERS]
    ${ten_hang_hoa}     catenate       ${ten_hang}${ten_hang_hoa_random}
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if     '${id_hang_hoa}'!='0'      Xóa hàng hóa trên app       ${id_hang_hoa}
    Tạo hàng hóa có nhiều đơn vị tính trên app       ${ten_hang_hoa}    ${nhom_hang}    ma_hh=auto    gia_von=1000    gia_ban=10000    ton_kho=1000
    set test variable    ${ten_hang_hoa}     ${ten_hang_hoa}

Kiểm tra thông tin hàng hóa có đơn vị tính và phân loại trên mykiot
    [Arguments]         ${ten_hang_hoa}
    ${info}     wait until keyword succeeds          ${retry}x    ${retry_interval}        Get thông tin hàng hóa theo tên hàng      ${ten_hang_hoa}
    ${gia_ban_hh}      get from dictionary     ${info}     gia_ban_hh_mykiot
    should be equal as strings     ${gia_ban_hh}       10000
    ${ton_kho_hh}      get from dictionary     ${info}     ton_kho_hh_mykiot
    should be equal as strings     ${ton_kho_hh}       1000
    ${thuoc_tinh_hh}   get from dictionary     ${info}     thuoc_tinh_hh_mykiot
    should be equal as strings     ${thuoc_tinh_hh}     đỏ
    ${don_vi_tinh_hh}  get from dictionary     ${info}     don_vi_tinh_hh_mykiot
    ${don_vi_tinh_hh}     set variable if     ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[0]
    ${don_vi_tinh_hh}     set variable if     ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[1]
    should be equal as strings     ${don_vi_tinh_hh}    gói

Kiểm tra thông tin hàng hóa có nhiều đơn vị tính trên mykiot
    [Arguments]         ${ten_hang_hoa}
    ${info}     wait until keyword succeeds        ${retry}x    ${retry_interval}        Get thông tin hàng hóa theo tên hàng      ${ten_hang_hoa}
    ${don_vi_tinh_hh}     get from dictionary         ${info}     don_vi_tinh_hh_mykiot
    ${don_vi_tinh_hh}     set variable if     ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[0]
    ${don_vi_tinh1}     set variable if     ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[0]
    should be equal as strings     ${don_vi_tinh1}    hộp
    ${don_vi_tinh2}     set variable if     ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[1]
    should be equal as strings     ${don_vi_tinh2}    thùng
    ${don_vi_tinh3}     set variable if     ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[2]
    should be equal as strings     ${don_vi_tinh3}    cái



