*** Settings ***
Resource           ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../Common/Lib/common_mobile_keywords.robot
Library            AppiumLibrary
Library            SSHLibrary

*** Variables ***
${textbox_email}                    //android.view.View[@content-desc="Mobile number or email"]/parent::android.view.ViewGroup/following-sibling::android.widget.EditText
${textbox_sdt_hoac_email}           //android.view.View[@content-desc="Số di động hoặc email"]/parent::android.view.ViewGroup/following-sibling::android.widget.EditText
${textbox_pass}                     //android.view.View[@content-desc="Password"]/parent::android.view.ViewGroup/following-sibling::android.widget.EditText
${textbox_mat_khau}                 //android.view.View[@content-desc="Mật khẩu"]/parent::android.view.ViewGroup/following-sibling::android.widget.EditText
${button_login}                     //android.widget.Button[@content-desc="Log in"]
${button_dang_nhap}                 //android.view.View[@content-desc="Đăng nhập"]
${title_save_your_login_info}       //android.view.View[@content-desc="Save your login info?"]
${title_luu_tt_dang_nhap}           //android.view.View[@content-desc="Lưu thông tin đăng nhập?"]
${button_save}                      //android.view.View[@content-desc="Save"]
${button_luu}                       //android.view.View[@content-desc="Lưu"]
${btn_cho_phep}                     //android.view.ViewGroup[@content-desc="Cho phép"]
${btn_tu_choi}                      //android.view.ViewGroup[@content-desc="Từ chối"]
${button_dont_allow_noti}           //android.widget.Button[2]
${button_thuy_minh}                 //android.view.View[@content-desc="Thùy Minh"]
${button_dang_nhap_bang_tk_khac}    //android.view.View[@content-desc="Đăng nhập bằng tài khoản khác"]
${button_bo_qua}                    //android.widget.Button[@content-desc="Bỏ qua"]
${button_menu}                      //android.view.View[@content-desc="Menu, Tab 6/6"]
${button_trang_chu}                 //android.view.View[@content-desc="Bảng feed, Tab 1/6"]
${button_chon_page_thuy_minh}       //android.view.ViewGroup[@content-desc="Thùy Minh ơi, hãy xem trang cá nhân của bạn nhé"]/parent::*/android.view.ViewGroup[3]/android.view.ViewGroup[1]
${button_chon_page_spam_nhung_ke_dang_ghet_ahihi}           //android.view.ViewGroup[@content-desc="Page này dùng để spam những kẻ đáng ghét ahihi ơi, hãy xem trang cá nhân của bạn nhé"]/parent::*/android.view.ViewGroup[3]/android.view.ViewGroup[1]
${index_page_nay_dung_de_spam_nhung_ke_dang_ghet_ahihi}     //androidx.recyclerview.widget.RecyclerView/android.view.ViewGroup[3]
${index_fb_thuy_minh}               //androidx.recyclerview.widget.RecyclerView/android.view.ViewGroup[2]
${button_xem_bang_dieu_khien}       //android.view.ViewGroup[@content-desc="Xem bảng điều khiển"]
${button_ban_dang_nghi_gi}          //android.view.ViewGroup[@content-desc="Viết bài trên Facebook"]
${button_video_truc_tiep}           //android.view.ViewGroup[@content-desc="Video trực tiếp"]
${popup_fb_truy_cap_camera}         //android.widget.TextView[@text='Cho phép Facebook chụp ảnh và quay video?']
${btn_cho_phep_truy_cap_camera}     //android.widget.Button[@text="Cho phép"]
${btn_ket_thuc_livestream}          //android.widget.Button[@text='KẾT THÚC']
${btn_dang_trong_30_ngay}           //android.view.ViewGroup[@content-desc="Đăng trong 30 ngày"]
${btn_trang_ca_nhan_fb_thuy_minh}   //android.view.ViewGroup[@content-desc="Thùy Minh ơi, hãy xem trang cá nhân của bạn nhé"]
${btn_vao_page_spam_nhung_ke_dang_ghet_ahihi}    //android.view.ViewGroup[@content-desc="Page này dùng để spam những kẻ đáng ghét ahihi ơi, hãy xem trang cá nhân của bạn nhé"]

