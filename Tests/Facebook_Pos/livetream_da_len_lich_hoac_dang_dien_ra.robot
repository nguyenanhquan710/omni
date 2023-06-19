*** Settings ***
Resource           ../../Api/Facebook/livestream.robot
Resource           livestream_kw.robot
Resource           livestream_android_appium_kw.robot
Resource           livestream_da_len_lich_hoac_dang_dien_ra_kw.robot
Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
${email_fb}         an.nt1@citigo.com.vn
${pass_fb}          kiotonline@987654321
${page_fb_1}        Page này dùng để spam những kẻ đáng ghét ahihi
${page_fb_2}        U là trời.
${url_page_fb_1}    https://www.facebook.com/profile.php?id=100063774444747
@{tu_khoa}          A1    A2    A3       A4      A5      A6      A7      A8
@{list_comment}     inbox e hỏi
${email_user_fb}    murakamiharukibingbon@gmail.com
${pass_user_fb}     Citigo@123
${url_fb}           https://facebook.com
@{list_cu_phap}     từ khóa    số lượng    số điện thoại
${ma_hh_kv}         livestream0001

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
    [Tags]       KOL-21165       system      livestream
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
    [Tags]       KOL-21168       system      livestream
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện            ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Kiểm tra trạng thái bài đăng livetream                  ${live_id}      1
    Lấy tổng số bình luận của livestream và tạo biến gán cho tổng số bình luận     ${live_id}       1
    Mở app facebook
    Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    Tạo livestream trên page
    Kiểm tra đã có livestream trên facebook và kết nối livetream với sự kiện phát trực tiếp            ${page_fb_1}    ${access_token_fb_thuy_minh}       ${live_id}
    Kiểm tra trạng thái bài đăng livetream                  ${live_id}      2
    Đăng nhập acc facebook và comment vào luồng Livestream     ${url_fb}    ${email_user_fb}     ${pass_user_fb}    ${url_page_fb_1}      ${list_comment}    ${tu_khoa}
    Kiểm tra tổng số bình luận tăng khi có bình luận mới       ${live_id}    ${total_comment_1}
    Tắt livestream trên page
    [Teardown]  run keywords  Tắt livestream trên page
    ...         AND           Xóa sự kiện phát trực tiếp        ${live_id}

Check hiệu suất phát trực tiếp:Bình luận đúng cú pháp khi chỉnh sửa bình luận k đúng cú pháp -> đúng cú pháp
    [Tags]       KOL-21171       system      livestream
    [Setup]     Kiểm tra hàng hóa KV đã được tạo        ${ma_hh_kv}      ${ma_hh_kv}
    Tạo sự kiên phát trực tiếp có hàng hóa livestream và lấy mã sự kiện                     ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}     ${ma_hh_kv}
    Kiểm tra trạng thái bài đăng livetream                                                  ${live_id}      1
    Mở app facebook
    Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    Tạo livestream trên page
    Kiểm tra đã có livestream trên facebook và kết nối với sự kiện phát trực tiếp có từ khóa và hàng hóa livestream    ${page_fb_1}       ${access_token_fb_thuy_minh}    ${live_id}        ${tu_khoa_comment}     ${ma_hh_kv}
    Kiểm tra trạng thái bài đăng livetream                                                  ${live_id}   2
    Lấy số lượng bình luận sai cú pháp                                                      ${live_id}
    Đăng nhập acc facebook và comment nội dung sai cú pháp vào luồng livestream             ${url_fb}    ${email_user_fb}     ${pass_user_fb}    ${url_page_fb_1}
    Lấy số lượng bình luận đúng cú pháp                                                     ${live_id}
    Kiểm tra có thêm bình luận sai cú pháp                                                  ${live_id}   ${so_binh_luan_sai_cu_phap}
    Chỉnh sửa bình luận không đúng cú pháp thành đúng cú pháp                               ${tu_khoa_comment}
    Kiểm tra cập nhật lại tổng số các bình luận ĐÚNG CÚ PHÁP tăng thêm 1 trong buổi phát trực tiếp       ${live_id}    ${binh_luan_dung_cu_phap}
    [Teardown]    run keywords  Tắt livestream trên page
    ...         AND           Xóa sự kiện phát trực tiếp        ${live_id}
    ...         AND           close all browsers

