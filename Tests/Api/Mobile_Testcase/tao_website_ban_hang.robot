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

*** Variables ***
${hh_test_don_hang}                 test don hang

*** Test Cases ***
[Đồng bộ đơn hàng] Đơn hàng đủ thông tin Khách hàng
    [Tags]    KOL-14994
    Tạo đơn hàng trên website có thông tin khách hàng mới tạo       ${hh_test_don_hang}

*** Keywords ***
Tạo đơn hàng trên website có thông tin khách hàng mới tạo
    [Arguments]     ${productName}
    ${id_hang_hoa}      Get ID hàng hóa theo tên hàng hóa       ${productName}
    Get thông tin hàng hóa trên app             ${id_hang_hoa}
    ${sdt}    generate random string         7    [NUMBERS]
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${ten_hh}    catenate     KHMK${ten_hh}
    log    ${ten_hh}
    ${body}    catenate    {"branchId":"${BranchId_Web}","description":"","retailer":"","retailerId":"${RetailerId_Web}","method":"CASH","orderDelivery":{"receiver":"${ten_hh}","contactNumber":"090${sdt}","address":"","LocationName":"","WardName":""},"orderDetails":[{"productId":"${id_hang_hoa}","productName":"${productName}","quantity":1,"price":${gia_ban},"note":""}],"platform":"ko"}
    log    ${body}
    ${headers}    Create Dictionary        Content-Type=application/json     accept=application/json, text/plain, */*
    log    ${headers}
    Create Session    session1    ${Web_URL}     headers=${headers}     verify=False   timeout=${timeout}     max_retries=${max_retries}
    ${response}    requestslibrary.post request     session1    /v1/ko/consumer/create-order   data=${body}
    log    ${response.json()}
    Should Be Equal As Strings    ${response.status_code}    200
