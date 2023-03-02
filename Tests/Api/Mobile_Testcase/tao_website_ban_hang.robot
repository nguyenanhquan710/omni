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
${hh_don_vi_tinh_phan_loai}         Hàng có đơn vị tính và phân loại
${hh_co_nhieu_don_vi_tinh}          Hàng có nhiều đơn vị tính
${hh_co_nhieu_phan_loai}            Hàng có nhiều phân loại
${hh_nhom_hang_nhieu_cap}           Hàng hóa có nhóm hàng nhiều cấp
${ten_hh_co_anh}                    hh co anh
${hh_nhieu_thuoc_tinh}              hh nhieu thuoc tinh
${hh_don_vi_tinh}                   hàng đơn vị tính 1
@{list_productName}                 test don hang           Kẹo chipchip

*** Test Cases ***
[Đồng bộ hàng hóa] Hàng có cả đơn vị tính + phân loại
#    [Tags]    KOL-14983     smoke    system     api-mobile    free
    Tạo mới hàng hóa đơn vị tính + phân loại         ${hh_don_vi_tinh_phan_loai}      auto_test
    Kiểm tra thông tin hàng hóa có đơn vị tính và phân loại trên mykiot            ${ten_hang_hoa}
    [Teardown]     run keyword and ignore error      Xóa hàng hóa trên app     ${id_hh}

[Đồng bộ hàng hóa] Hàng hóa có nhiều đơn vị quy đổi
#    [Tags]    KOL-14976     smoke    system     api-mobile    free
    Tạo mới hàng hóa có nhiều đơn vị tính           ${hh_co_nhieu_don_vi_tinh}        auto_test
    Kiểm tra thông tin hàng hóa có nhiều đơn vị tính trên mykiot       ${ten_hang_hoa}
    [Teardown]     run keyword and ignore error      Xóa hàng hóa trên app     ${id_hh}

[Đồng bộ hàng hóa] Hàng hóa có nhiều Phân loại hàng
#    [Tags]    KOL-14971     smoke    system     api-mobile    free
    Tạo mới hàng hóa có nhiều phân loại             ${hh_co_nhieu_phan_loai}        auto_test
    Kiểm tra thông tin hàng hóa có nhiều phân loại trên mykiot         ${ten_hang_hoa}
    [Teardown]     run keyword and ignore error      Xóa nhiều hàng hóa trên app     ${id_hh}

[Đồng bộ danh mục hàng hóa] Gian hàng có nhóm cấp 1, 2, 3
#     [Tags]    KOL-14927     smoke    system     api-mobile    free
     Tạo mới hàng hóa với nhóm hàng nhiều cấp       ${hh_nhom_hang_nhieu_cap}    auto_test     auto cấp 1
     Kiểm tra thông tin nhóm hàng nhiều cấp của hàng hóa trên mykiot     ${ten_hang_hoa}
     [Teardown]     run keyword and ignore error      Xóa hàng hóa trên app     ${id_hh}

[Đồng bộ đơn hàng] Đơn hàng đủ thông tin Khách hàng
    [Tags]    KOL-14994     smoke    system     api-mobile    free
    Tạo đơn hàng và xác nhận thông tin người mua tại tab địa chỉ nhận hàng       ${hh_test_don_hang}

[Đồng bộ đơn hàng] Đơn hàng có Khách hàng trùng SDT với KH KO
    [Tags]    KOL-14995     smoke    system     api-mobile    free
    Tạo đơn hàng và xác nhận thông tin người mua tại tab địa chỉ nhận hàng       ${hh_test_don_hang}        ${sdt_kh_test_don_hang}

[Đồng bộ đơn hàng] Đơn hàng có Khách hàng không trùng SDT với KH KO
    [Tags]    KOL-14996     smoke    system     api-mobile    free
    Tạo đơn hàng và xác nhận thông tin người mua tại tab địa chỉ nhận hàng       ${hh_test_don_hang}
    Kiểm tra khách hàng được tạo mới qua đơn hàng trên My Kiot                   ${sdt}

[Đồng bộ đơn hàng] Đơn hàng có nhiều hàng hóa
    [Tags]    KOL-14999     smoke    system     api-mobile    free
    Tạo đơn hàng có nhiều hàng hóa trên website     @{list_productName}

[Đồng bộ đơn hàng] Đơn hàng có HH có ảnh
    [Tags]    KOL-15003     smoke    system     api-mobile    free
    Tạo đơn hàng có ảnh trên website và kiểm tra đơn đồng bộ về KO có ảnh        ${ten_hh_co_anh}

[Đồng bộ đơn hàng] Đơn hàng có Hàng hóa nhiều Thuộc tính
    [Tags]    KOL-15013     smoke    system     api-mobile    free
    Tạo đơn hàng trên website và kiểm tra đồng bộ đơn hàng thành công        ${hh_nhieu_thuoc_tinh}

