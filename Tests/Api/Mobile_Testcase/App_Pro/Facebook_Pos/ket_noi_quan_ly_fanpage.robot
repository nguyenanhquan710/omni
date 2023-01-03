*** Settings ***
Resource            ket_noi_quan_ly_fanpage_kw.robot

Suite Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id}              102336728901336
${page_name}            U là trời.
@{fanpage_id_list}         109287307450779     205023670352648    103499714808323    101837475110575    111037168466134     102336728901336
@{fanpage_name_list}         109287307450779     205023670352648    103499714808323    101837475110575    111037168466134     102336728901336
*** Test Cases ***
Kết nối từ màn hội thoại - Gian chưa có kết nối nào và kết nối 1 page từ màn hội thoại
    [Tags]     KOL-16228    smoke    mobile-api    pro    dev
    [Setup]     run keyword and ignore error        Xóa Kết Nối Facebook Fanpage Bằng Fanpage Id        ${page_id}
    Thêm kết nối shop theo fanpage id               ${page_id}    ${page_name}
    Kiểm tra thông tin kết nối tại Connect Facbook Fanpage                      "name":"${page_name}"
    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại      ${page_id}

Kết nối từ màn Thêm kết nối - Kết nối quá số lượng Blockunit cho phép
    [Documentation]     1 block unit sẽ cho kết nối tối đa 5 fanpage
    [Tags]        KOL-16233    smoke    mobile-api    pro    dev
    [Setup]    Xóa Tất Cả Các Kết Nối Facebook Fanpage
    Lấy Thông Tin Kết Nối Facebook Fanpage
    Thay đổi tính năng Block Unit trong quản lý fanpage     1
    Thêm nhiều kết nối Fanpage Facebook     @{fanpage_list}