Check hiệu suất phát trực tiếp:Bình luận đúng cú pháp khi chỉnh sửa bình luận đúng cú pháp -> Không đúng cú pháp
    [Tags]       KOL-21172       system      livestream
    [Setup]     Kiểm tra hàng hóa KV đã được tạo        ${ma_hh_kv}      ${ma_hh_kv}
    Tạo sự kiên phát trực tiếp có hàng hóa livestream và lấy mã sự kiện                     ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}     ${ma_hh_kv}
    Kiểm tra trạng thái bài đăng livetream                                                  ${live_id}      1
    Mở app facebook
    Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    Tạo livestream trên page
    Kiểm tra đã có livestream trên facebook và kết nối với sự kiện phát trực tiếp có từ khóa và hàng hóa livestream    ${page_fb_1}       ${access_token_fb_thuy_minh}    ${live_id}        ${tu_khoa_comment}     ${ma_hh_kv}
    Kiểm tra trạng thái bài đăng livetream                                                  ${live_id}   2
    Lấy số lượng bình luận đúng cú pháp                                                     ${live_id}
    Đăng nhập acc facebook và comment nội dung đúng cú pháp vào luồng livestream            ${url_fb}    ${email_user_fb}     ${pass_user_fb}    ${url_page_fb_1}    ${tu_khoa_comment}
    Lấy số lượng bình luận sai cú pháp                                                      ${live_id}
    Kiểm tra có thêm bình luận đúng cú pháp                                                 ${live_id}   ${binh_luan_dung_cu_phap}
    Chỉnh sửa bình luận đúng cú pháp thành sai cú pháp
    Kiểm tra cập nhật lại tổng số các bình luận ĐÚNG CÚ PHÁP giảm đi 1 trong buổi phát trực tiếp         ${live_id}    ${binh_luan_dung_cu_phap}
    [Teardown]    run keywords  Tắt livestream trên page
    ...         AND           Xóa sự kiện phát trực tiếp        ${live_id}
    ...         AND           close all browsers

Check hiệu suất phát trực tiếp:tổng doanh thu
    [Tags]       KOL-21178       system      livestream
    [Setup]     Kiểm tra hàng hóa KV đã được tạo        ${ma_hh_kv}      ${ma_hh_kv}
    Tạo sự kiên phát trực tiếp có hàng hóa livestream và lấy mã sự kiện                     ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}     ${ma_hh_kv}
    Kiểm tra trạng thái bài đăng livetream                                                  ${live_id}      1
    Mở app facebook
    Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    Tạo livestream trên page
    Kiểm tra đã có livestream trên facebook và kết nối với sự kiện phát trực tiếp có từ khóa và hàng hóa livestream    ${page_fb_1}       ${access_token_fb_thuy_minh}    ${live_id}        ${tu_khoa_comment}     ${ma_hh_kv}
    Đăng nhập acc facebook và comment nội dung đúng cú pháp vào luồng livestream    ${url_fb}    ${email_user_fb}     ${pass_user_fb}    ${url_page_fb_1}    ${tu_khoa_comment}
    Kiểm tra tổng doanh thu ước cho các bình luận đúng cú pháp trong buổi phát trực tiếp      ${so_luong}     ${ma_hh_kv}
    [Teardown]    run keywords  Tắt livestream trên page
    ...         AND           Xóa sự kiện phát trực tiếp        ${live_id}
    ...         AND           close all browsers

Check Video trực tiếp hiển thị
    [Tags]       KOL-21179       system      livestream
    [Setup]     Kiểm tra hàng hóa KV đã được tạo        ${ma_hh_kv}      ${ma_hh_kv}
    Tạo sự kiên phát trực tiếp có hàng hóa livestream và lấy mã sự kiện                     ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}     ${ma_hh_kv}
    Mở app facebook
    Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    Tạo livestream trên page
    Kiểm tra đã có livestream trên facebook và kết nối với sự kiện phát trực tiếp có từ khóa và hàng hóa livestream    ${page_fb_1}    ${access_token_fb_thuy_minh}    ${live_id}    ${tu_khoa_comment}    ${ma_hh_kv}
    Kiểm tra thông tin bài phát trực tiếp Facebook đã kết nối              ${live_id}
    [Teardown]    run keywords  Tắt livestream trên page
    ...         AND           Xóa sự kiện phát trực tiếp        ${live_id}

