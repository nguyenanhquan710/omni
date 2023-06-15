*** Settings ***
Resource           ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../Web/KiotViet/dang_nhap.robot
Resource           ../../Web/Pos_Online/Ban_hang_online/ban_hang_online.robot
Resource           ../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../Web/Pos_Online/Ban_hang_online/sale_online.robot
Resource           ../../Api/api_shopee.robot
Resource           ../../Api/Pos_Online/api_facebook_pos.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin
Test Teardown      Close browser
Suite Teardown     Close all browsers

*** Variables ***
#${email_fb}                 an.nt1@citigo.com.vn
#${pass_fb}                  kiotonline@987654321
${email_fb}                 minhthuy16032017@gmail.com
${pass_fb}                  KiotOnline@12345678
${page_fb_1}                Page này Hồng tạo để đi comment dạo
${page_fb_2}                U là trời.
${url_fb}                   https://facebook.com
${email_fb_nguyen_thanh}    murakamiharukibingbon@gmail.com
${pass_fb_nguyen_thanh}     Citigo@123

*** Test Cases ***
Check tin nhắn mới
    [Tags]    KOL-8438      fb-pos      fb-pos-smoke
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Nhắn tin vào page                               ${page_fb_1}
    Chuyển về màn hình hội thoại của page đang nhắn tin           ${page_fb_1}
    Kiểm tra tin nhắn mới về                        ${tin_nhan}

Check bình luận mới
    [Tags]    KOL-8439      fb-pos      fb-pos-smoke
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Bình luận vào page
    Chuyển về màn hình hội thoại của page đang nhắn tin           ${page_fb_1}
    Kiểm tra bình luận mới                          ${binh_luan}

Check chi tiết tin nhắn
    [Tags]    KOL-8440      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Nhắn tin vào page                               ${page_fb_1}
    Chuyển về màn hình hội thoại của page đang nhắn tin           ${page_fb_1}
    Kiểm tra chi tiết tin nhắn                      ${tin_nhan}

Chi tiết hội thoại bình luân
    [Tags]    KOL-8441      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Bình luận vào page
    Chuyển về màn hình hội thoại của page đang nhắn tin           ${page_fb_1}
    Kiểm tra chi tiết bình luận                     ${binh_luan}

Check page trả lời tin nhắn
    [Tags]    KOL-8442      fb-pos      fb-pos-smoke
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Nhắn tin vào page                               ${page_fb_1}
    Chuyển về màn hình hội thoại của page đang nhắn tin           ${page_fb_1}
    Trả lời tin nhắn/bình luận từ facebook pos
    Kiểm tra chi tiết tin nhắn                      ${tin_nhan}

Check page trả lời bình luận
    [Tags]    KOL-8443      fb-pos      fb-pos-smoke
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Bình luận vào page
    Chuyển về màn hình hội thoại của page đang nhắn tin           ${page_fb_1}
    Trả lời tin nhắn/bình luận từ facebook pos
    Kiểm tra page đã trả lời bình luận                            ${binh_luan}

Check gửi tin nhắn từ bình luận
    [Tags]    KOL-8444      fb-pos      fb-pos-smoke
    Lấy thông tin cấu hình thiết lập quản lý facebook             ${page_fb_1}
    Bật/Tắt tự động trả lời khi có bình luận mới trên bài viết    ${page_fb_1}      false
    Đăng nhập acc facebook mới trên trình duyệt mới và bình luận vào page           ${url_fb}    ${email_fb_nguyen_thanh}    ${pass_fb_nguyen_thanh}
    Đăng nhập quản lý trên Kiotviet                               ${web_url}        ${account}   ${password}
    Đăng nhập Facebook Pos                                        ${email_fb}       ${pass_fb}
    Chuyển về màn hình hội thoại của page đang nhắn tin           ${page_fb_1}
    Gửi tin nhắn từ bình luận facebook pos
    Đăng nhập acc facebook mới để kiểm tra nội dung tin nhắn gửi tới messenger      ${url_fb}    ${email_fb_nguyen_thanh}    ${pass_fb_nguyen_thanh}

Xóa bình luận
    [Tags]    KOL-8445      fb-pos      fb-pos-smoke
    Đăng nhập acc facebook mới trên trình duyệt mới và bình luận vào page           ${url_fb}    ${email_fb_nguyen_thanh}    ${pass_fb_nguyen_thanh}
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Chuyển về màn hình hội thoại của page đang nhắn tin           ${page_fb_1}
    Xóa bình luận                                   ${binh_luan}

Check bình luận tự động khi có bình luận mới
    [Tags]    KOL-8447      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}

