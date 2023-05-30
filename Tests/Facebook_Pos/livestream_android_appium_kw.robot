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
${button_save}                      //android.view.View[@content-desc="Save"]
${button_dont_allow_noti}           //android.widget.Button[2]
${button_thuy_minh}                 //android.view.View[@content-desc="Thùy Minh"]
${button_dang_nhap_bang_tk_khac}    //android.view.View[@content-desc="Đăng nhập bằng tài khoản khác"]
${button_bo_qua}                    //android.widget.Button[@content-desc="Bỏ qua"]
${button_menu}                      //android.view.View[@content-desc="Menu, Tab 6/6"]
${button_chon_page_thuy_minh}       //android.view.ViewGroup[@content-desc="Thùy Minh ơi, hãy xem trang cá nhân của bạn nhé"]/parent::*/android.view.ViewGroup[3]/android.view.ViewGroup[1]
${index_page_nay_dung_de_spam_nhung_ke_dang_ghet_ahihi}     //androidx.recyclerview.widget.RecyclerView/android.view.ViewGroup[3]
${button_xem_bang_dieu_khien}       //android.view.ViewGroup[@content-desc="Xem bảng điều khiển"]
${button_ban_dang_nghi_gi}          //android.view.ViewGroup[@content-desc="Viết bài trên Facebook"]
${button_video_truc_tiep}           //android.view.ViewGroup[@content-desc="Video trực tiếp"]
${popup_fb_truy_cap_camera}         //android.widget.TextView[@text='Cho phép Facebook chụp ảnh và quay video?']
${btn_cho_phep}                     //android.widget.Button[@text='Cho phép']
${btn_ket_thuc_livestream}          //android.widget.Button[@text='KẾT THÚC']
${btn_dang_trong_30_ngay}           //android.view.ViewGroup[@content-desc="Đăng trong 30 ngày"]
*** Keywords ***
Chuyển tài khoản sang page
    [Arguments]    ${ten_page}
    Wait Element Mobile And Click           ${button_menu}
    Wait Element Mobile And Click           ${button_chon_page_thuy_minh}
    Wait Element Mobile And Click           ${index_page_nay_dung_de_spam_nhung_ke_dang_ghet_ahihi}
    Wait for element mobile to appear on page       ${button_xem_bang_dieu_khien}

Tạo livestream trên page
    wait element mobile and click           ${button_ban_dang_nghi_gi}
    wait element mobile and click           ${button_video_truc_tiep}
    ${check}    run keyword and return status            Wait for element mobile to appear on page           ${popup_fb_truy_cap_camera}
    run keyword if      ${check}            ${btn_cho_phep}
    run keyword if      ${check}            ${btn_cho_phep}
    Click Element Mobile At Coordinates     720    2320
    Wait for element mobile to appear on page       ${btn_ket_thuc_livestream}

Tắt livestream trên page
    wait element mobile and click           ${btn_ket_thuc_livestream}
    wait element mobile and click           ${btn_dang_trong_30_ngay}    20s
    Wait for element mobile to appear on page       ${button_xem_bang_dieu_khien}


Mở app facebook và đăng nhập
    [Arguments]        ${email_fb}    ${pass_fb}        ${platformVersion}=9       ${deviceName}=98897a39305a4d4156
    open application    http://127.0.0.1:4723/wd/hub    platformName=Android    platformVersion=${platformVersion}    deviceName=${deviceName}
    ...    appPackage=com.facebook.katana      appActivity=com.facebook.katana.LoginActivity
    FOR    ${i}    IN RANGE    1
        ${check}    run keyword and return status            Wait Element Mobile And Click           ${button_thuy_minh}    20s
        run keyword if    '${check}'=='False'    wait element mobile and click           ${button_dang_nhap_bang_tk_khac}
        exit for loop if    ${check}
        Wait Element Mobile And Input Text      ${textbox_sdt_hoac_email}     ${email_fb}
        Wait Element Mobile And Input Text      ${textbox_mat_khau}      ${pass_fb}
        run keyword and ignore error            Click element mobile and wait           ${button_dang_nhap}      ${title_save_your_login_info}
        run keyword and ignore error            Wait Element Mobile And Click           ${btn_cho_phep}
        run keyword and ignore error            Wait Element Mobile And Click           ${btn_cho_phep}
        run keyword and ignore error            Click element mobile and wait           ${button_save}       ${button_dont_allow_noti}
        run keyword and ignore error            Wait Element Mobile And Click           ${button_dont_allow_noti}
    END
    run keyword and ignore error            Wait Element Mobile And Input Text      ${textbox_mat_khau}      ${pass_fb}
    run keyword and ignore error            Wait Element Mobile And Click           ${button_dang_nhap}
    run keyword and ignore error            Wait Element Mobile And Click           ${button_bo_qua}
    run keyword and ignore error            Wait Element Mobile And Click           ${btn_cho_phep}
    run keyword and ignore error            Wait Element Mobile And Click           ${btn_cho_phep}