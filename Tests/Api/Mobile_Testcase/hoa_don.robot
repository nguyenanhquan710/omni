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
Resource      Keyword/don_hang_hoa_don_kw.robot

*** Variables ***
${hh_het_ton_kho}                   test het ton kho
${hh_don_vi_tinh_phan_loai}         hang hoa phan loai
${hh_test_don_hang}                 test don hang
${kh_test_don_hang}                 kh test don hang
${sdt_kh_test_don_hang}             0123456789
*** Test Cases ***
[Hóa đơn - Hàng hóa] HH chưa vượt tồn kho khi đặt hàng/OFF thiết lập đặt khi hết tồn kho
    [Tags]    KOL-13022      api-mobile     system        free
    Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng       false
    Tạo đơn hàng thanh toán theo tên hàng hóa          ${hh_test_don_hang}

[Hóa đơn - Hàng hóa] HH vượt tồn kho khi đặt hàng / ON thiết lập đặt khi hết tồn kho
    [Tags]    KOL-13023      api-mobile     system        free
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_het_ton_kho}       auto_test
    Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng       true
    Tạo đơn hàng thanh toán theo tên hàng hóa          ${hh_het_ton_kho}

[Hóa đơn - Hàng hóa] HH là HH đơn vị tính + phân loại
    [Tags]    KOL-13027      api-mobile     system        free
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_het_ton_kho}       auto_test
    Tạo đơn hàng thanh toán theo tên hàng hóa          ${hh_het_ton_kho}

[Hóa đơn - Khách hàng] Gian hàng chưa có khách KO - gán KH tạo mới cho đơn
    [Tags]    KOL-13032      api-mobile     system        free
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_test_don_hang}     auto_test
    Tạo hóa đơn thanh toán với khách hàng tạo mới      ${hh_test_don_hang}

[Hóa đơn - Khách hàng] Khách KO đã tồn tại
    [Tags]    KOL-13034      api-mobile     system        free
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_test_don_hang}     auto_test
    Kiểm tra khách hàng KV đã tồn tại                  ${sdt_kh_test_don_hang}
    Tạo đơn hàng thanh toán có bật giao hàng theo tên hàng hóa và id khách hàng      ${hh_test_don_hang}    ${sdt_kh_test_don_hang}    ${kh_test_don_hang}

[Hóa đơn - Giao hàng] Gian hàng OFF Thiết lập Giao hàng - Đơn hàng có giao hàng - Khách lẻ
    [Tags]    KOL-13036      api-mobile     system        free
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn       false
    Tạo hóa đơn thanh toán khách lẻ có bật giao hàng theo tên hàng hóa       ${hh_test_don_hang}

[Hóa đơn - Giao hàng] Gian hàng OFF Thiết lập Giao hàng - Đơn hàng có giao hàng - Khách KO
    [Tags]    KOL-13037      api-mobile     system        free
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn       false
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_test_don_hang}     auto_test
    Kiểm tra khách hàng KV đã tồn tại                  ${sdt_kh_test_don_hang}
    Tạo đơn hàng thanh toán có bật giao hàng theo tên hàng hóa và id khách hàng     ${hh_test_don_hang}     ${sdt_kh_test_don_hang}     ${kh_test_don_hang}

[Hóa đơn - Giao hàng] Gian hàng OFF Thiết lập Giao hàng - Đơn hàng có giao hàng - Khách KO
    [Tags]    KOL-13038      api-mobile     system        free
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn       false
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_test_don_hang}     auto_test
    Tạo đơn hàng thanh toán có bật giao hàng theo tên hàng hóa và id khách hàng - nhập thông tin giao hàng     ${hh_test_don_hang}     ${sdt_kh_test_don_hang}     ${kh_test_don_hang}

[Hóa đơn - Giao hàng] Giảm giá đơn hàng VND - Giảm < Tổng tiền hàng
    [Tags]    KOL-13039      api-mobile     system        free
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_test_don_hang}     auto_test
    Tạo hóa đơn thanh toán giảm giá VND cho đơn hàng theo tên hàng hóa      ${hh_test_don_hang}     200

[Hóa đơn - Giao hàng] Giảm giá đơn hàng VND - Số tiền thập phân
    [Tags]    KOL-13042      api-mobile     system        free
    Kiểm tra không tạo được hóa đơn khi giảm giá đơn hàng VND với số tiền thập phân      ${hh_test_don_hang}     200.5

[Hóa đơn - Giao hàng] Giảm giá đơn hàng % - Giảm < Tổng tiền hàng
    [Tags]    KOL-13043      api-mobile     system        free
    Tạo hóa đơn thanh toán giảm giá % cho đơn hàng theo tên hàng hóa     ${hh_test_don_hang}     70

[Hóa đơn - Giao hàng] Giảm giá đơn hàng % - Giảm > Tổng tiền hàng
    [Tags]    KOL-13045      api-mobile     system        free
    Kiểm tra tổng tiền khách trả = 0 khi nhập giá trị giảm giá > 100%     ${hh_test_don_hang}     150

[Hóa đơn - Giao hàng] Khách KO và "Khách thanh toán > Tổng tiền hàng" - Tiền thừa trả khách
    [Tags]    KOL-13052      api-mobile     system        free
    Kiểm tra hàng hóa KV đã được tạo                    ${hh_test_don_hang}     auto_test
    Tạo đơn hàng thanh toán có tiền thừa trả khách      ${hh_test_don_hang}    ${sdt_kh_test_don_hang}    ${kh_test_don_hang}

[Hóa đơn - Giao hàng] Khách KO và "Khách thanh toán > Tổng tiền hàng" - Tính vào công nợ
    [Tags]    KOL-13053      api-mobile     system        free
    Get công nợ của khách hàng theo sdt                     ${sdt_kh_test_don_hang}
    Tạo hóa đơn thanh toán có tiền khách thanh toán > Tổng tiền hàng - Tính vào công nợ   ${hh_test_don_hang}    ${sdt_kh_test_don_hang}    ${kh_test_don_hang}     2000
    Kiểm tra có phát sinh công nợ cho KH sau khi tạo đơn    ${sdt_kh_test_don_hang}

[Hóa đơn - Giao hàng] Phương thức thanh toán = Thu tiền khi nhận hàng (COD)
    [Tags]    KOL-13056      api-mobile     system        free
    Kiểm tra hàng hóa KV đã được tạo                    ${hh_test_don_hang}     auto_test
    Tạo đơn hàng thanh toán có phương thức thanh toán = Thu tiền khi nhận hàng (COD)    ${hh_test_don_hang}    ${sdt_kh_test_don_hang}    ${kh_test_don_hang}
