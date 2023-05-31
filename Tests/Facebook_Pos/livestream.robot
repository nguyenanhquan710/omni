*** Settings ***
Resource           ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../Web/KiotViet/dang_nhap.robot
Resource           ../../Web/Pos_Online/Ban_hang_online/ban_hang_online.robot
Resource           ../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../Web/Pos_Online/Ban_hang_online/sale_online.robot
Resource           ../../Api/api_shopee.robot
Resource           ../../Api/Pos_Online/api_facebook_pos.robot
Resource           ../../Api/Facebook/livestream.robot
Resource           ../../Api/Pos_Online/api_facebook_pos.robot
Resource           livestream_kw.robot
Resource           livestream_android_appium_kw.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
${url_fb}                             https://facebook.com
${livestream_dang_phat_truc_tiep}     (//span[text()=" đang phát trực tiếp."]/ancestor::div[1]/following-sibling::div//child::span)[1]/span/span[2]
${page_fb_1}                          Page này dùng để spam những kẻ đáng ghét ahihi
${url_fb_1}                           https://www.facebook.com/100063774444747
${page_fb_2}                          Page xteam test bussiness
${url_fb_2}                           https://www.facebook.com/100066755769662
${page_fb_3}                          U là trời.
${url_fb_3}                           https://www.facebook.com/100082488131675
@{list_cu_phap}                       từ khóa    số lượng    số điện thoại
${email_fb}                           minhthuy16032017@gmail.com
${pass_fb}                            KiotOnline@12345678

*** Test Cases ***
Kiểm tra trường hợp liên kết nhiều page đã có bài đăng phát trực tiếp
    [Tags]    KOL-20977-4       system      livestream      api
    Kiểm tra danh sách fanpage đã được kết nối        ${page_fb_1}          ${access_token_fb_thuy_minh}
    Kiểm tra danh sách fanpage đã được kết nối        ${page_fb_2}          ${access_token_fb_thuy_minh}
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện      ${page_fb_1}        ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Tạo biến thứ tự cho mã sự kiện      ${live_id}    1
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện      ${page_fb_2}        ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Tạo biến thứ tự cho mã sự kiện      ${live_id}    2
    Kiểm tra hiển thị tất cả bài đăng phát trực tiếp của cả 2 page trong danh sách phát trực tiếp      LIVE000017     LIVE000018
    [Teardown]   run keywords     Xóa sự kiện phát trực tiếp      ${live_id_1}
    ...          AND              Xóa sự kiện phát trực tiếp      ${live_id_2}

Kiểm tra mã phát trực tiếp
    [Tags]    KOL-20977-5       system      livestream      api
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện      ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Tạo biến thứ tự cho mã sự kiện      ${live_id}    1
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện      ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Tạo biến thứ tự cho mã sự kiện      ${live_id}    2
    Kiểm tra mã phát trực tiếp tăng lên theo thứ tự tạo    ${live_id_1}    ${live_id_2}
    [Teardown]   run keywords     Xóa sự kiện phát trực tiếp      ${live_id_1}
    ...          AND              Xóa sự kiện phát trực tiếp      ${live_id_2}

Kiểm tra cột trạng thái bài đăng livetream đã lên lịch
    [Documentation]    status = 1 : trạng thái Đã lên lịch
    ...                status = 2 : trạng thái Đang diễn ra
    ...                status = 3 : trạng thái Đã kết thúc
    [Tags]    KOL-20977-8       system      livestream      api
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện            ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Kiểm tra trạng thái bài đăng livetream                  ${live_id}      1
    [Teardown]   run keyword     Xóa sự kiện phát trực tiếp      ${live_id}

Kiểm tra cột trạng thái bài đăng livetream đang diễn ra
    [Documentation]    chờ code giao diện bật livestream fb
    [Tags]    KOL-20977-9       system      livestream
    Mở app facebook
#    Chuyển tài khoản sang page      ${page_fb_1}
#    Tạo livestream trên page
#    sleep    30s
#    Tắt livestream trên page
#    [Teardown]    Run keywords  Chuyển tài khoản về facebook Thùy Minh
#    ...           AND           Run Keyword If Test Failed    AppiumLibrary.Capture Page Screenshot

Kiểm tra cột trạng thái bài đăng livetream đã kết thúc
    [Documentation]    chờ code giao diện bật livestream fb

Check màn hình sao chép phát trực tiếp
    [Tags]    KOL-20977-35       system      livestream
    Đăng nhập quản lý trên Kiotviet                     ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                              ${email_fb}   ${pass_fb}
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện        ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Vào menu phát trực tiếp
    Click thao tác sao chép theo mã sự kiện             ${live_id}
    Kiểm tra màn hình tạo sự kiện phát trực tiếp với nội dung giống sự kiện được sao chép    ${page_fb_1}      Từ khóa    Số lượng    Số điện thoại
    [Teardown]   run keyword     Xóa sự kiện phát trực tiếp        ${live_id}

Check tính năng xóa sự kiện phát trực tiếp ở bài đã lên lịch
    [Tags]    KOL-20977-47       system      livestream
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện        ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Xóa sự kiện phát trực tiếp        ${live_id}
*** Keywords ***
Vào menu phát trực tiếp
    wait element and click              ${menu_setting}
    wait element and click              ${menu_phat_truc_tiep}
    wait until element is visible       ${button_tao_su_kien}
    run keyword and ignore error        wait element and click     ${button_tiep_theo}
    run keyword and ignore error        wait element and click     ${button_da_hieu}

Click thao tác sao chép theo mã sự kiện
    [Arguments]    ${ma_su_kien}
    wait element and click              //td[text()='${ma_su_kien}']/following-sibling::td[@aria-colindex='8']//i[@class='far fa-copy']
    wait until element is visible       ${title_tao_su_kien_phat_truc_tiep}
    run keyword and ignore error        wait element and click     ${button_tiep_theo}
    run keyword and ignore error        wait element and click     ${button_tiep_theo}
    run keyword and ignore error        wait element and click     ${button_tiep_theo}
    run keyword and ignore error        wait element and click     ${button_tiep_theo}
    run keyword and ignore error        wait element and click     ${button_da_hieu}

Kiểm tra màn hình tạo sự kiện phát trực tiếp với nội dung giống sự kiện được sao chép
    [Arguments]    ${ten_page}      ${cu_phap_1}        ${cu_phap_2}        ${cu_phap_3}
    element should be visible    //span[text()='${ten_page}']
    ${text}  wait element and get text    //div[@class='live-stream-add-new']/div[1]/span
    should be equal as strings   ${text}    ${cu_phap_1}
    ${text}  wait element and get text    //div[@class='live-stream-add-new']/div[2]/span
    should be equal as strings   ${text}    ${cu_phap_2}
    ${text}  wait element and get text    //div[@class='live-stream-add-new']/div[3]/span
    should be equal as strings   ${text}    ${cu_phap_3}
    element should be visible    ${toggle_tu_dong_in_binh_luan_active}
    element should be visible    ${toggle_tu_dong_tao_don_dat_hang_active}
    element should be visible    ${toggle_tu_dong_them_khach_hang_active}
    element should be visible    ${toggle_canh_bao_het_hang_inactive}

*** Variables ***
${url_sale_online}                      ${fb_pos_web_url}/saleonlinev2/#/
${menu_setting}                         (//div[@containerclass='popover-setting'])[last()]
${menu_phat_truc_tiep}                  //span[text()='Phát trực tiếp']
${button_tao_su_kien}                   //span[text()='Tạo sự kiện']
${title_tao_su_kien_phat_truc_tiep}     //div[text()='Tạo sự kiện phát trực tiếp']
${livestream_ads_image}                 //div[@class='livestream-ads-image']
${tooltiptext_tao_su_kien}              //div[text()='Chuẩn bị kịch bản phát trực tiếp để liên kết với bài livestream trên Facebook']
${button_da_hieu}                       //a[text()='Đã hiểu']
${button_tiep_theo}                     //a[text()='Tiếp theo']
${button_da_hieu}                       //a[text()='Đã hiểu']
${toggle_tu_dong_in_binh_luan_active}   //div[text()='Tự động in bình luận']/following-sibling::span[@class='toggle-new active']
${toggle_tu_dong_tao_don_dat_hang_active}   //div[text()='Tự động tạo đơn đặt hàng']/parent::div/following-sibling::span[@class='toggle-new active']
${toggle_tu_dong_them_khach_hang_active}    //div[text()='Tự động thêm khách hàng']/parent::div/following-sibling::span[@class='toggle-new active']
${toggle_canh_bao_het_hang_inactive}        //div[text()='Cảnh báo hết hàng']/parent::div/following-sibling::span[@class='toggle-new']