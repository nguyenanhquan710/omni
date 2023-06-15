*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Api/Pos_Online/api_facebook_pos.robot
Resource           ../../../Api/Mobile/api_facebook_pos_quan_ly_fanpage.robot
Resource           ../../../Api/Mobile/api_facebook_hoi_thoai.robot
Resource           ../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot

Suite Setup        Run keywords     Lấy token của fb      ${email_fb}     ${pass_fb}
...                AND
...                Get BearerToken as suite variable    admin
...                AND
...                Kiểm tra hàng hóa KV đã được tạo      ${product_code_fbpos}    ${product_code_fbpos}

*** Variables ***
${page_fb_1}                Thời trang công sở
${page_fb_2}                U là trời.
${product_code_fbpos}       AutoFBPosProduct
${page_fb_3}                Page xteam test bussiness
${email_fb}                 minhthuy16032017@gmail.com
${pass_fb}                  KiotOnline@12345678
*** Test Cases ***
Thêm kết nối facebook tại MHQL
    [Tags]    KOL-8435      fb-pos-api      smoke       fb-pos-smoke
    [Setup]     Lấy ID fanpage theo tên fanpage                  ${page_fb_3}        ${fb_access_token}
    Kiểm tra fanpage đã được xóa khỏi danh sách kết nối fanpage  ${page_id}
    Thêm kết nối fanpage facebook theo tên page                  ${fb_access_token}        ${page_fb_3}
    Kiểm tra facebook pos đồng bộ page                           ${page_fb_1}
    Kiểm tra fanpage đã kết nối thành công                       "name":"${page_fb_3}"     "id":"${page_id}"

Check chuyển đổi page
    [Tags]    KOL-8436      fb-pos-api      smoke       fb-pos-smoke
    Kiểm tra fanpage đã được kết nối        ${fb_access_token}        ${page_fb_1}
    Kiểm tra fanpage đã được kết nối        ${fb_access_token}        ${page_fb_2}
    Kiểm tra facebook pos đồng bộ page      ${page_fb_1}
    Kiểm tra facebook pos đồng bộ page      ${page_fb_2}

Check gộp page
    [Tags]    KOL-8437      fb-pos-api      smoke       fb-pos-smoke
    ${count_page_1}  Lấy tổng số hội thoại của facebook page     ${page_fb_1}
    ${count_page_2}  Lấy tổng số hội thoại của facebook page     ${page_fb_2}
    Kiểm tra tổng số hội thoại khi gộp 2 page                    ${count_page_1}    ${count_page_2}

Check chi tiết tin nhắn
    [Tags]    KOL-8440      fb-pos-api      smoke       fb-pos-smoke
    Kiểm tra chi tiết tin nhắn fbpos                             ${page_fb_1}

Chi tiết hội thoại bình luận
    [Tags]    KOL-8441      fb-pos-api      smoke       fb-pos-smoke
    Kiểm tra chi tiết bình luận fbpos                            ${page_fb_1}

Thêm mới bài viết
    [Tags]    KOL-8448      fb-pos-api      smoke       fb-pos-smoke
    Kiểm tra fanpage đã được kết nối        ${fb_access_token}     ${page_fb_2}
    Post bài viết lên fanpage               ${fb_access_token}     ${page_fb_2}

Thêm mới KH gắn với hội thoại facebook
    [Tags]    KOL-8449      fb-pos-api      smoke       fb-pos-smoke
    Thêm mới thông tin khách hàng trên facebook pos              ${page_fb_1}

Tạo đơn đặt hàng facebook
    [Tags]    KOL-8450      fb-pos-api      smoke       fb-pos-smoke
        ${id_kh}    Thêm mới thông tin khách hàng trên facebook pos                 ${page_fb_1}
        ${ma_dh}    Tạo đơn đặt với thông tin khách hàng trên facebook pos          ${page_fb_1}    ${id_kh}    ${product_code_fbpos}
        Kiểm tra đơn hàng tạo thành công                                            ${ma_dh}        ${id_kh}

Tạo hóa đơn facebook
    [Tags]    KOL-8451      fb-pos-api      smoke       fb-pos-smoke
        ${id_kh}    Thêm mới thông tin khách hàng trên facebook pos                 ${page_fb_1}
        ${ma_hd}    Tạo hóa đơn với thông tin khách hàng trên facebook pos          ${page_fb_1}    ${id_kh}    ${product_code_fbpos}
        Kiểm tra hóa đơn tạo thành công                                             ${ma_hd}        ${id_kh}

