*** Settings ***
Resource           ../../Api/Facebook/livestream.robot
Resource           livestream_kw.robot
Resource           livestream_android_appium_kw.robot

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
${email_fb}         an.nt1@citigo.com.vn
${pass_fb}          kiotonline@987654321
${page_fb_1}        Page này dùng để spam những kẻ đáng ghét ahihi
${page_fb_2}        U là trời.

*** Test Cases ***
Check trường hợp không có bài đang phát trực tiếp trên page
    [Tags]     KOL-21155       system      livestream
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    sale_online.Chuyển đổi page                     ${page_fb_1}
    Click phát trực tiếp
    Bỏ qua guideline "Đã Hiểu"
    click kết nối sự kiện đã lên lịch đầu tiên
    Kiểm tra không có sự kiện phát trực tiếp        Không tìm thấy bài phát trực tiếp nào.     Bấm tải lại hoặc tạo một bài phát trên Facebook.

Check trường hợp có 1 bài đang phát trực tiếp trên page
    [Tags]    KOL-21156       system      livestream
    # Tạo sự kiện và Live tream
    Mở app facebook
    Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    Tạo livestream trên page
    ######
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    sale_online.Chuyển đổi page                     ${page_fb_1}
    Click phát trực tiếp
    Bỏ qua guideline "Đã Hiểu"
    click kết nối sự kiện đã lên lịch đầu tiên
    wait until element is visible      //div[.=' Chọn bài phát trực tiếp để kết nối']
    wait until element is visible      //div[.=' Không có tiêu đề ']
    wait until element is visible      //input[@class="ng-untouched ng-pristine ng-valid" and @type="radio"]

Check trường hợp có 1 bài đang phát trực tiếp trên page và bài phát đã được kết nối với kịch bản trên FBPOS
    [Tags]       KOL-21157       system      livestream
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    sale_online.Chuyển đổi page                     ${page_fb_1}
    Click phát trực tiếp
    Bỏ qua guideline "Đã Hiểu"
    click kết nối sự kiện đã lên lịch đầu tiên

Check trường hợp kết nối thành công
    [Tags]       KOL-21157       system      livestream
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện            ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Kiểm tra trạng thái bài đăng livetream                  ${live_id}      1
    Mở app facebook
    Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    Tạo livestream trên page
    Kiểm tra đã có livestream trên facebook và kết nối livetream với sự kiện phát trực tiếp            ${page_fb_1}    ${access_token_fb_thuy_minh}       ${live_id}
    Kiểm tra trạng thái bài đăng livetream                  ${live_id}      2
    Tắt livestream trên page
    [Teardown]    Xóa sự kiện phát trực tiếp        ${live_id}

Check tổng số bình luận khi có bình luận mới
    [Tags]       KOL-21157       system      livestream
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện            ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Kiểm tra trạng thái bài đăng livetream                  ${live_id}      1
    Mở app facebook
    Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    Tạo livestream trên page
    Kiểm tra đã có livestream trên facebook và kết nối livetream với sự kiện phát trực tiếp            ${page_fb_1}    ${access_token_fb_thuy_minh}       ${live_id}
    Kiểm tra trạng thái bài đăng livetream                  ${live_id}      2
    Lấy tổng số bình luận trực tiếp trên livestream         ${live_id}

#Check hiệu suất phát trực tiếp:Bình luận đúng cú pháp khi chỉnh sửa bình luận k đúng cú pháp -> đúng cú pháp
#    [Tags]       KOL-21171       system      livestream
#
#Check hiệu suất phát trực tiếp:Bình luận đúng cú pháp khi chỉnh sửa bình luận đúng cú pháp -> Không đúng cú pháp
#    [Tags]       KOL-21172       system      livestream
#
#Check hiệu suất phát trực tiếp:tổng doanh thu
#    [Tags]       KOL-21178       system      livestream
#
#Check Video trực tiếp hiển thị
#    [Tags]       KOL-21179       system      livestream
#
#Check thao tác ẩn bình luận đối với bình luận chưa được ẩn
#    [Tags]       KOL-21189       system      livestream
#
#Check thao tác hiển thị bình luận đối với bình luận đã được ẩn
#    [Tags]       KOL-21190       system      livestream
#
#Check gửi bình luận chứa text và emoji
#    [Tags]       KOL-21207       system      livestream
#
#Check số lượng đã chốt khi có bình luận đúng cú pháp mới và thêm vào giỏ thành công số lượng = 1
#    [Tags]       KOL-21219       system      livestream
#
#Kiểm tra số lượng đã chốt khi xóa bình luận đúng cú pháp
#    [Tags]       KOL-21221       system      livestream
#
#Kiểm tra số lượng đã chốt khi update bình luận đúng cú pháp thành không đúng cú pháp
#    [Tags]       KOL-21222       system      livestream