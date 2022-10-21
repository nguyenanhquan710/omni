*** Settings ***
Resource      ../../../Tests/Api/Mobile_Testcase/Keyword/don_hang_hoa_don_kw.robot
*** Variables ***
${hh_het_ton_kho}                   test het ton kho
${hh_don_vi_tinh_phan_loai}         hang hoa phan loai
${hh_test_don_hang}                 test don hang
${kh_test_don_hang}                 kh test don hang
${sdt_kh_test_don_hang}             0123456789
*** Test Cases ***
[Đặt hàng - Hàng hóa] HH vượt tồn kho khi đặt hàng / ON thiết lập đặt khi hết tồn kho
    [Tags]    KOL-12910      api-mobile     system        free
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_het_ton_kho}       auto_test
    Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng       false
    Get ID hàng hóa theo tên hàng hóa                  ${hh_het_ton_kho}
    Kiểm tra không cho đặt hàng khi vượt tồn kho       ${id_hang_hoa}

[Đặt hàng - Hàng hóa] HH chưa vượt tồn kho khi đặt hàng/ ON thiết lập đặt khi hết tồn
    [Tags]    KOL-12911      api-mobile     smoke        free
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_het_ton_kho}       auto_test
    Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng       true
    Get ID hàng hóa theo tên hàng hóa                  ${hh_het_ton_kho}
    Tạo đơn đặt hàng theo id hàng hóa                  ${id_hang_hoa}

[Đặt hàng - Hàng hóa] HH là HH đơn vị tính + phân loại
    [Tags]    KOL-12914      api-mobile     system        free
    Kiểm tra hàng hóa đơn vị tính + phân loại đã được tạo       ${hh_don_vi_tinh_phan_loai}     auto_test
    Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng       true
    Get ID hàng hóa theo tên hàng hóa                  ${hh_don_vi_tinh_phan_loai}
    Tạo đơn đặt hàng theo id hàng hóa                  ${id_hang_hoa}

[Đặt hàng - Hàng hóa] HH số lượng bán là số thập phân
    [Tags]    KOL-12915      api-mobile     system        free
    Kiểm tra hàng hóa đơn vị tính + phân loại đã được tạo       ${hh_don_vi_tinh_phan_loai}     auto_test
    Get ID hàng hóa theo tên hàng hóa                  ${hh_don_vi_tinh_phan_loai}
    Tạo đơn đặt hàng có số lượng bán là số thập phân   ${id_hang_hoa}       1.5

[Đặt hàng - Hàng hóa] Thêm HH vào đơn hàng
    [Tags]    KOL-12917      api-mobile     system        free
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_het_ton_kho}       auto_test
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_test_don_hang}     auto_test
    Bật/tắt chức năng cho phép đặt hàng khi hết tồn kho trong thiết lập gian hàng       true
    Tạo đơn đặt hàng có 2 hàng hóa                     ${hh_het_ton_kho}       ${hh_test_don_hang}

[Đặt hàng - Khách hàng] Khách lẻ
    [Tags]    KOL-12918      api-mobile     system        free
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_test_don_hang}     auto_test
    Get ID hàng hóa theo tên hàng hóa                  ${hh_test_don_hang}
    Tạo đơn đặt hàng theo id hàng hóa                  ${id_hang_hoa}

[Đặt hàng - Khách hàng] Gian hàng chưa có khách KO - gán KH tạo mới cho đơn
    [Tags]    KOL-12919      api-mobile     system        free
    Kiểm tra hàng hóa KV đã được tạo                   ${hh_test_don_hang}     auto_test
    Get ID hàng hóa theo tên hàng hóa                  ${hh_test_don_hang}
    Tạo đơn đặt hàng với khách hàng tạo mới            ${id_hang_hoa}

[Đặt hàng - Khách hàng] Khách KO đã tồn tại
    [Tags]    KOL-12921      api-mobile     system        free
    Kiểm tra khách hàng KV đã tồn tại                       ${sdt_kh_test_don_hang}
    Get ID hàng hóa theo tên hàng hóa                       ${hh_test_don_hang}
    Tạo đơn đặt hàng theo id hàng hóa và id khách hàng      ${id_hang_hoa}               ${cus_id}

[Đặt hàng - Giao hàng] Gian hàng OFF Thiết lập Giao hàng
    [Tags]    KOL-12922     api-mobile     system        free
    [Documentation]    Tạo đơn hàng ko có thông tin giao hàng
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn       false
    Get ID hàng hóa theo tên hàng hóa                           ${hh_test_don_hang}
    Tạo đơn đặt hàng theo id hàng hóa                           ${id_hang_hoa}

[Đặt hàng - Giao hàng] Gian hàng OFF Thiết lập Giao hàng - Đơn hàng có giao hàng - Khách lẻ
    [Tags]    KOL-12923     api-mobile     smoke       free
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn           false
    Kiểm tra hàng hóa KV đã được tạo                                ${hh_test_don_hang}     auto_test
    Get ID hàng hóa theo tên hàng hóa                               ${hh_test_don_hang}
    Tạo đơn đặt hàng khách lẻ có bật giao hàng theo id hàng hóa     ${id_hang_hoa}

[Đặt hàng - Giao hàng] Gian hàng OFF Thiết lập Giao hàng - Đơn hàng có giao hàng - Khách KO
    [Tags]    KOL-12924     api-mobile     smoke        free
    Kiểm tra khách hàng KV đã tồn tại                               ${sdt_kh_test_don_hang}
    Kiểm tra hàng hóa KV đã được tạo                                ${hh_test_don_hang}     auto_test
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn           false
    Tạo đơn đặt hàng có bật giao hàng theo tên hàng hóa và id khách hàng        ${hh_test_don_hang}   ${sdt_kh_test_don_hang}

[Đặt hàng - Giao hàng] Gian hàng OFF Thiết lập Giao hàng - Khách KO - Đơn hàng có giao hàng thay đổi thông tin người nhận
    [Tags]    KOL-12925     api-mobile     system        free
    Kiểm tra khách hàng KV đã tồn tại                               ${sdt_kh_test_don_hang}
    Kiểm tra hàng hóa KV đã được tạo                                ${hh_test_don_hang}     auto_test
    Bật/tắt thiết lập mặc định chọn giao hàng khi tạo đơn           false
    Tạo đơn đặt hàng có bật giao hàng theo tên hàng hóa và id khách hàng - nhập thông tin giao hàng     ${hh_test_don_hang}   ${sdt_kh_test_don_hang}      ${kh_test_don_hang}