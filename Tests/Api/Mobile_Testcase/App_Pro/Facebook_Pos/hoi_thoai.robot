*** Settings ***
Library             ../../../../../Common/Lib/authorize.py
Resource            ket_noi_quan_ly_fanpage_kw.robot
Resource            ../../../../../Api/Mobile/api_facebook_hoi_thoai.robot
Test Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id}                      102336728901336
${page_name}                    U là trời.
${access_token_U_la_troi}       EAAGINEDhQzIBACmTDK0kj0A5rHDCgEITxZBctk5s9cZBtGuSBuwkzpMrZCggj3i9ZBcLoZAqC3EpzAasNPXzuhZANZCQGzFCEqbMVPOZAD2m9bpffRnvDp8oaASuHsGd7tsKItvQMFVLwkeViHshpLwkU2AT9ZAeakY4HU0IjR3KZBp2rYcrUdpkZCZA

*** Test Cases ***
Danh sách hội thoại hiển thị
    [Tags]    KOL-17331    smoke    system    mobile-api    pro    dev
    Kiểm tra danh sách fanpage đã được kết nối    ${fanpage_id_fb_pos_list}       ${fanpage_name_fb_pos_list}     ${access_token_fb_pos_list}
    Lấy thông tin danh sách hội thoại facebook    ${page_id}
    Kiểm tra danh sách hội thoại được sắp xếp theo time giảm dần      ${danh_sach_hoi_thoai}
    Kiểm tra hiển thị tin nhắn cuối cùng trong danh sách hội thoại    ${danh_sach_hoi_thoai}

Gộp page
    [Tags]    KOL-17334    smoke    system    mobile-api    pro    dev
    Kiểm tra danh sách fanpage đã được kết nối    ${fanpage_id_fb_pos_list}       ${fanpage_name_fb_pos_list}     ${access_token_fb_pos_list}
    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại     ${fanpage_id_fb_pos_list}[0]
    Gộp danh sách các page                        ${fanpage_id_fb_pos_list}       ${access_token_fb_pos_list}

Reply tin nhắn của user trước 7 ngày
    [Tags]    KOL-17356    smoke    system    mobile-api    pro    dev
    Kiểm tra danh sách fanpage đã được kết nối    ${fanpage_id_fb_pos_list}         ${fanpage_name_fb_pos_list}     ${access_token_fb_pos_list}
    Lấy id khách hàng theo tên khách hàng trong messenger             ${page_id}    Anh Quân Nguyễn
    Gửi tin nhắn cho khách hàng trong messenger   ${sender_id}        auto test     ${access_token_U_la_troi}

Reply tin nhắn của user sau 7 ngày
    [Tags]    KOL-17357    smoke    system    mobile-api    pro    dev
    Kiểm tra danh sách fanpage đã được kết nối    ${fanpage_id_fb_pos_list}          ${fanpage_name_fb_pos_list}     ${access_token_fb_pos_list}
    Lấy id cuộc hội thoại theo thời gian lần gửi tin nhắn gần nhất     ${page_id}
    Kiểm tra tin nhắn không gửi thành công cho user có tin nhắn cuối cùng sau 7 ngày  ${sender_id}      auto test     ${access_token_U_la_troi}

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

Gửi tin nhắn cho khách hàng trong messenger
    [Arguments]     ${sender_id}        ${text}         ${access_token_page_fb}
    Api gửi tin nhắn theo id khách hàng     ${sender_id}        ${text}         ${access_token_page_fb}

Lấy id khách hàng theo tên khách hàng trong messenger
    [Arguments]    ${page_id}    ${ten_khach_hang}
    ${response}    Get thông tin danh sách hội thoại facebook    ${page_id}
    ${sender_id}    get value from json     ${response.json()}    $[?(@.SenderName=="${ten_khach_hang}")].SenderId
    set test variable    ${sender_id}   ${sender_id}[0]

Lấy danh sách thời gian gửi cuối cùng của các hội thoại trong messenger
    [Arguments]    ${page_id}
    ${response}    Get thông tin danh sách hội thoại facebook    ${page_id}
    ${list_time}   get value from json     ${response.json()}    $[?(@.Type=="messenger")].TimeStamp
    [Return]       ${list_time}

Lấy thời gian của hội thoại gần nhất có thời gian gửi lớn hơn 7 ngày
    [Arguments]     ${page_id}
    ${list_time}    Lấy danh sách thời gian gửi cuối cùng của các hội thoại trong messenger     ${page_id}
    ${date}    get current date
    ${time}    subtract time from date    ${date}       7 days
    ${time}    Convert date                ${time}      result_format=epoch
    ${time}    convert to string    ${time}
    ${time}    remove string    ${time}    .
    ${length}    get length     ${list_time}
    FOR  ${i}  IN RANGE    ${length}
        ${check}         run keyword if    '${time}'>'${list_time}[${i}]'       run keyword and return status         set test variable      ${messenger_time}        ${list_time}[${i}]
        RUN KEYWORD IF     '${check}'=='True'       log    ${messenger_time}
        exit for loop if    ${check}
    END
    [Return]    ${messenger_time}

Lấy id cuộc hội thoại theo thời gian lần gửi tin nhắn gần nhất
    [Arguments]    ${page_id}
    ${messenger_time}    Lấy thời gian của hội thoại gần nhất có thời gian gửi lớn hơn 7 ngày    ${page_id}
    ${response}    Get thông tin danh sách hội thoại facebook    ${page_id}
    ${sender_id}    Get Value From Json     ${response.json()}    $[?(@.TimeStamp==${messenger_time})].SenderId
    set test variable    ${sender_id}       ${sender_id}[0]

Kiểm tra tin nhắn không gửi thành công cho user có tin nhắn cuối cùng sau 7 ngày
    [Arguments]    ${sender_id}        ${text}         ${access_token_page_fb}
    ${check}       ${response}    run keyword and ignore error    Api gửi tin nhắn theo id khách hàng     ${sender_id}        ${text}         ${access_token_page_fb}
    should be equal as strings    ${check}    FAIL