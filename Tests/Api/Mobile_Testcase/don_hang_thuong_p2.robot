*** Settings ***
Resource      ../../../Tests/Api/Mobile_Testcase/Keyword/don_hang_hoa_don_kw.robot
*** Variables ***
${ten_hh_kv_1}                      Hang test nhap hang 1357
${sdt_kh_1}                         0123456789
${kh_test_don_hang}                 kh test don hang
*** Test Cases ***
[Đặt hàng - Giao hàng] Giảm giá đơn hàng % - Giảm > Tổng tiền hàng
    [Tags]     KOL-12951    api    system    mobile     free
    Kiểm tra khách hàng KV đã tồn tại                   ${sdt_kh_1}
    Kiểm tra hàng hóa KV đã được tạo                    ${ten_hh_kv_1}      auto_test
    Tạo đơn đặt hàng Tắt giao hàng và giảm giá theo %   ${sdt_kh_1}         ${ten_hh_kv_1}     5     100
    Lấy thông tin đơn đặt hàng vừa tạo
    Kiểm tra thông tin đơn hàng                         ${id_don_hang}      ${ma_don_hang}     "DiscountRatio":100     "TotalInvoiced":0
    [Teardown]    Hủy đơn đặt hàng trên màn hình đặt hàng                   ${id_don_hang}

[Đặt hàng - Giao hàng] Khách KO và Khách thanh toán > Tổng tiền hàng - Tiền thừa trả khách
    [Tags]     KOL-12958    api    system    mobile     free
    Kiểm tra khách hàng KV đã tồn tại                   ${sdt_kh_1}
    Kiểm tra hàng hóa KV đã được tạo                    ${ten_hh_kv_1}      auto_test
    Tạo đơn đặt hàng có KH và tiền thừa trả khách       ${sdt_kh_1}         ${ten_hh_kv_1}     2     110000
    Lấy thông tin đơn đặt hàng vừa tạo
    Kiểm tra thông tin đơn hàng                         ${id_don_hang}      ${ma_don_hang}     "PaidAmount":92000     "TotalPayment":92000
    [Teardown]    Hủy đơn đặt hàng trên màn hình đặt hàng                   ${id_don_hang}

[Đặt hàng - Giao hàng] Khách KO và Khách thanh toán > Tổng tiền hàng - Tính vào công nợ
    [Tags]     KOL-12959    api    system    mobile     free
    Kiểm tra khách hàng KV đã tồn tại                   ${sdt_kh_1}
    Kiểm tra hàng hóa KV đã được tạo                    ${ten_hh_kv_1}      auto_test
    ${cn}    Get công nợ của khách hàng theo sdt        ${sdt_kh_1}
    Tạo đơn đặt hàng có Khách hàng và Tính vào công nợ                      ${sdt_kh_1}         ${ten_hh_kv_1}     2     200000
    Lấy thông tin đơn đặt hàng vừa tạo
    Kiểm tra thông tin đơn hàng                         ${id_don_hang}      ${ma_don_hang}     "TotalPayment":200000     "Total":92000.0000
    So sánh công nợ của khách hàng sau khi đặt hàng     ${sdt_kh_1}         ${cn}               -200000
    [Teardown]    Hủy đơn đặt hàng trên màn hình đặt hàng                   ${id_don_hang}

[Đặt hàng - Giao hàng] Khách lẻ và Khách thanh toán > Tổng tiền hàng
    [Tags]     KOL-12955    api    system    mobile     free
    Kiểm tra khách hàng KV đã tồn tại           ${sdt_kh_1}
    Kiểm tra hàng hóa KV đã được tạo            ${ten_hh_kv_1}     auto_test
    Tạo đơn đặt hàng theo tên hàng hóa và tiền khách thanh toán     ${ten_hh_kv_1}      100000

[Đặt hàng - Giao hàng] Khách KO và Khách thanh toán = Tổng tiền hàng
    [Tags]     KOL-12957    api    smoke    system    mobile     free
    Kiểm tra khách hàng KV đã tồn tại           ${sdt_kh_1}
    Kiểm tra hàng hóa KV đã được tạo            ${ten_hh_kv_1}     auto_test
    Tạo đơn đặt hàng theo tên hàng hóa và tiền khách thanh toán     ${ten_hh_kv_1}      46000      ${sdt_kh_1}

[Đặt hàng - Giao hàng] Phương thức thanh toán = Thu tiền khi nhận hàng (COD)
    [Tags]     KOL-12962    api    system    mobile     free
    Kiểm tra khách hàng KV đã tồn tại           ${sdt_kh_1}
    Kiểm tra hàng hóa KV đã được tạo            ${ten_hh_kv_1}     auto_test
    Tạo đơn đặt hàng có phương thức thanh toán = Thu tiền khi nhận hàng (COD)       ${ten_hh_kv_1}    ${sdt_kh_1}    ${kh_test_don_hang}
