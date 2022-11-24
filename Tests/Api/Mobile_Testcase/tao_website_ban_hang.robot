*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api_bao_cao_ban_hang.robot
Resource      ../../../Api/Mobile/api_khach_hang.robot
Resource      ../../../Api/Mobile/api_don_hang.robot
Resource      ../../../Api/Mobile/api_mykiot.robot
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
    [Tags]    KOL-15033     smoke     api-mobile    free
    Tạo đơn hàng trên website Mykiot        ${hh_test_don_hang}
    Kiểm tra đơn đồng bộ về KO sẽ là tắt giao hàng      1002317153

*** Keywords ***
Tạo đơn hàng trên website Mykiot
    [Arguments]     ${productName}      ${sdt_kh}=no
    ${info}     Tạo đơn hàng trên website có thông tin khách hàng mới tạo       ${productName}      ${sdt_kh}
    ${id_don_hang}  get from dictionary    ${info}      id_don_hang
    set test variable    ${id_don_hang}    ${id_don_hang}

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

Kiểm tra đơn đồng bộ về KO sẽ là tắt giao hàng
    [Arguments]    ${id_don_hang}
    ${response}     Get thông tin đơn hàng theo id     ${id_don_hang}
    ${InvoiceDelivery}      get value from json    ${response.json()}       $..InvoiceDelivery
    should be empty         ${InvoiceDelivery}