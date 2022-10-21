*** Settings ***
Resource      ../../../Tests/Api/Mobile_Testcase/Keyword/don_hang_hoa_don_kw.robot
*** Variables ***
${ten_hh_kv_1}      Hang test nhap hang 1357
${sdt_kh_1}         0123456789
*** Test Cases ***
[Đặt hàng - Giao hàng] Giảm giá đơn hàng % - Giảm > Tổng tiền hàng
    [Tags]     KOL-12951    api    system    mobile     free
    Kiểm tra khách hàng KV đã tồn tại           ${sdt_kh_1}
    Kiểm tra hàng hóa KV đã được tạo            ${ten_hh_kv_1}     auto_test