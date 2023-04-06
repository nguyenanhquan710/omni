*** Settings ***
Library             ../../../../../Common/Lib/authorize.py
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
${access_token_U_la_troi}       EAAGINEDhQzIBACmTDK0kj0A5rHDCgEITxZBctk5s9cZBtGuSBuwkzpMrZCggj3i9ZBcLoZAqC3EpzAasNPXzuhZANZCQGzFCEqbMVPOZAD2m9bpffRnvDp8oaASuHsGd7tsKItvQMFVLwkeViHshpLwkU2AT9ZAeakY4HU0IjR3KZBp2rYcrUdpkZCZA
@{fanpage_name_fb_pos_list}     U là trời.     Tracy 90            Thời trang công sở      Page zozobin        Trang này tạo ra để test
@{fanpage_id_fb_pos_list}       102336728901336            205023670352648     103499714808323         171891621602866     101618339304692
*** Test Cases ***
Danh sách hội thoại hiển thị
    [Tags]    KOL-17331    smoke    system    api-mobile    pro    dev     live    facebook
    Lấy list danh sách access token của fanpage facebook    ${fb_extended_token}      @{fanpage_name_fb_pos_list}
    Kiểm tra danh sách fanpage đã được kết nối    ${fanpage_id_fb_pos_list}       ${fanpage_name_fb_pos_list}     ${access_token_fb_pos_list}
    Lấy thông tin danh sách hội thoại facebook    ${page_id}
    Kiểm tra danh sách hội thoại được sắp xếp theo time giảm dần      ${danh_sach_hoi_thoai}
    Kiểm tra hiển thị tin nhắn cuối cùng trong danh sách hội thoại    ${danh_sach_hoi_thoai}

Gộp page
    [Tags]    KOL-17334    smoke    system    api-mobile    pro    dev      facebook     live
    Kiểm tra danh sách fanpage đã được kết nối    ${fanpage_id_fb_pos_list}       ${fanpage_name_fb_pos_list}     ${access_token_fb_pos_list}
    Lấy thông tin Fanpage đã kết nối tại màn hình hội thoại                       ${fanpage_id_fb_pos_list}[0]
    Gộp danh sách các page                        ${fanpage_id_fb_pos_list}       ${access_token_fb_pos_list}

Reply tin nhắn của user trước 7 ngày
    [Tags]    KOL-17356    smoke    system    api-mobile    pro    dev      facebook     live
    Lấy list danh sách access token của fanpage facebook    ${fb_extended_token}      @{fanpage_name_fb_pos_list}
    Kiểm tra danh sách fanpage đã được kết nối    ${fanpage_id_fb_pos_list}         ${fanpage_name_fb_pos_list}     ${access_token_fb_pos_list}
    Lấy id khách hàng theo tên khách hàng trong messenger                           ${page_id}    Anh Quân Nguyễn
    Gửi tin nhắn cho khách hàng trong messenger   ${sender_id}        auto test     ${access_token_fb_pos_list}[0]

Reply tin nhắn của user sau 7 ngày
    [Tags]    KOL-17357    smoke    system    api-mobile    pro    dev      facebook     live
    Kiểm tra danh sách fanpage đã được kết nối    ${fanpage_id_fb_pos_list}           ${fanpage_name_fb_pos_list}     ${access_token_fb_pos_list}
    Lấy id cuộc hội thoại theo thời gian lần gửi tin nhắn gần nhất                    ${page_id}
    Kiểm tra tin nhắn không gửi thành công cho user có tin nhắn cuối cùng sau 7 ngày  ${sender_id}      auto test     ${access_token_fb_pos_list}[0]

Reply với text
    [Tags]    KOL-17363    smoke    system    api-mobile    pro    dev      facebook     live
    Lấy list danh sách access token của fanpage facebook    ${fb_extended_token}      @{fanpage_name_fb_pos_list}
    Kiểm tra danh sách fanpage đã được kết nối    ${fanpage_id_fb_pos_list}         ${fanpage_name_fb_pos_list}     ${access_token_fb_pos_list}
    Lấy cuộc hội thoại có tin nhắn là text        ${page_id}                        Anh Quân Nguyễn
    Gửi tin nhắn cho khách hàng trong messenger   ${sender_id}        auto test     ${access_token_fb_pos_list}[0]

Lịch sử mua hàng
    [Tags]    KOL-17391    smoke    api-mobile    pro    dev        facebook     live
    Kiểm tra hàng hóa KV đã được tạo                ${ma_hh_kv}     hàng hóa test tạo đơn FB pos
    Kiểm tra khách hàng KV đã tồn tại               Huệ Nguyễn          0347856945
    Tạo phiếu mua hàng trên màn hình hội thoại facebook pos      Huệ Nguyễn    ${ma_hh_kv}     2    5000    sale_channel_id=369581