[Đồng bộ đơn hàng] Đơn hàng có Hàng hóa nhiều Đơn vị tính
    [Tags]    KOL-15015     smoke    system     api-mobile    free
    Tạo đơn hàng trên website và kiểm tra đồng bộ đơn hàng thành công        ${hh_don_vi_tinh}

[Đồng bộ đơn hàng] Đơn hàng chọn nhận tại cửa hàng
    [Tags]    KOL-15033     smoke    system     api-mobile    free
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

Kiểm tra nhóm hàng KV đã được tạo
    [Arguments]    ${ten_nhom_hang}
    ${id_nhom_hang}    Get ID nhóm hàng theo tên    ${ten_nhom_hang}
    run keyword if    '${id_nhom_hang}'=='0'    Tạo nhóm hàng     ${ten_nhom_hang}

Kiểm tra nhóm hàng có nhiều cấp đã được tạo
    [Arguments]     ${ten_nhom_hang_cha}     ${ten_nhom_hang_con}
    ${id_nhom_hang_con}    Get ID nhóm hàng con theo tên và ID nhóm hàng cha     ${ten_nhom_hang_cha}     ${ten_nhom_hang_con}
    run keyword if    '${id_nhom_hang_con}'=='0'   Tạo nhóm hàng có nhiều cấp    ${id_nhom_hang_cha}     ${ten_nhom_hang_con}

Tạo mới hàng hóa đơn vị tính + phân loại
    [Arguments]     ${ten_hang}     ${nhom_hang}
    ${ten_hang_hoa_random}    generate random string      8     [LETTERS][NUMBERS]
    ${ten_hang_hoa}     catenate       ${ten_hang} ${ten_hang_hoa_random}
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if     '${id_hang_hoa}'!='0'      Xóa hàng hóa trên app       ${id_hang_hoa}
    ${id_hh}     Tạo hàng hóa đơn vị tính + phân loại trên app    ${ten_hang_hoa}    ${nhom_hang}    ma_hh=auto    gia_von=1000    gia_ban=10000    ton_kho=1000
    set test variable    ${ten_hang_hoa}     ${ten_hang_hoa}
    set test variable    ${id_hh}            ${id_hh}

Tạo mới hàng hóa có nhiều đơn vị tính
    [Arguments]     ${ten_hang}     ${nhom_hang}
    ${ten_hang_hoa_random}    generate random string      8     [LETTERS][NUMBERS]
    ${ten_hang_hoa}     catenate       ${ten_hang} ${ten_hang_hoa_random}
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if     '${id_hang_hoa}'!='0'      Xóa hàng hóa trên app       ${id_hang_hoa}
    ${id_hh}    Tạo hàng hóa có nhiều đơn vị tính trên app       ${ten_hang_hoa}    ${nhom_hang}    ma_hh=auto    gia_von=1000    gia_ban=10000    ton_kho=1000
    set test variable    ${ten_hang_hoa}     ${ten_hang_hoa}
    set test variable    ${id_hh}            ${id_hh}

Tạo mới hàng hóa có nhiều phân loại
    [Arguments]     ${ten_hang}     ${nhom_hang}
    ${ten_hang_hoa_random}    generate random string      8     [LETTERS][NUMBERS]
    ${ten_hang_hoa}     catenate       ${ten_hang} ${ten_hang_hoa_random}
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if     '${id_hang_hoa}'!='0'      Xóa hàng hóa trên app       ${id_hang_hoa}
    ${id_hh}    Tạo hàng hóa có nhiều phân loại hàng trên app     ${ten_hang_hoa}    ${nhom_hang}    ma_hh=auto    gia_von=2000    gia_ban=20000    ton_kho=500
    set test variable    ${ten_hang_hoa}     ${ten_hang_hoa}
    set test variable    ${id_hh}            ${id_hh}

Tạo mới hàng hóa với nhóm hàng nhiều cấp
     [Arguments]    ${ten_hang}    ${ten_nhom_hang_cha}     ${ten_nhom_hang_con}
     ${ten_hang_hoa_random}    generate random string      8     [LETTERS][NUMBERS]
     ${ten_hang_hoa}     catenate       ${ten_hang} ${ten_hang_hoa_random}
     Kiểm tra nhóm hàng có nhiều cấp đã được tạo        ${ten_nhom_hang_cha}     ${ten_nhom_hang_con}
     ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
     run keyword if     '${id_hang_hoa}'!='0'      Xóa hàng hóa trên app       ${id_hang_hoa}
     ${id_hh}    Tạo hàng hóa với nhóm hàng con trên app   ${ten_hang_hoa}    ${ten_nhom_hang_cha}     ${ten_nhom_hang_con}   ma_hh=auto    gia_von=2000    gia_ban=20000    ton_kho=500
     set test variable    ${ten_hang_hoa}     ${ten_hang_hoa}
     set test variable    ${id_hh}            ${id_hh}

