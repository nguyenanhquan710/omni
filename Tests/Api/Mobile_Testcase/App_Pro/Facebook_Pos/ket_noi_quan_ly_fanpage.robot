*** Settings ***
Resource            ket_noi_quan_ly_fanpage_kw.robot

Test Setup          Set bearer token cho testcase mobile
*** Variables ***
${ten_ng_dung}       Annt
*** Test Cases ***
hjdjdk
    Lấy thông tin kết nối Facebook Fanpage

Check gian hàng có HĐ face + Omni bằng tài khoản user
     [Documentation]    Đăng nhập gian hàng có HĐ face + Omni bằng tài khoản user. User CÓ full quyền ở chi nhánh A và không có quyền xem + tạo ĐH/HĐ ở chi nhánh B
     ...        Expect : Hiển thị các thông tin của TMĐT và Facebook như tk admin ở chi nhánh có quyền.Ở chi nhánh không có quyền, các thông tin chức năng TMĐT không hiển thị
     ...        FB hiển thị tab hội thoại nhưng không cho phép tạo đơn
     [Tags]     KOL-15885
     Kiểm tra người dùng đã được tạo         ${ten_ng_dung}      ${ten_ng_dung}
     Phân quyền user với quyền xem danh sách + tạo hóa đơn và đặt hàng     ${ten_ng_dung}     3035     quyen_dat_hang=${False}     quyen_hoa_don=${False}
     Phân quyền user với quyền xem danh sách + tạo hóa đơn và đặt hàng     ${ten_ng_dung}     ${BRANCH_ID}     quyen_dat_hang=${True}     quyen_hoa_don=${True}


*** Keywords ***
