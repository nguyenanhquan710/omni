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
Resource      don_hang_hoa_don_kw.robot
*** Variables ***
${hh_het_ton_kho}                   test het ton kho
${hh_don_vi_tinh_phan_loai}         hang hoa phan loai
${hh_test_don_hang}                 test don hang
${kh_test_don_hang}                 kh test don hang
${sdt_kh_test_don_hang}             0123456789
*** Test Cases ***
[Hóa đơn - Hàng hóa] HH vượt tồn kho khi đặt hàng / ON thiết lập đặt khi hết tồn kho
    [Tags]    KOL-13023      system    mobile
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_het_ton_kho}       auto_test
    Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng       true
    Tạo đơn hàng thanh toán theo tên hàng hóa          ${hh_het_ton_kho}

[Hóa đơn - Hàng hóa] HH là HH đơn vị tính + phân loại
    [Tags]    KOL-13027      system    mobile
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_het_ton_kho}       auto_test
    Tạo đơn hàng thanh toán theo tên hàng hóa          ${hh_het_ton_kho}

[Hóa đơn - Giao hàng] Gian hàng OFF Thiết lập Giao hàng - Đơn hàng có giao hàng - Khách KO
    [Tags]    KOL-13037      system    mobile
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn       false
    Tạo đơn hàng thanh toán có bật giao hàng theo tên hàng hóa và id khách hàng     ${hh_test_don_hang}     ${sdt_kh_test_don_hang}     ${kh_test_don_hang}

[Hóa đơn - Giao hàng] Gian hàng OFF Thiết lập Giao hàng - Đơn hàng có giao hàng - Khách KO
    [Tags]    KOL-13038      system    mobile
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn       false
    Tạo đơn hàng thanh toán có bật giao hàng theo tên hàng hóa và id khách hàng - nhập thông tin giao hàng     ${hh_test_don_hang}     ${sdt_kh_test_don_hang}     ${kh_test_don_hang}

[Hóa đơn - Giao hàng] Khách KO và "Khách thanh toán > Tổng tiền hàng" - Tiền thừa trả khách
    [Tags]    KOL-13052      system    mobile
    Tạo đơn hàng thanh toán có tiền thừa trả khách      test don hang    0123456789    kh test don hang

[Hóa đơn - Giao hàng] Phương thức thanh toán = Thu tiền khi nhận hàng (COD)
    [Tags]    KOL-13056      system    mobile
    Tạo đơn hàng thanh toán có phương thức thanh toán = Thu tiền khi nhận hàng (COD)    test don hang    0123456789    kh test don hang
