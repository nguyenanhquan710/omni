*** Settings ***
Resource            ket_noi_quan_ly_fanpage_kw.robot
Test Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id_1}                    102336728901336
${page_name}                    U là trời.
@{fanpage_id_list}              102336728901336            205023670352648     103499714808323         171891621602866     111037168466134
@{fanpage_name_list}            U là trời.                 Tracy 90            Thời trang công sở      Page zozobin        Page này dùng để test thôi nhé
${ten_ng_dung}                  Annt
${page_name}                    U là trời.
*** Test Cases ***
Kết nối từ màn hội thoại - Gian chưa có kết nối nào và kết nối 1 page từ màn hội thoại
    [Tags]     KOL-16228    smoke    mobile-api    pro    dev
    [Setup]     run keyword and ignore error        Xóa Kết Nối Facebook Fanpage Bằng Fanpage Id        ${page_id_1}
    Thêm kết nối shop theo fanpage id               ${page_id_1}    ${page_name}
    Kiểm tra thông tin kết nối tại Connect Facebook Fanpage                      "name":"${page_name}"
    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại      ${page_id_1}

Kết nối từ màn Thêm kết nối - Kết nối quá số lượng Blockunit cho phép
    [Documentation]     1 block unit sẽ cho kết nối tối đa 5 fanpage
    [Tags]        KOL-16233    smoke    mobile-api    pro    dev
    Xóa Tất Cả Các Kết Nối Facebook Fanpage
    run keyword and ignore error    Thay đổi tính năng Block Unit trong quản lý fanpage     1
    Thêm nhiều kết nối Fanpage Facebook     ${fanpage_id_list}     ${fanpage_name_list}    ${access_token_list}
    Kiểm tra thông tin kết nối tại Connect Facebook Fanpage                      "name":"${fanpage_name_list}[0]"    "name":"${fanpage_name_list}[1]"
    ...     "name":"${fanpage_name_list}[2]"    "name":"${fanpage_name_list}[3]"    "name":"${fanpage_name_list}[4]"

[Kết nối từ màn hội thoại] Gian chưa có kết nối nào và kết nối 1 page từ màn hội thoại
    [Tags]     KOL-16228    smoke    mobile-api    pro    dev    live
    [Setup]     run keyword and ignore error        Xóa Kết Nối Facebook Fanpage Bằng Fanpage Id        ${page_id_1}
    Thêm kết nối shop theo fanpage id               ${page_id_1}    ${page_name}
    Kiểm tra thông tin kết nối tại Connect Facbokk Fanpage                      "name":"${page_name}"
    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại      ${page_id_1}

Check gian hàng có HĐ face + Omni bằng tài khoản user
     [Documentation]    Đăng nhập gian hàng có HĐ face + Omni bằng tài khoản user. User CÓ full quyền ở chi nhánh A và không có quyền xem + tạo ĐH/HĐ ở chi nhánh B
     ...        Expect : Hiển thị các thông tin của TMĐT và Facebook như tk admin ở chi nhánh có quyền.Ở chi nhánh không có quyền, các thông tin chức năng TMĐT không hiển thị
     ...        FB hiển thị tab hội thoại nhưng không cho phép tạo đơn
     [Tags]     KOL-15885    smoke    mobile-api    pro    dev    live
     Kiểm tra người dùng đã được tạo         ${ten_ng_dung}      ${ten_ng_dung}
     Phân quyền user với quyền xem danh sách + tạo hóa đơn và đặt hàng     ${ten_ng_dung}     3035     quyen_dat_hang=${False}     quyen_hoa_don=${False}
     Phân quyền user với quyền xem danh sách + tạo hóa đơn và đặt hàng     ${ten_ng_dung}     ${BRANCH_ID}     quyen_dat_hang=${True}     quyen_hoa_don=${True}
     Đăng nhập bằng tài khoản nhân viên     annt      123
     Kiểm tra quyền hiển thị đơn hàng ở chi nhánh có quyền xem danh sách + tạo hóa đơn và đặt hàng
     Đổi chi nhánh trên app
     Kiểm tra quyền hiển thị đơn hàng ở chi nhánh không có quyền xem danh sách + tạo hóa đơn và đặt hàng

Check gian hàng HĐ face còn hạn + HĐ Omni hết hạn + username = user có quyền Xem + Tạo ĐH/HĐ trên 1 chi nhánh các chi nhánh còn lại không có quyền
     [Tags]     KOL-15893    smoke    mobile-api    pro    dev    live
     #Thay đổi ngày hết hạn gói sàn TMĐT      01/01/2023
     ${resp1}      Lấy thông tin hợp đồng sàn TMĐT và Facebook
     Kiểm tra gian hàng hết hạn gói sàn TMĐT
     Kiểm tra gian hàng còn hạn gói Facebook



