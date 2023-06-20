*** Settings ***
Resource           ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../Web/KiotViet/dang_nhap.robot
Resource           ../../Web/Pos_Online/Ban_hang_online/sale_online.robot
Resource           ../../Api/Facebook/livestream.robot
Resource           ../../Api/Pos_Online/api_facebook_pos.robot
Resource           livestream_kw.robot
Resource           livestream_android_appium_kw.robot
Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
@{list_cu_phap_mac_dinh}    tukhoa    soluong
${page_fb_1}        Page này dùng để spam những kẻ đáng ghét ahihi
${email_fb}         an.nt1@citigo.com.vn
${pass_fb}          kiotonline@987654321
*** Test Cases ***
Kiểm tra cài đặt phát trực tiếp khi đã setting tại thiết lập chung
    [Tags]      KOL-21150    system      livestream
    Tạo thiết lập livestream    ${page_fb_1}    ${list_cu_phap_mac_dinh}
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    sale_online.Chuyển đổi page                     ${page_fb_1}
    Click phát trực tiếp
    Bỏ qua guideline "Đã Hiểu"

*** Keywords ***