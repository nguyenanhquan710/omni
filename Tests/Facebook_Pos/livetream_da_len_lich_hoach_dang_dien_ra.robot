*** Settings ***
Resource     ../../Tests/Facebook_Pos/livetream_kw.robot
*** Variables ***
${email_fb}         an.nt1@citigo.com.vn
${pass_fb}          kiotonline@987654321
${page_fb_1}        Page này dùng để spam những kẻ đáng ghét ahihi
${page_fb_2}        U là trời.
*** Test Cases ***
Check trường hợp không có bài đang phát trực tiếp trên page
    [Tags]     KOL-xxxxx       system      livestream
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    sale_online.Chuyển đổi page                     ${page_fb_1}
    Click phát trực tiếp
    Bỏ qua guideline "Đã Hiểu"
    click kết nối sự kiện đã lên lịch đầu tiên
    Kiểm tra không có sự kiện phát trực tiếp        Không tìm thấy bài phát trực tiếp nào.     Bấm tải lại hoặc tạo một bài phát trên Facebook.

Check trường hợp có 1 bài đang phát trực tiếp trên page
#    [Tags]    KOL-5       system      livestream
    # Tạo sự kiện và Live tream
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
#    [Tags]       KOL-6       system      livestream
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    sale_online.Chuyển đổi page                     ${page_fb_1}
    Click phát trực tiếp
    Bỏ qua guideline "Đã Hiểu"
    click kết nối sự kiện đã lên lịch đầu tiên