*** Keywords ***
Chuyển tài khoản sang page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    FOR    ${i}    IN    1
        ${check}    run keyword and return status  Wait for element mobile to appear on page    ${button_chon_page_spam_nhung_ke_dang_ghet_ahihi}   10s
        exit for loop if    ${check}
        Wait Element Mobile And Click           ${button_menu}
        Wait Element Mobile And Click           ${button_chon_page_thuy_minh}
        Wait Element Mobile And Click           ${index_page_nay_dung_de_spam_nhung_ke_dang_ghet_ahihi}
        Wait for element mobile to appear on page       ${button_ban_dang_nghi_gi}
    END

Chuyển tài khoản về facebook Thùy Minh
    FOR    ${i}    IN    1
        ${check}    run keyword and return status  Wait for element mobile to appear on page    ${button_chon_page_thuy_minh}   10s
        exit for loop if    ${check}
        wait element mobile and click    ${button_menu}
        wait element mobile and click    ${button_chon_page_spam_nhung_ke_dang_ghet_ahihi}
        wait element mobile and click    ${index_fb_thuy_minh}
        Wait for element mobile to appear on page       ${button_ban_dang_nghi_gi}
    END

Kiểm tra giao diện facebook đang ở tài khoản Thùy Minh
    wait element mobile and click       ${button_menu}
    ${check}    run keyword and return status    Wait for element mobile to appear on page    ${btn_trang_ca_nhan_fb_thuy_minh}   20
    run keyword if    '${check}'=='False'    Chuyển tài khoản về facebook Thùy Minh

Kiểm tra giao diện facebook đang ở page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    wait element mobile and click    ${button_menu}
    AppiumLibrary.Capture Page Screenshot
    ${check}    run keyword and return status    Wait for element mobile to appear on page    ${btn_vao_page_spam_nhung_ke_dang_ghet_ahihi}   20
    AppiumLibrary.Capture Page Screenshot
    run keyword if    '${check}'=='False'    Chuyển tài khoản sang page 'Page này dùng để spam những kẻ đáng ghét ahihi'
    AppiumLibrary.Capture Page Screenshot

Tạo livestream trên page
    run keyword and ignore error    wait element mobile and click    ${button_trang_chu}
    wait element mobile and click           ${button_ban_dang_nghi_gi}
    wait element mobile and click           ${button_video_truc_tiep}
    ${check}    run keyword and return status            Wait for element mobile to appear on page           ${popup_fb_truy_cap_camera}
    run keyword if      ${check}        wait element mobile and click            ${btn_cho_phep_truy_cap_camera}        5s
    run keyword if      ${check}        wait element mobile and click            ${btn_cho_phep_truy_cap_camera}        5s
    Click Element Mobile At Coordinates     650    2300     #click nút Phát trực tiếp bằng tọa độ
    sleep    5s     #    chờ đếm ngược 3 2 1
    Wait for element mobile to appear on page       ${btn_ket_thuc_livestream}

Tắt livestream trên page
    FOR    ${i}    IN RANGE    ${retry}
        wait element mobile and click           ${btn_ket_thuc_livestream}
        ${check}    run keyword and return status     Wait for element mobile to appear on page       ${btn_dang_trong_30_ngay}
        exit for loop if      ${check}
    END
    wait element mobile and click           ${btn_dang_trong_30_ngay}
    Wait for element mobile to appear on page       ${button_trang_chu}

Mở app facebook
    [Arguments]         ${platformVersion}=9       ${deviceName}=98897a39305a4d4156
    open application    http://127.0.0.1:4723/wd/hub    platformName=Android    platformVersion=${platformVersion}    deviceName=${deviceName}
    ...    appPackage=com.facebook.katana      appActivity=com.facebook.katana.LoginActivity        noReset=true
#    run keyword and ignore error            Wait Element Mobile And Click           ${btn_cho_phep}
#    run keyword and ignore error            Wait Element Mobile And Click           ${btn_cho_phep}
    Scroll Down If Element Mobile Not Found            ${button_ban_dang_nghi_gi}