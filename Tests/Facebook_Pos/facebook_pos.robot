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
${email_fb}         an.nt1@citigo.com.vn
${pass_fb}          kiotonline@12
${page_fb_1}        Page này Hồng tạo để đi comment dạo
${page_fb_2}        U là trời.

*** Test Cases ***
Thêm kết nối facebook tại MHQL
    [Tags]    KOL-8435      fb-pos
    Đăng nhập quản lý trên Kiotviet             ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Thêm kết nối facebook                       ${email_fb}   ${pass_fb}

Check chuyển đổi page
    [Tags]    KOL-8436      fb-pos
    Đăng nhập quản lý trên Kiotviet             ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                      ${email_fb}   ${pass_fb}
    Chuyển đổi page                             ${page_fb_1}
    Lấy tổng số hội thoại page 1
    Chuyển đổi page                             ${page_fb_2}
    Lấy tổng số hội thoại page 2
    Kiểm tra page lấy thông tin riêng

Check gộp page
    [Tags]    KOL-8437      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Gộp page                                        ${page_fb_1}    ${page_fb_2}
    Kiểm tra gộp fanpage thành công

Check tin nhắn mới
    [Tags]    KOL-8438      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Nhắn tin vào page                               ${page_fb_1}
    Kiểm tra tin nhắn mới                           ${tin_nhan}

Check bình luận mới
    [Tags]    KOL-8439      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Bình luận vào page
    Kiểm tra bình luận mới                          ${binh_luan}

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
    [Tags]    KOL-8442      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Nhắn tin vào page                               ${page_fb_1}
    Trả lời tin nhắn/bình luận từ facebook pos
    Kiểm tra chi tiết tin nhắn                      ${tin_nhan}

Check page trả lời bình luận
    [Tags]    KOL-8443      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Bình luận vào page
    Trả lời tin nhắn/bình luận từ facebook pos
    Kiểm tra chi tiết bình luận                     ${binh_luan}

Check gửi tin nhắn từ bình luận
    [Tags]    KOL-8444      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Bình luận vào page
    Chờ tin nhắn/bình luận cập nhật vào fb pos      ${binh_luan}
    Gửi tin nhắn từ bình luận facebook pos
    Kiểm tra nội dung tin nhắn gửi tới messenger

Xóa bình luận
    [Tags]    KOL-8445      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Mở facebook messenger trên tab khác
    Bình luận vào page
    Xóa bình luận                                   ${binh_luan}

Thêm mới bài viết
    [Tags]    KOL-8448      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Vào menu tạo bài viết mới
    Đăng bài viết mới
    Kiếm tra bài viết mới được tạo thành công       ${page_fb_1}

Thêm mới KH gắn với hội thoại facebook
    [Tags]    KOL-8449      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Chuyển sang tab tin nhắn
    Xem thông tin khách hàng đầu tiên
    Tạo thông tin cho khách hàng mới
    Kiểm tra khách hàng đã tạo

Tạo đơn đặt hàng facebook
    [Tags]    KOL-8450      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Tắt tùy chỉnh in khi tạo đơn hàng
    Chuyển sang tab tin nhắn
    Xem thông tin khách hàng đầu tiên
    Tạo đơn hàng với sản phẩm bất kỳ
    Chờ đến khi đơn hàng tạo thành công

Tạo hóa đơn facebook
    [Tags]    KOL-8451      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Tắt tùy chỉnh in khi tạo hóa đơn
    Chuyển sang tab tin nhắn
    Xem thông tin khách hàng đầu tiên
    Tạo hóa đơn với sản phẩm bất kỳ
    Kiểm tra hóa đơn tạo thành công

Tạo hóa đơn từ đơn đặt hàng
    [Tags]    KOL-8454      fb-pos
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    Tắt tùy chỉnh in khi tạo đơn hàng
    Tắt tùy chỉnh in khi tạo hóa đơn
    Chuyển sang tab tin nhắn
    Xem thông tin khách hàng đầu tiên
    Tạo đơn hàng với sản phẩm bất kỳ
    Chờ đến khi đơn hàng tạo thành công
    Vào menu quản lý đơn hàng
    Tạo hóa đơn từ đơn hàng vừa tạo
    Kiểm tra hóa đơn tạo thành công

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