Check danh sách đơn đặt hàng trong quản lý đơn hàng
    [Tags]    KOL-8452      fb-pos-api      smoke       fb-pos-smoke
    Lấy danh sách đơn hàng trong quản lý đơn hàng

Check danh sách hóa đơn trong quản lý đơn hàng
    [Tags]    KOL-8453      #fb-pos-api     #skip       #smoke
    [Documentation]    Đang bỏ case này vì vấn đề liên quan đến tính toán content-length khi gửi request. API gọi lấy ds hóa đơn cần có trường content-length
    Lấy danh sách hóa đơn trong quản lý đơn hàng

Tạo hóa đơn từ đơn đặt hàng
    [Tags]    KOL-8454      fb-pos-api      smoke       fb-pos-smoke
    ${id_kh}    Thêm mới thông tin khách hàng trên facebook pos                 ${page_fb_1}
    ${ma_dh}    Tạo đơn đặt với thông tin khách hàng trên facebook pos          ${page_fb_1}    ${id_kh}    ${product_code_fbpos}
    Kiểm tra đơn hàng tạo thành công                                            ${ma_dh}        ${id_kh}
    ${ma_hd}    Tạo hóa đơn từ thông tin đặt hàng trên facebook pos             ${page_fb_1}    ${id_kh}    ${product_code_fbpos}   ${ma_dh}
    Kiểm tra hóa đơn tạo thành công                                             ${ma_hd}        ${id_kh}

*** Keywords ***
Kiểm tra fanpage đã được kết nối
    [Arguments]    ${access_token_user_fb}        ${ten_page}
    run keyword and ignore error    Thêm kết nối fanpage facebook theo tên page                  ${access_token_user_fb}        ${ten_page}

Kiểm tra fanpage đã được xóa khỏi danh sách kết nối fanpage
    [Arguments]    ${page_id}
    run keyword and ignore error    Xóa fanpage facebook theo id page       ${page_id}

Lấy access token của fanpage facebook theo tên page
    [Arguments]    ${access_token_user_fb}      ${ten_page}
    ${response}    Lấy thông tin các Facebook Fanpage của tài khoản facebook       ${access_token_user_fb}
    ${access_token_page}    get value from json    ${response.json()}   $.data[?(@.name=="${ten_page}")].access_token
    set test variable    ${access_token_page}      ${access_token_page}[0]

Post bài viết lên fanpage
    [Arguments]     ${access_token_user_fb}     ${ten_page}      ${noi_dung}=random
    Lấy access token của fanpage facebook theo tên page     ${access_token_user_fb}      ${ten_page}
    API post bài viết lên fanpage       ${ten_page}      ${access_token_page}     ${noi_dung}

Kiểm tra fanpage đã kết nối thành công
    [Arguments]    @{check_msg}
    ${resp}    Lấy danh sách fanpage facebook đã kết nối
    should contains    ${resp.text}    @{check_msg}

Lấy ID fanpage theo tên fanpage
    [Arguments]    ${page_name}     ${access_token_user_fb}    ${page_id_name}=page_id
    ${res}    Lấy danh sách các fanpage của tài khoản facebook    ${access_token_user_fb}
    ${page_id}    get value from json    ${res.json()}     $..data[?(@.name=='${page_name}')].id
    set test variable    ${${page_id_name}}    ${page_id}[0]

Kiểm tra facebook pos đồng bộ page
    [Arguments]    ${ten_facebook_page}
    Lấy tổng số hội thoại của facebook page     ${ten_facebook_page}

Kiểm tra tổng số hội thoại khi gộp 2 page
    [Arguments]    ${count_page_1}  ${count_page_2}
    ${count}    Lấy tổng số hội thoại gộp facebook page     ${page_fb_1}     ${page_fb_2}
    ${total}    evaluate    ${count_page_1}+${count_page_2}
    should be equal as strings    ${count}     ${total}

Kiểm tra đơn hàng tạo thành công
    [Arguments]     ${ma_dh_kv}     ${id_kh}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra mã hóa đơn/đơn hàng tạo thành công    ${ma_dh_kv}     ${id_kh}

Kiểm tra hóa đơn tạo thành công
    [Arguments]     ${ma_hd_kv}     ${id_kh}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra mã hóa đơn/đơn hàng tạo thành công    ${ma_hd_kv}     ${id_kh}

Kiểm tra mã hóa đơn/đơn hàng tạo thành công
    [Arguments]    ${ma_hd_hoac_dh}     ${id_kh}
    ${resp}     Lấy danh sách giao lịch sử mua hàng facebook pos        ${id_kh}
    should be equal as strings    ${resp.json()['Data'][0]['Code']}     ${ma_hd_hoac_dh}
