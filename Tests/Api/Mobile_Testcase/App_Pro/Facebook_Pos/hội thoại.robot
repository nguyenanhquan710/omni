*** Settings ***
Resource            ket_noi_quan_ly_fanpage_kw.robot
Test Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id_1}                    102336728901336
${page_name}                    U là trời.
${ten_ng_dung}                  Annt
*** Test Cases ***
Danh sách hội thoại hiển thị
    [Tags]    KOL-17331    smoke    mobile-api    pro    dev



