*** Settings ***
Resource           ../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../Common/Lib/common_mobile_keywords.robot
Library            AppiumLibrary
Library            SSHLibrary

*** Variables ***
${textbox_email}                    //android.view.View[@content-desc="Mobile number or email"]/parent::android.view.ViewGroup/following-sibling::android.widget.EditText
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


*** Keywords ***
Chuyển tài khoản sang page
    [Arguments]    ${ten_page}
    Wait Element Mobile And Click           ${button_menu}
    Wait Element Mobile And Click           ${button_chon_page_thuy_minh}

Mở app facebook và đăng nhập
    [Arguments]        ${email_fb}    ${pass_fb}        ${platformVersion}=9       ${deviceName}=98897a39305a4d4156
    open application    http://127.0.0.1:4723/wd/hub    platformName=Android    platformVersion=${platformVersion}    deviceName=${deviceName}
    ...    appPackage=com.facebook.katana      appActivity=com.facebook.katana.LoginActivity
    FOR    ${i}    IN RANGE    1
        ${check}    run keyword and return status            Wait Element Mobile And Click           ${button_thuy_minh}    20s
        run keyword if    '${check}'=='False'    wait element mobile and click           ${button_dang_nhap_bang_tk_khac}
        exit for loop if    ${check}
        Wait Element Mobile And Input Text      ${textbox_email}     ${email_fb}
        Wait Element Mobile And Input Text      ${textbox_pass}      ${pass_fb}
        run keyword and ignore error            Click element mobile and wait           ${button_login}      ${title_save_your_login_info}
        run keyword and ignore error            Click element mobile and wait           ${button_save}       ${button_dont_allow_noti}
        run keyword and ignore error            Wait Element Mobile And Click           ${button_dont_allow_noti}
    END
    run keyword and ignore error            Wait Element Mobile And Input Text      ${textbox_mat_khau}      ${pass_fb}
    run keyword and ignore error            Wait Element Mobile And Click           ${button_bo_qua}