*** Keywords ***
Đăng nhập acc facebook mới trên trình duyệt mới và bình luận vào page
    [Arguments]    ${URL}    ${user_name}     ${password}    ${fb_link}=https://www.facebook.com/permalink.php?story_fbid=pfbid02AUStJ2g7EXVLVHmNBAFGv6ztBX3GsLXp3F3bwRGCyFfunEvRczAAmdAFYVWTdT13l&id=101837475110575
    close all browsers
    Open browser url                    ${URL}   ${browser}
    Wait until page finish loading
    wait element and input text         ${textbox_email}        ${user_name}
    input text                          ${textbox_pass}         ${password}
    click element                       ${button_login}
    Wait until page finish loading
    go to                               ${fb_link}
    sleep   1s
    ${random_str}                       generate random string      5     [LETTERS]
    set test variable                   ${binh_luan}                ${random_str}
    wait element and input text         ${input_nhap_binh_luan}     ${random_str}
    press keys                          ${input_nhap_binh_luan}     ENTER
    close all browsers

Đăng nhập acc facebook mới để kiểm tra nội dung tin nhắn gửi tới messenger
    [Arguments]    ${URL}    ${user_name}     ${password}    ${fb_link}=https://www.facebook.com/permalink.php?story_fbid=pfbid02AUStJ2g7EXVLVHmNBAFGv6ztBX3GsLXp3F3bwRGCyFfunEvRczAAmdAFYVWTdT13l&id=101837475110575
    close all browsers
    Open browser url                    ${URL}   ${browser}
    Wait until page finish loading
    wait element and input text         ${textbox_email}        ${user_name}
    input text                          ${textbox_pass}         ${password}
    click element                       ${button_login}
    Wait until page finish loading
    click element                       ${icon_messenger}
    wait until element is visible       //span[text()='${tin_nhan_reply}']

Kiểm tra page đã trả lời bình luận
    [Arguments]    ${binh_luan}
    @{windows}                          get window handles
    switch window                       ${windows}[1]
    FOR    ${i}    IN RANGE     ${retry}
        reload page
        ${check}    run keyword and return status      wait until element is visible     //div[text()='${binh_luan}']    10s
        exit for loop if     ${check}
    END

Lấy tổng số hội thoại page 1
    ${tong_ht_page1}       Lấy tổng số hội thoại
    set test variable      ${tong_ht_page1}     ${tong_ht_page1}

Lấy tổng số hội thoại page 2
    ${tong_ht_page2}       Lấy tổng số hội thoại
    set test variable      ${tong_ht_page2}     ${tong_ht_page2}

Kiểm tra page lấy thông tin riêng
    should not be equal as strings    ${tong_ht_page1}  ${tong_ht_page2}

Tạo thông tin cho khách hàng mới
    Run keyword and ignore error    Xóa thông tin khách hàng
    Thêm mới thông tin khách hàng

Tạo đơn hàng với sản phẩm bất kỳ
    ${ma_dh_kv}     Tạo đơn hàng với 1 sản phẩm bất kỳ
    set test variable    ${ma_dh_kv}    ${ma_dh_kv}

Chờ đến khi đơn hàng tạo thành công
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Tạo hóa đơn với sản phẩm bất kỳ
    ${ma_hd_kv}     Tạo hóa đơn với 1 sản phẩm bất kỳ
    set test variable    ${ma_hd_kv}    ${ma_hd_kv}

Kiểm tra hóa đơn tạo thành công
    ${response}    Lấy thông tin hóa đơn    ${ma_hd_kv}

Tạo hóa đơn từ đơn hàng vừa tạo
    ${ma_hd_kv}     Tạo hóa đơn từ đơn hàng     ${ma_dh_kv}
    set test variable    ${ma_hd_kv}    ${ma_hd_kv}

Kiểm tra tin nhắn mới về
    [Arguments]    ${tin_nhan}
    FOR    ${i}    IN RANGE    ${retry}
        wait element and click              ${hoi_thoai_dau_tien}
        ${check}        run keyword and return status    wait until element is visible       //span[@class='only-text' and text()='${tin_nhan}']     15s
        exit for loop if     ${check}
        run keyword if      '${check}'=='False'    reload page
        run keyword if      '${i}'=='5'    FAIL      không có tin nhắn
    END

Chuyển về màn hình hội thoại của page đang nhắn tin
    [Arguments]    ${ten_page}
    run keyword and ignore error    wait element and click       ${button_close_popup_quangcao_fb}
    sleep   1s
    FOR    ${i}    IN RANGE    ${retry}
        run keyword and ignore error      wait element and click    ${button_dropdown_quan_ly_page}
        sleep  1s
        run keyword and ignore error      Wait Element And Click    //span[@class='name-page' and text()='${ten_page}']
        ${check}    run keyword and return status      wait until element is visible    //div[@class='page-name']/span[text()='${ten_page}']
        exit for loop if     ${check}
        run keyword if      '${check}'=='False'    reload page
        run keyword if      '${i}'=='5'    FAIL      không chuyển được về màn hình hội thoại của page đang nhắn tin
    END

*** Variables ***
${hoi_thoai_dau_tien}                //div[@class='chat-list-item'][1]
${button_dropdown_quan_ly_page}      //i[@class='far fa-angle-down']
${button_close_popup_quangcao_fb}    //span[@aria-hidden="true"]
${textbox_email}                     //*[@id='email']
${textbox_pass}                      //*[@id='pass']
${button_login}                      //button[@name='login']