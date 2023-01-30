*** Settings ***
Resource            ket_noi_quan_ly_fanpage_kw.robot
Resource            ../../../../../Api/Mobile/api_facebook_hoi_thoai.robot
Resource            ../../../../../Api/Mobile/api_khach_hang.robot
Resource            ../../../../../Api/api_khachhang.robot
Test Setup          Set bearer token cho testcase mobile

*** Variables ***
${page_id}                      102336728901336
${page_name}                    U là trời.
${id_user_fb}                   8566123130126683
${page_id_17334}                101077151865360
${ma_hh_kv}                     mobile173391jdkl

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

Lịch sử mua hàng
    [Tags]    KOL-17391    smoke    mobile-api    pro    dev
    Kiểm tra hàng hóa KV đã được tạo                ${ma_hh_kv}     hàng hóa test tạo đơn FB pos
    Kiểm tra khách hàng KV đã tồn tại               Huệ Nguyễn          0347856945
    Tạo phiếu mua hàng trên màn hình hội thoại facebook pos      Huệ Nguyễn    ${ma_hh_kv}     2    5000    sale_channel_id=369581
adfgg
#    Kiểm tra khách hàng KV đã tồn tại    0347856945
*** Keywords ***
Kiểm tra khách hàng KV đã tồn tại
    [Arguments]    ${sdt_kh}      ${ten_kh}=kh test don hang
    ${cus_id}    ${cus_code}   Get customer id and code by number phone thr API     ${sdt_kh}
    ${check}      run keyword and return status     should be true      '${cus_id}'!='0'
    run keyword if    '${check}'=='False'    Tạo khách hàng fb pos qua màn hình hội thoại      ${ten_kh}        ${sdt_kh}    ${id_user_fb}     ${page_id_17334}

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

