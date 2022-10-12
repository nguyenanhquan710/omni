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
${hh_het_ton_kho}                   test het ton kho
${hh_don_vi_tinh_phan_loai}         hang hoa phan loai
${hh_test_don_hang}                 test don hang
${kh_test_don_hang}                 kh test don hang
${sdt_kh_test_don_hang}             0123456789
*** Test Cases ***
[Đặt hàng - Hàng hóa] HH vượt tồn kho khi đặt hàng / ON thiết lập đặt khi hết tồn kho
    [Tags]    KOL-12910      system    mobile
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_het_ton_kho}       auto_test
    Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng       false
    Get ID hàng hóa theo tên hàng hóa                  ${hh_het_ton_kho}
    Kiểm tra không cho đặt hàng khi vượt tồn kho       ${id_hang_hoa}

[Đặt hàng - Hàng hóa] HH chưa vượt tồn kho khi đặt hàng/ ON thiết lập đặt khi hết tồn
    [Tags]    KOL-12911      smoke    mobile
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_het_ton_kho}       auto_test
    Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng       true
    Get ID hàng hóa theo tên hàng hóa                  ${hh_het_ton_kho}
    Tạo đơn đặt hàng theo id hàng hóa                  ${id_hang_hoa}

[Đặt hàng - Hàng hóa] HH là HH đơn vị tính + phân loại
    [Tags]    KOL-12914      system    mobile
    Kiểm tra hàng hóa đơn vị tính + phân loại đã được tạo       ${hh_don_vi_tinh_phan_loai}     auto_test
    Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng       true
    Get ID hàng hóa theo tên hàng hóa                  ${hh_don_vi_tinh_phan_loai}
    Tạo đơn đặt hàng theo id hàng hóa                  ${id_hang_hoa}

[Đặt hàng - Hàng hóa] HH số lượng bán là số thập phân
    [Tags]    KOL-12915      system    mobile
    Kiểm tra hàng hóa đơn vị tính + phân loại đã được tạo       ${hh_don_vi_tinh_phan_loai}     auto_test
    Get ID hàng hóa theo tên hàng hóa                  ${hh_don_vi_tinh_phan_loai}
    Tạo đơn đặt hàng có số lượng bán là số thập phân   ${id_hang_hoa}       1.5

[Đặt hàng - Hàng hóa] Thêm HH vào đơn hàng
    [Tags]    KOL-12917      system    mobile
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_het_ton_kho}       auto_test
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_test_don_hang}     auto_test
    Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng       true
    Tạo đơn đặt hàng có 2 hàng hóa                     ${hh_het_ton_kho}       ${hh_test_don_hang}

[Đặt hàng - Khách hàng] Khách lẻ
    [Tags]    KOL-12918      system    mobile
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_test_don_hang}     auto_test
    Get ID hàng hóa theo tên hàng hóa                  ${hh_test_don_hang}
    Tạo đơn đặt hàng theo id hàng hóa                  ${id_hang_hoa}

[Đặt hàng - Khách hàng] Gian hàng chưa có khách KO - gán KH tạo mới cho đơn
    [Tags]    KOL-12919      system    mobile
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_test_don_hang}     auto_test
    Get ID hàng hóa theo tên hàng hóa                  ${hh_test_don_hang}
    Tạo đơn đặt hàng với khách hàng tạo mới            ${id_hang_hoa}

[Đặt hàng - Khách hàng] Khách KO đã tồn tại
    [Tags]    KOL-12921      system    mobile
    Kiểm tra khách hàng KV đã tồn tại                       ${sdt_kh_test_don_hang}
    Get ID hàng hóa theo tên hàng hóa                       ${hh_test_don_hang}
    Tạo đơn đặt hàng theo id hàng hóa và id khách hàng      ${id_hang_hoa}               ${cus_id}

[Đặt hàng - Giao hàng] Gian hàng OFF Thiết lập Giao hàng
    [Tags]    KOL-12922     system    mobile
    [Documentation]    Tạo đơn hàng ko có thông tin giao hàng
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn       false
    Get ID hàng hóa theo tên hàng hóa                           ${hh_test_don_hang}
    Tạo đơn đặt hàng theo id hàng hóa                           ${id_hang_hoa}

