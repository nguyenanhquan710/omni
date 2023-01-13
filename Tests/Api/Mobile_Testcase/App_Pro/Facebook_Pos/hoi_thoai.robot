*** Settings ***
Resource            ket_noi_quan_ly_fanpage_kw.robot
Resource            ../../../../../Api/Mobile/api_facebook_hoi_thoai.robot
Test Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id_1}                      101837475110575
${page_name_1}                    Page này Hồng tạo để đi comment dạo
${page_id_2}                      102336728901336
${page_name_2}                    U là trời.
@{list_page_id}                  101837475110575        102336728901336
@{list_access_token_page}        EAAGINEDhQzIBAD3iQzN5hUWctMQiZCwxyB4TagZAJvqLZBkzWk3gNuGOG9UKWjFS32RZBQKzZCQSEKt384ZCETPb9jHwZBdZCsSvaE0w8XY8DDZApsFFCNxEXFJlokCf8CspAhDOdoRaiIz8ZAOJPhXCaAIk8DtcRu2Ktkhg4GeO7qdIGnYS4ZAsQr7
#${ten_ng_dung}                  xteamtestauto01
*** Test Cases ***
Danh sách hội thoại hiển thị
    [Tags]    KOL-17331    smoke    mobile-api    pro    dev
    Lấy thông tin danh sách hội thoại facebook    ${page_id_1}
    Kiểm tra danh sách hội thoại được sắp xếp theo time giảm dần      ${danh_sach_hoi_thoai}
    Kiểm tra hiển thị tin nhắn cuối cùng trong danh sách hội thoại    ${danh_sach_hoi_thoai}

Gộp page
    [Tags]    KOL-17334    smoke    mobile-api    pro    dev
    Kiểm tra fanpage đã được kết nối    ${page_id_1}       ${page_name_1}
    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại     ${page_id_1}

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

Kiểm tra fanpage đã được kết nối
    [Arguments]    ${page_id}       ${page_name}
    ${check}    run keyword and return status    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại    ${page_id}
    ${resp}     run keyword if    '${check}'=='False'    Thêm kết nối shop theo fanpage id    ${page_id}    ${page_name}    access_token=${}