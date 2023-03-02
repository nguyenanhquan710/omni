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
#Test Teardown      Close browser
#Suite Teardown     Close all browsers

*** Variables ***
${email_fb}         an.nt1@citigo.com.vn
${pass_fb}          kiotonline@987654321
${page_fb_1}        Page này Hồng tạo để đi comment dạo
${page_fb_2}        U là trời.

*** Test Cases ***
Check tin nhắn mới
    [Tags]    KOL-8438      fb-pos      fb-pos-smoke
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Nhắn tin vào page                               ${page_fb_1}
    Kiểm tra tin nhắn mới                           ${tin_nhan}

Check bình luận mới
    [Tags]    KOL-8439      fb-pos      fb-pos-smoke
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    
#    Mở facebook messenger trên tab khác
    Bình luận vào page
#    Kiểm tra bình luận mới                          ${binh_luan}

Check chi tiết tin nhắn
    [Tags]    KOL-8440      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Nhắn tin vào page                               ${page_fb_1}
    Kiểm tra chi tiết tin nhắn                      ${tin_nhan}

Chi tiết hội thoại bình luân
    [Tags]    KOL-8441      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Bình luận vào page
    Kiểm tra chi tiết bình luận                     ${binh_luan}

Check page trả lời tin nhắn
    [Tags]    KOL-8442      fb-pos      fb-pos-smoke
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Nhắn tin vào page                               ${page_fb_1}
    Trả lời tin nhắn/bình luận từ facebook pos
    Kiểm tra chi tiết tin nhắn                      ${tin_nhan}

Check page trả lời bình luận
    [Tags]    KOL-8443      fb-pos      fb-pos-smoke
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Bình luận vào page
    Trả lời tin nhắn/bình luận từ facebook pos
    Kiểm tra chi tiết bình luận                     ${binh_luan}

Check gửi tin nhắn từ bình luận
    [Tags]    KOL-8444      fb-pos      fb-pos-smoke
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Bình luận vào page
    Chờ tin nhắn/bình luận cập nhật vào fb pos      ${binh_luan}
    Gửi tin nhắn từ bình luận facebook pos
    Kiểm tra nội dung tin nhắn gửi tới messenger

Xóa bình luận
    [Tags]    KOL-8445      fb-pos      fb-pos-smoke
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Bình luận vào page
    Xóa bình luận                                   ${binh_luan}

Check tin nhắn tự động khi có bình luận mới
    [Tags]    KOL-8446      fb-pos      fb-pos-smoke
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}

*** Keywords ***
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