Check thao tác ẩn bình luận và hiển thị bình luận
    [Tags]       KOL-21189      KOL-21190       system      livestream
    Tạo sự kiên phát trực tiếp có hàng hóa livestream và lấy mã sự kiện                     ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}     ${ma_hh_kv}
    Mở app facebook
    Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    Tạo livestream trên page
    Kiểm tra đã có livestream trên facebook và kết nối với sự kiện phát trực tiếp có từ khóa và hàng hóa livestream    ${page_fb_1}    ${access_token_fb_thuy_minh}    ${live_id}    ${tu_khoa_comment}    ${ma_hh_kv}
    Đăng nhập acc facebook và comment nội dung sai cú pháp vào luồng livestream             ${url_fb}    ${email_user_fb}     ${pass_user_fb}    ${url_page_fb_1}
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    sale_online.Chuyển đổi page                     ${page_fb_1}
    Click phát trực tiếp
    Bỏ qua guideline "Đã Hiểu"
    click xem chi tiết sự kiện phát trực tiếp đang diễn ra đầu tiên
    Ẩn bình luận đầu tiên trong danh sách bình luận trực tiếp
    Hiển thị bình luận đầu tiên trong danh sách bình luận trực tiếp
    [Teardown]    run keywords  Tắt livestream trên page
    ...         AND           Xóa sự kiện phát trực tiếp        ${live_id}
    ...         AND           close all browsers

#Check gửi bình luận chứa text và emoji
#    [Tags]       KOL-21207       system      livestream

Check số lượng đã chốt khi có bình luận đúng cú pháp mới và thêm vào giỏ thành công số lượng = 1
    [Tags]       KOL-21219  KOL-21222       system      livestream
    Tạo sự kiên phát trực tiếp có hàng hóa livestream và lấy mã sự kiện                     ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}     ${ma_hh_kv}
    Mở app facebook
    Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    Tạo livestream trên page
    Kiểm tra đã có livestream trên facebook và kết nối với sự kiện phát trực tiếp có từ khóa và hàng hóa livestream    ${page_fb_1}    ${access_token_fb_thuy_minh}    ${live_id}    ${tu_khoa_comment}    ${ma_hh_kv}
    Lấy số lượng đơn hàng đã chốt trong khi livestream                                      ${live_id}
    Đăng nhập acc facebook và comment nội dung đúng cú pháp vào luồng livestream            ${url_fb}    ${email_user_fb}     ${pass_user_fb}    ${url_page_fb_1}      ${tu_khoa_comment}
    Kiểm tra số lượng đã chốt khi có bình luận đúng cú pháp mới và thêm vào giỏ thành công số lượng = 1     ${live_id}    ${sl_don_hang}
    Chỉnh sửa bình luận đúng cú pháp thành sai cú pháp
    Kiểm tra số lượng đã chốt khi update bình luận đúng cú pháp thành không đúng cú pháp    ${live_id}    ${sl_don_hang}
    [Teardown]    run keywords  Tắt livestream trên page
    ...         AND           Xóa sự kiện phát trực tiếp        ${live_id}
    ...         AND           close all browsers

Kiểm tra số lượng đã chốt khi xóa bình luận đúng cú pháp
    [Tags]       KOL-21221       system      livestream
    Tạo sự kiên phát trực tiếp có hàng hóa livestream và lấy mã sự kiện                     ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}     ${ma_hh_kv}
    Mở app facebook
    Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    Tạo livestream trên page
    Kiểm tra đã có livestream trên facebook và kết nối với sự kiện phát trực tiếp có từ khóa và hàng hóa livestream    ${page_fb_1}    ${access_token_fb_thuy_minh}    ${live_id}    ${tu_khoa_comment}    ${ma_hh_kv}
    Lấy số lượng đơn hàng đã chốt trong khi livestream                                      ${live_id}
    Đăng nhập acc facebook và comment nội dung đúng cú pháp vào luồng livestream            ${url_fb}    ${email_user_fb}     ${pass_user_fb}    ${url_page_fb_1}      ${tu_khoa_comment}
    Kiểm tra số lượng đã chốt khi có bình luận đúng cú pháp mới và thêm vào giỏ thành công số lượng = 1     ${live_id}    ${sl_don_hang}
    Xóa bình luận
    Kiểm tra số lượng đã chốt khi xóa bình luận                                             ${live_id}    ${sl_don_hang}
    [Teardown]    run keywords  Tắt livestream trên page
    ...         AND           Xóa sự kiện phát trực tiếp         ${live_id}
    ...         AND           close all browsers