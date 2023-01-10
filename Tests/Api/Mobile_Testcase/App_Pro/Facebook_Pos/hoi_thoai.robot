*** Settings ***
Resource            ket_noi_quan_ly_fanpage_kw.robot
Test Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id}                      101837475110575
${page_name}                    Page này Hồng tạo để đi comment dạo
#${ten_ng_dung}                  xteamtestauto01
*** Test Cases ***
Danh sách hội thoại hiển thị
    [Tags]    KOL-17331    smoke    mobile-api    pro    dev
    Get thông tin danh sách hội thoại facebook    ${page_id}