Kiểm tra thông tin hàng hóa có đơn vị tính và phân loại trên mykiot
    [Arguments]         ${ten_hang_hoa}
    ${info}     wait until keyword succeeds          ${retry}x    ${retry_interval}        Get thông tin hàng hóa theo tên hàng      ${ten_hang_hoa}
    ${gia_ban_hh}        get from dictionary    ${info}     gia_ban_hh_mykiot
    should be equal as strings     ${gia_ban_hh}       10000
    ${ton_kho_hh}        get from dictionary    ${info}     ton_kho_hh_mykiot
    should be equal as strings     ${ton_kho_hh}       1000
    ${phan_loai_1_hh}    get from dictionary    ${info}     phan_loai_1_hh_mykiot
    ${phan_loai_1_hh}    set variable if        ${phan_loai_1_hh}     ${phan_loai_1_hh}[0]
    ${phan_loai_hh}      set variable if        ${phan_loai_1_hh}     ${phan_loai_1_hh}[0]
    should be equal as strings     ${phan_loai_hh}     đỏ
    ${don_vi_tinh_hh}     get from dictionary   ${info}     don_vi_tinh_hh_mykiot
    ${don_vi_tinh_hh}     set variable if       ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[0]
    ${don_vi_tinh_hh}     set variable if       ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[0]
    should be equal as strings     ${don_vi_tinh_hh}    gói

Xóa nhiều hàng hóa trên app
    [Arguments]    ${id_hh}
    ${lenght}     get length    ${id_hh}
    FOR   ${index}    IN RANGE     ${lenght}
    Xóa hàng hóa trên app     ${id_hh}[${index}]
    END

Kiểm tra thông tin hàng hóa có nhiều đơn vị tính trên mykiot
    [Arguments]         ${ten_hang_hoa}
    ${info}     wait until keyword succeeds        ${retry}x    ${retry_interval}        Get thông tin hàng hóa theo tên hàng      ${ten_hang_hoa}
    ${don_vi_tinh_hh}     get from dictionary      ${info}     don_vi_tinh_hh_mykiot
    ${don_vi_tinh_hh}     set variable if     ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[0]
    ${don_vi_tinh1}       set variable if     ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[0]
    should be equal as strings     ${don_vi_tinh1}    hộp
    ${don_vi_tinh2}       set variable if     ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[1]
    should be equal as strings     ${don_vi_tinh2}    thùng
    ${don_vi_tinh3}       set variable if     ${don_vi_tinh_hh}     ${don_vi_tinh_hh}[2]
    should be equal as strings     ${don_vi_tinh3}    cái

Kiểm tra thông tin hàng hóa có nhiều phân loại trên mykiot
    [Arguments]         ${ten_hang_hoa}
    ${info}     wait until keyword succeeds        ${retry}x    ${retry_interval}        Get thông tin hàng hóa theo tên hàng      ${ten_hang_hoa}
    ${phan_loai_1_hh}       get from dictionary         ${info}   phan_loai_1_hh_mykiot
    ${phan_loai_1_hh}       set variable if     ${phan_loai_1_hh}   ${phan_loai_1_hh}[0]
    ${phan_loai_1_hh_1}     set variable if     ${phan_loai_1_hh}   ${phan_loai_1_hh}[0]
    should be equal as strings    ${phan_loai_1_hh_1}     đỏ
    ${phan_loai_1_hh_2}     set variable if     ${phan_loai_1_hh}   ${phan_loai_1_hh}[1]
    should be equal as strings    ${phan_loai_1_hh_2}     xanh
    ${phan_loai_2_hh}       get from dictionary         ${info}   phan_loai_2_hh_mykiot
    ${phan_loai_2_hh}       set variable if     ${phan_loai_2_hh}   ${phan_loai_2_hh}[0]
    ${phan_loai_2_hh_1}     set variable if     ${phan_loai_2_hh}   ${phan_loai_2_hh}[0]
    should be equal as strings    ${phan_loai_2_hh_1}     M
    ${phan_loai_2_hh_2}       set variable if     ${phan_loai_2_hh}   ${phan_loai_2_hh}[1]
    should be equal as strings    ${phan_loai_2_hh_2}     S

Kiểm tra thông tin nhóm hàng nhiều cấp của hàng hóa trên mykiot
    [Arguments]         ${ten_hang_hoa}
    ${info}     wait until keyword succeeds        ${retry}x    ${retry_interval}        Get thông tin hàng hóa theo tên hàng      ${ten_hang_hoa}
    ${handler_id_hh}    get from dictionary        ${info}      handler_id_hh_mykiot
    ${categories}       Get chi tiết hàng hóa trên mykiot       ${ten_hang_hoa}
    ${nhom_hang_cha}    set variable if       ${categories}     ${categories}[1]
    should be equal as strings       ${nhom_hang_cha}     auto_test
    ${nhom_hang_con}    set variable if       ${categories}     ${categories}[0]
    should be equal as strings       ${nhom_hang_con}     auto cấp 1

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