Xóa bình luận gốc
#    [Tags]     KOL-17372    smoke    api-mobile    pro    dev     live
    Tạo bình luận ngẫu nhiên
    Kiểm tra danh sách fanpage đã được kết nối          ${fanpage_id_fb_list_conversation}    ${fanpage_name_fb_list_conversation}    ${access_token_fb_list_conversation}
    Viết bình luận trên fanpage fb                      ${post_id_conversation}[0]  ${access_token_fb_list_conversation}[0]     ${binh_luan}
    Chờ đến khi bình luận vừa tạo xuất hiện trên màn hình hội thoại                 ${app_user_id}     ${binh_luan}
    Viết bình luận con                                  ${id_comment}               ${access_token_fb_list_conversation}[0]     ${binh_luan}
    Xóa bình luận                                       ${id_comment}               ${access_token_fb_list_conversation}[0]
    ${resp}    Lấy danh sách bình luận trên màn hình hội thoại                      ${fanpage_id_fb_list_conversation}[0]    ${app_user_id}
    ### đang lỗi chức năng xóa bình luận, nhưng bình luận không bị xóa trên màn hình hội thoại

[Chi tiết bình luận] Thích bình luận
    [Tags]     KOL-17373    smoke    api-mobile    pro    dev       facebook
    Tạo bình luận ngẫu nhiên
    Kiểm tra danh sách fanpage đã được kết nối          ${fanpage_id_fb_list_conversation}    ${fanpage_name_fb_list_conversation}    ${access_token_fb_list_conversation}
    Viết bình luận trên fanpage fb                      ${post_id_conversation}[0]  ${access_token_fb_list_conversation}[0]     ${binh_luan}
    Chờ đến khi bình luận vừa tạo xuất hiện trên màn hình hội thoại                 ${app_user_id}     ${binh_luan}
    Like bình luận Facebook                ${id_comment}               ${access_token_fb_list_conversation}[0]
    Kiểm tra Like thành công

hhhhjed
    Lấy list danh sách access token của fanpage facebook     ${fb_extended_token}
    ...     U là trời.     Tracy 90            Thời trang công sở      Page zozobin        Trang này tạo ra để test
#    Lấy access token của fanpage facebook theo tên page chưa có kết nối      ${fb_extended_token}     Thời trang công sở
*** Keywords ***
Lấy list danh sách access token của fanpage facebook
    [Arguments]    ${fb_extended_token}     @{page_name}
    ${list_token_fb}    create list
    FOR    ${i}    IN    @{page_name}
        ${res}    ${id_fp}    run keyword and ignore error    Lấy access token của fanpage facebook theo tên page đã có kết nối     ${fb_extended_token}    ${i}
        run keyword if     '${res}'=='PASS'    append to list    ${list_token_fb}     ${id_fp}
        IF    '${res}'=='FAIL'
            ${id_fp_2}     Lấy access token của fanpage facebook theo tên page chưa có kết nối      ${fb_extended_token}     ${i}
            append to list    ${list_token_fb}     ${id_fp_2}
        END
    END
    ${access_token_fb_pos_list}   set test variable    ${list_token_fb}
    [Return]    ${list_token_fb}

Kiểm tra Like thành công
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra bình luận đã được like

Kiểm tra bình luận đã được like
    ${res}    Lấy chi tiết bình luận     ${fanpage_id_fb_list_conversation}[0]     ${id_comment}    ${post_id_conversation}[0]
    should contain     ${res.text}    "ReactionType":"like"

Viết bình luận con
    [Arguments]     ${post_id}     ${access_token_page_id}    ${message}
    Viết bình luận trên fanpage fb     ${post_id}     ${access_token_page_id}    ${message}

Chờ đến khi bình luận vừa tạo xuất hiện trên màn hình hội thoại
    [Arguments]     ${fanpage_id}    ${message}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Lấy thông tin bình luận vừa tạo    ${fanpage_id}    ${message}

Lấy thông tin bình luận vừa tạo
    [Arguments]    ${fanpage_id}    ${message}
    ${resp}    Lấy danh sách bình luận trên màn hình hội thoại      ${fanpage_id_fb_list_conversation}[0]    ${app_user_id}
    ${confirm}    get value from json     ${resp.json()}    $[0]['Message']
    ${confirm}     convert to string    ${confirm}
    should contain     ${confirm}     ${message}
    ${id_comment}    get value from json     ${resp.json()}    $[0]['_id']
    set test variable     ${id_comment}    ${id_comment}[0]

Tạo bình luận ngẫu nhiên
    ${binh_luan}    generate random string     8    [LETTERS][NUMBERS]
    set test variable      ${binh_luan}     automation comment ${binh_luan}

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

Lấy cuộc hội thoại có tin nhắn là text
    [Arguments]    ${page_id}       ${ten_user}
    Lấy thông tin danh sách hội thoại facebook    ${page_id}
    Lấy id khách hàng theo tên khách hàng trong messenger      ${page_id}    ${ten_user}

Lấy access token của fanpage facebook theo tên page đã có kết nối
    [Arguments]    ${access_token_user_fb}      ${ten_page}
    ${response}    Lấy thông tin các Facebook Fanpage của tài khoản facebook       ${access_token_user_fb}
    ${access_token_page}    get value from json    ${response.json()}   $.data[?(@.name=="${ten_page}")].access_token
    set test variable    ${access_token_page}      ${access_token_page}[0]
    [Return]    ${access_token_page}

Lấy access token của fanpage facebook theo tên page chưa có kết nối
    [Arguments]    ${access_token_user_fb}      ${ten_page}
    ${response}     Lấy thông tin các fanpage Facbook chưa kết nối     ${access_token_user_fb}
    ${access_token_page}    get value from json    ${response.json()}   $.data[?(@.name=="${ten_page}")].access_token
    set test variable    ${access_token_page}      ${access_token_page}[0]
    [Return]    ${access_token_page}