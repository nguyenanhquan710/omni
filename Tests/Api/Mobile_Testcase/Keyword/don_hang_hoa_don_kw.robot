*** Settings ***
Library       String
Library       DateTime
Resource      ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../../Api/Mobile/api_bao_cao_ban_hang.robot
Resource      ../../../../Api/Mobile/api_khach_hang.robot
Resource      ../../../../Api/Mobile/api_don_hang.robot
Resource      ../../../../Api/Mobile/api_man_hinh_tong_quan.robot
Resource      ../../../../Api/Mobile/api_thiet_lap_gian_hang.robot
Resource      ../../../../Api/Mobile/api_thu_chi.robot
Resource      ../../../../Common/Lib/common_keywords.robot
Resource      ../../../../Common/Lib/common_keywords.robot

*** Variables ***
${hh_het_ton_kho}                   test het ton kho
${hh_don_vi_tinh_phan_loai}         hang hoa phan loai
${hh_test_don_hang}                 test don hang
${kh_test_don_hang}                 kh test don hang
${sdt_kh_test_don_hang}             0123456789

*** Keywords ***
So sánh công nợ của khách hàng sau khi đặt hàng
    [Arguments]     ${sdt_kh}    ${cong_no_truoc}    ${check_num}
    ${cong_no_sau}    get công nợ của khách hàng theo sdt     ${sdt_kh}
    ${check}    evaluate     ${cong_no_sau}-${cong_no_truoc}
    should be equal as numbers     ${check}      ${check_num}

Kiểm tra thông tin đơn hàng
    [Arguments]     ${id_don_hang}    @{check_msg}
    ${resp}    Get thông tin đơn hàng theo id     ${id_don_hang}
    should contains     ${resp.text}     @{check_msg}

Lấy thông tin đơn đặt hàng vừa tạo
    ${resp}    Lấy đơn đặt hàng trên màn hình đặt hàng
    set test variable     ${id_don_hang}      ${resp.json()['Data'][1]['Id']}
    set test variable     ${ma_don_hang}      ${resp.json()['Data'][1]['Code']}

Kiểm tra hàng hóa KV đã được tạo
    [Arguments]     ${ten_hang_hoa}    ${nhom_hang}
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if    '${id_hang_hoa}'=='0'    Tạo hàng hóa trên app    ${ten_hang_hoa}    ${nhom_hang}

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
    ${check}    ${cus_id}   run keyword and ignore error     Get ID Khách hàng theo số điện thoại Kh     ${sdt_kh}
    set test variable    ${cus_id}      ${cus_id}[0]
    run keyword if    '${check}'=='False'    Tạo khách hàng       ${ten_kh}        ${sdt_kh}

Tạo hóa đơn thanh toán với khách hàng tạo mới
    [Arguments]     ${product_name}       ${ten_kh}=random     ${dien_thoai}=random    ${dia_chi}=1A Yết Kiêu
    ${cus_inf}      Tạo khách hàng      ${ten_kh}       ${dien_thoai}    ${dia_chi}
    ${cus_id}       set variable        ${cus_inf}[0]
    Tạo đơn hàng thanh toán có bật giao hàng theo tên hàng hóa và id khách hàng      ${product_name}    ${dien_thoai}    ${ten_kh}

Kiểm tra không tạo được hóa đơn khi giảm giá đơn hàng VND với số tiền thập phân
    [Arguments]    ${ten_hang_hoa}      ${gia_giam}
    ${check}    ${response}     run keyword and ignore error    Tạo hóa đơn thanh toán giảm giá VND cho đơn hàng theo tên hàng hóa      ${ten_hang_hoa}      ${gia_giam}
    should not be equal as strings    ${response.status_code}    200

Kiểm tra tổng tiền khách trả = 0 khi nhập giá trị giảm giá > 100%
    [Arguments]    ${ten_hang_hoa}    ${%_discount}
    ${response}     Tạo hóa đơn thanh toán giảm giá % cho đơn hàng theo tên hàng hóa     ${ten_hang_hoa}    ${%_discount}
    ${gia_tri_giam}     get value from json    ${response.json()}       $..DiscountRatio
    should be equal as strings    ${gia_tri_giam}[0]        100
    ${tong_tien_khach_can_tra}     get value from json    ${response.json()}       $..TotalPayment
    should be equal as strings    ${tong_tien_khach_can_tra}[0]        0

Kiểm tra có phát sinh công nợ cho KH sau khi tạo đơn
    [Arguments]    ${sdt}
    ${cus_inf}      Get thông tin KH theo số điện thoại     ${sdt}
    ${cong_no_moi}      set variable    ${cus_inf}[5]
    should not be equal as numbers      ${cong_no}    ${cong_no_moi}
