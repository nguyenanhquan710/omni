*** Settings ***
Resource            ket_noi_quan_ly_fanpage_kw.robot
Test Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id_1}                    102336728901336
${page_name}                    U là trời.
${ten_ng_dung}                  Annt
*** Test Cases ***
Kết nối từ màn hội thoại - Gian chưa có kết nối nào và kết nối 1 page từ màn hội thoại
    [Tags]     KOL-16228    smoke    mobile-api    pro    dev
    run keyword and ignore error        Xóa Kết Nối Facebook Fanpage Bằng Fanpage Id        ${page_id_1}
    Thêm kết nối shop theo fanpage id               ${page_id_1}    ${page_name}
    Kiểm tra thông tin kết nối tại Connect Facebook Fanpage                      "name":"${page_name}"
    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại      ${page_id_1}

Kết nối từ màn Thêm kết nối - Kết nối quá số lượng Blockunit cho phép
    [Documentation]     1 block unit sẽ cho kết nối tối đa 5 fanpage
    [Tags]        KOL-16233    smoke    mobile-api    pro    dev
    Xóa Tất Cả Các Kết Nối Facebook Fanpage
    Thay đổi tính năng Block Unit trong quản lý fanpage     1
    Thêm nhiều kết nối Fanpage Facebook     ${fanpage_id_fb_pos_list}     ${fanpage_name_fb_pos_list}    ${access_token_fb_pos_list}
    Kiểm tra thông tin kết nối tại Connect Facebook Fanpage                      "name":"${fanpage_name_fb_pos_list}[0]"    "name":"${fanpage_name_fb_pos_list}[1]"
    ...     "name":"${fanpage_name_fb_pos_list}[2]"    "name":"${fanpage_name_fb_pos_list}[3]"    "name":"${fanpage_name_fb_pos_list}[4]"

[Kết nối từ màn hội thoại] Gian chưa có kết nối nào và kết nối 1 page từ màn hội thoại
    [Tags]     KOL-16228    smoke    mobile-api    pro    dev    live
    run keyword and ignore error        Xóa Kết Nối Facebook Fanpage Bằng Fanpage Id        ${page_id_1}
    Thêm kết nối shop theo fanpage id               ${page_id_1}    ${page_name}
    Kiểm Tra Thông Tin Kết Nối Tại Connect Facebook Fanpage                     "name":"${page_name}"
    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại      ${page_id_1}