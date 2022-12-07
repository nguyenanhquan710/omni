*** Settings ***
Resource        ../../Common/Lib/common_web_keywords.robot
Resource        ../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../Resources/Environment_Data/Env_Product/${env}.robot
Library         ImageToTextLibrary.ImageToTextLibrary

*** Keywords ***
Đăng ký tài khoản kiotviet
    open browser url                    ${url_dang_ky}                      ${browser}
    wait element and click              ${label_thoi_trang}
    ${ten_gian_hang_kv}                 generate random string              10
    wait element and input text         ${input_ho_ten}                     ${ten_gian_hang_kv} ${ten_gian_hang_kv}
    ${sdt}                              generate random string              8   [NUMBERS]
    input text                          ${input_sdt}                        09${sdt}
    click element                       ${dropdown_dia_chi}
    wait element and click              ${option_dia_chi_dau_tien}
    input text                          ${input_ten_gian_hang_kv}           test${ten_gian_hang_kv}
    input text                          ${input_ten_dang_nhap}              ${account}
    input text                          ${input_mat_khau}                   ${password}
    Capture element screenshot          ${image_captcha}                    C:\\auto_download\\image.png
    ${captcha}                          get text from image                 C:\\auto_download\\image.png
    input text                          ${input_captcha}                    ${captcha}
    click element                       ${button_dang_ky}
    wait until element is visible       ${label_welcome}                    30s
    click element                       ${label_welcome}
    set test variable                   ${web_url}                          https://${ten_gian_hang_kv}.kiotviet.vn/man/#/

*** Variables ***
${url_dang_ky}                          https://www.kiotviet.vn/dang-ky/?refcode=3670
${label_thoi_trang}                     //div[@class="register-right-wrap"]//a[@title="Thời trang"]
${image_captcha}                        //img[@id="captcha-image"]
${input_ho_ten}                         //input[@id='fullname']
${input_sdt}                            //input[@id='phone']
${dropdown_dia_chi}                     //div[@id='s2id_location']
${input_dia_chi}                        //div[@id='select2-drop']//input
${option_dia_chi_dau_tien}              (//select[@id='location']/option)[2]
${input_ten_gian_hang_kv}               //input[@id='code']
${input_ten_dang_nhap}                  //input[@id='name']
${input_mat_khau}                       //input[@id='pass']
${input_captcha}                        //input[@id='captcha']
${button_dang_ky}                       //span[normalize-space()='Đăng ký']
${label_welcome}                        //button[normalize-space()='Bắt đầu kinh doanh']