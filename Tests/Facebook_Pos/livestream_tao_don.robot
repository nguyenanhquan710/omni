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
Check thông tin hàng hóa hiển thị trong đơn khi thay đổi giá bảng giá thiết lập
    [Tags]    KOL-21287     system      livestream
    
