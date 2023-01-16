*** Settings ***
Resource            ket_noi_quan_ly_fanpage_kw.robot
Resource            ../../../../../Api/Mobile/api_facebook_hoi_thoai.robot
Test Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id}                      102336728901336
${page_name}                    U là trời.

*** Test Cases ***
Danh sách hội thoại hiển thị
    [Tags]    KOL-17331    smoke    mobile-api    pro    dev
    Lấy thông tin danh sách hội thoại facebook    ${page_id}
    Kiểm tra danh sách hội thoại được sắp xếp theo time giảm dần      ${danh_sach_hoi_thoai}
    Kiểm tra hiển thị tin nhắn cuối cùng trong danh sách hội thoại    ${danh_sach_hoi_thoai}

Gộp page
    [Tags]    KOL-17334    smoke    mobile-api    pro    dev
    Kiểm tra danh sách fanpage đã được kết nối    ${fanpage_id_fb_pos_list}       ${fanpage_name_fb_pos_list}     ${access_token_fb_pos_list}
    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại     ${fanpage_id_fb_pos_list}[0]
    Gộp danh sách các page                        ${fanpage_id_fb_pos_list}       ${access_token_fb_pos_list}

*** Keywords ***
Lấy thông tin danh sách hội thoại facebook
    [Arguments]    ${page_id}
    ${response}    Get thông tin danh sách hội thoại facebook    ${page_id}
    set test variable    ${danh_sach_hoi_thoai}    ${response}

Kiểm tra danh sách hội thoại được sắp xếp theo time giảm dần
    [Arguments]    ${response}
    ${timestamp}    get value from json    ${response.json()}     $..TimeStamp
    ${time}      copy list    ${timestamp}
    sort list    ${time}
    Reverse List    ${time}
    lists should be equal           ${timestamp}       ${time}

Kiểm tra hiển thị tin nhắn cuối cùng trong danh sách hội thoại
    [Arguments]    ${response}
    ${message}    get value from json    ${response.json()}     $..Message
    ${length}    get length    ${message}
    FOR    ${i}    IN RANGE    ${length}
        ${check}    run keyword and return status   Should Not Be Empty   ${message}[${i}]
        run keyword if    '${check}'=='False'    FAIL
    END

Kiểm tra danh sách fanpage đã được kết nối
    [Arguments]    ${fanpage_id_list}    ${fanpage_name_list}    ${access_token_list}
    ${lenght}    get length    ${fanpage_id_list}
    FOR    ${i}    IN RANGE    ${lenght}
        ${check}    run keyword and return status    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại    ${fanpage_id_list}[${i}]
        ${resp}     run keyword if    '${check}'=='False'    Thêm kết nối shop theo fanpage id    ${fanpage_id_list}[${i}]    ${fanpage_name_list}[${i}]    access_token=${access_token_list}[${i}]
    END

Gộp danh sách các page
    [Documentation]    access_token của từng fanpage
    [Arguments]    ${list_page_id}    ${list_access_token}
    Api gộp page trong hội thoại       ${list_page_id}    ${list_access_token}