[Đặt hàng - Giao hàng] Gian hàng OFF Thiết lập Giao hàng - Đơn hàng có giao hàng - Khách lẻ
    [Tags]    KOL-12923     smoke    mobile
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn           false
    Kiểm tra hàng hóa KV đã được tạo                                ${hh_test_don_hang}     auto_test
    Get ID hàng hóa theo tên hàng hóa                               ${hh_test_don_hang}
    Tạo đơn đặt hàng khách lẻ có bật giao hàng theo id hàng hóa     ${id_hang_hoa}

[Đặt hàng - Giao hàng] Gian hàng OFF Thiết lập Giao hàng - Đơn hàng có giao hàng - Khách KO
    [Tags]    KOL-12924     smoke    mobile
    Kiểm tra khách hàng KV đã tồn tại                               ${sdt_kh_test_don_hang}
    Kiểm tra hàng hóa KV đã được tạo                                ${hh_test_don_hang}     auto_test
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn           false
    Tạo đơn đặt hàng có bật giao hàng theo tên hàng hóa và id khách hàng        ${hh_test_don_hang}   ${sdt_kh_test_don_hang}

[Đặt hàng - Giao hàng] Gian hàng OFF Thiết lập Giao hàng - Khách KO - Đơn hàng có giao hàng thay đổi thông tin người nhận
    [Tags]    KOL-12925     system    mobile
    Kiểm tra khách hàng KV đã tồn tại                               ${sdt_kh_test_don_hang}
    Kiểm tra hàng hóa KV đã được tạo                                ${hh_test_don_hang}     auto_test
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn           false
    Tạo đơn đặt hàng có bật giao hàng theo tên hàng hóa và id khách hàng - nhập thông tin giao hàng     ${hh_test_don_hang}   ${sdt_kh_test_don_hang}      ${kh_test_don_hang}

*** Keywords ***
Kiểm tra hàng hóa KV đã được tạo
    [Arguments]     ${ten_hang_hoa}    ${nhom_hang}    ${ma_hh}=auto    ${gia_von}=60000    ${gia_ban}=85000    ${ton_kho}=120
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if    '${id_hang_hoa}'=='0'    Tạo hàng hóa trên app    ${ten_hang_hoa}    ${nhom_hang}    ${ma_hh}    ${gia_von}    ${gia_ban}    ${ton_kho}

Kiểm tra nhóm hàng KV đã được tạo
    [Arguments]    ${ten_nhom_hang}
    ${id_nhom_hang}    Get ID nhóm hàng theo tên    ${ten_nhom_hang}
    run keyword if    '${id_nhom_hang}'=='0'    Tạo nhóm hàng     ${ten_nhom_hang}

Kiểm tra không cho đặt hàng khi vượt tồn kho
    [Arguments]    ${product_id}
    ${status}    ${response.status_code}     ${response.text}    run keyword and ignore error      Tạo đơn đặt hàng theo id hàng hóa   ${product_id}
    Should Be Equal As Strings    ${response.status_code}    420
    Should contains    ${response.text}    test het ton kho: Đặt hàng quá số lượng cho phép

Kiểm tra hàng hóa đơn vị tính + phân loại đã được tạo
    [Arguments]     ${ten_hang_hoa}    ${nhom_hang}    ${ma_hh}=auto    ${gia_von}=1000    ${gia_ban}=10000    ${ton_kho}=1000
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if    '${id_hang_hoa}'=='0'    Tạo hàng hóa đơn vị tính + phân loại trên app    ${ten_hang_hoa}    ${nhom_hang}    ${ma_hh}    ${gia_von}    ${gia_ban}    ${ton_kho}

Tạo đơn đặt hàng với khách hàng tạo mới
    [Arguments]     ${product_id}       ${ten_kh}=random     ${dien_thoai}=random    ${dia_chi}=1A Yết Kiêu
    ${cus_inf}      Tạo khách hàng      ${ten_kh}       ${dien_thoai}    ${dia_chi}
    ${cus_id}       set variable        ${cus_inf}[0]
    Tạo đơn đặt hàng theo id hàng hóa và id khách hàng      ${product_id}       ${cus_id}

Kiểm tra khách hàng KV đã tồn tại
    [Arguments]    ${sdt_kh}      ${ten_kh}=kh test don hang
    ${check}    ${cus_id}   run keyword and return status    Get ID Khách hàng theo số điện thoại Kh     ${sdt_kh}
    set test variable    ${cus_id}      ${cus_id}[0]
    run keyword if    '${check}'=='False'    Tạo khách hàng       ${ten_kh}        ${sdt_kh}
