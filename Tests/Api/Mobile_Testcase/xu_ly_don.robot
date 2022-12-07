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
Resource      ../../../Api/Mobile/api_shopee.robot
Resource      ../../../Api/Mobile/api_xu_ly_don.robot

Test Setup     Set bearer token cho testcase mobile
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
Tab xử lý đơn - Chưa xử lý - đơn đặt hàng kv - khách kv - tiền mặt/ck(có giao hàng) - trả đủ/thừa - thanh toán
    [Tags]    KOL-15302      api-mobile     smoke        free
    Kiểm tra hàng hóa KV đã được tạo                        ${hh_test_don_hang}         auto_test
    Kiểm tra khách hàng KV đã tồn tại                       ${sdt_kh_test_don_hang}
    Get thông tin công nợ KH trước khi đặt hàng             ${sdt_kh_test_don_hang}
    Tạo đơn đặt hàng có Khách hàng và Tính vào công nợ      ${sdt_kh_test_don_hang}         ${hh_test_don_hang}     3     13000
    Lấy thông tin đơn đặt hàng vừa tạo
    Kiểm tra thông tin đơn hàng                             ${id_don_hang}      ${ma_don_hang}      "Total":3000        "TotalPayment":13000
    So sánh công nợ của khách hàng sau khi đặt hàng         ${sdt_kh_test_don_hang}         ${cong_no_truoc_order}               -13000.0
    [Teardown]    Hủy đơn đặt hàng trên màn hình đặt hàng   ${id_don_hang}

Tab xử lý đơn - Chưa xử lý - Đơn đặt hàng kv - khách lẻ - ko giao hàng - thanh toán tiền mặt/chuyển khoản - trả đủ/thừa - thêm sản phẩm - thanh toán
    [Tags]    KOL-15291      api-mobile     smoke        free

*** Keywords ***
Kiểm tra hàng hóa KV đã được tạo
    [Arguments]     ${ten_hang_hoa}    ${nhom_hang}
    Kiểm tra nhóm hàng KV đã được tạo       ${nhom_hang}
    ${id_hang_hoa}    Get ID hàng hóa theo tên hàng hóa    ${ten_hang_hoa}
    run keyword if    '${id_hang_hoa}'=='0'    Tạo hàng hóa trên app    ${ten_hang_hoa}    ${nhom_hang}

Kiểm tra nhóm hàng KV đã được tạo
    [Arguments]    ${ten_nhom_hang}
    ${id_nhom_hang}    Get ID nhóm hàng theo tên    ${ten_nhom_hang}
    run keyword if    '${id_nhom_hang}'=='0'    Tạo nhóm hàng     ${ten_nhom_hang}

Kiểm tra khách hàng KV đã tồn tại
    [Arguments]    ${sdt_kh}      ${ten_kh}=kh test don hang
    ${check}    ${cus_id}   run keyword and ignore error     Get ID Khách hàng theo số điện thoại Kh     ${sdt_kh}
    set test variable    ${cus_id}      ${cus_id}[0]
    run keyword if    '${check}'=='False'    Tạo khách hàng       ${ten_kh}        ${sdt_kh}

Set bearer token cho testcase mobile
    ${bearer}    get bearer token from app     ${Retailer}     ${User_Name}     ${pass_word}
    set test variable    ${bearer}     ${bearer}

Get thông tin công nợ KH trước khi đặt hàng
    [Arguments]    ${sdt}
    ${cong_no}     Get công nợ của khách hàng theo sdt     ${sdt}
    set test variable    ${cong_no_truoc_order}     ${cong_no}

So sánh công nợ của khách hàng sau khi đặt hàng
    [Arguments]     ${sdt_kh}    ${cong_no_truoc}    ${check_num}
    ${cong_no_sau}    get công nợ của khách hàng theo sdt     ${sdt_kh}
    ${check}    evaluate     ${cong_no_sau}-${cong_no_truoc}
    should be equal as numbers     ${check}      ${check_num}

Lấy thông tin đơn đặt hàng vừa tạo
    ${resp}    Lấy đơn đặt hàng trên màn hình đặt hàng
    set test variable     ${id_don_hang}      ${resp.json()['Data'][1]['Id']}
    set test variable     ${ma_don_hang}      ${resp.json()['Data'][1]['Code']}

Kiểm tra thông tin đơn hàng
    [Arguments]     ${id_don_hang}    @{check_msg}
    ${resp}    Get thông tin đơn hàng theo id     ${id_don_hang}
    should contains     ${resp.text}     @{check_msg}