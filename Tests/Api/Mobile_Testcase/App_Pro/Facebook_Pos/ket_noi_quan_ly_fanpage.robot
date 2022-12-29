*** Settings ***
Resource            ket_noi_quan_ly_fanpage_kw.robot

Suite Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id}              102336728901336
${page_name}            U là trời.
*** Test Cases ***
[Kết nối từ màn hội thoại] Gian chưa có kết nối nào và kết nối 1 page từ màn hội thoại
    [Tags]     KOL-16228    smoke    mobile-api    pro    dev    live
    [Setup]     run keyword and ignore error        Xóa Kết Nối Facebook Fanpage Bằng Fanpage Id        ${page_id}
    Thêm kết nối shop theo fanpage id               ${page_id}    ${page_name}
    Kiểm tra thông tin kết nối tại Connect Facbokk Fanpage                      "name":"${page_name}"
    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại      ${page_id}

hjdjdk
#    Lấy thông tin kết nối Facebook Fanpage
    Lấy thông tin Feature Management
