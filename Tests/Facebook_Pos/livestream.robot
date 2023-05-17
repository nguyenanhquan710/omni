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
Resource           ../../Api/Facebook/livesteam.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin
#Test Teardown      Close browser
#Suite Teardown     Close all browsers

*** Variables ***
${url_fb}                             https://facebook.com
${livestream_dang_phat_truc_tiep}     (//span[text()=" đang phát trực tiếp."]/ancestor::div[1]/following-sibling::div//child::span)[1]/span/span[2]
${page_fb_1}                          Page này dùng để spam những kẻ đáng ghét ahihi
${url_fb_1}                           https://www.facebook.com/100063774444747
${page_fb_2}                          Page xteam test bussiness
${url_fb_2}                           https://www.facebook.com/100066755769662
${page_fb_3}                          U là trời.
${url_fb_3}                           https://www.facebook.com/100082488131675

*** Test Cases ***
#Kiểm tra trường hợp liên kết nhiều page đã có bài đăng phát trực tiếp
    [Tags]
    Lấy ID fanpage theo tên fanpage                  ${page_fb_1}        ${access_token_fb_thuy_minh}
    Thêm kết nối fanpage facebook theo tên page                  ${access_token_fb_thuy_minh}        ${page_fb_1}
    Kiểm tra fanpage đã kết nối thành công                       "name":"${page_fb_1}"     "id":"${page_id}"
    Tạo sự kiên phát trực tiếp                                  ${page_fb_1}    ${access_token_fb_thuy_minh}    số điện thoại       từ khóa     số lượng
*** Keywords ***
Lấy ID fanpage theo tên fanpage
    [Arguments]    ${page_name}     ${access_token_user_fb}    ${page_id_name}=page_id
    ${res}    Lấy danh sách các fan page chưa liên kết với KV    ${access_token_user_fb}
    ${page_id}    get value from json    ${res.json()}     $..data[?(@.name=='${page_name}')].id
    set test variable    ${${page_id_name}}    ${page_id}[0]

Kiểm tra fanpage đã kết nối thành công
    [Arguments]    @{check_msg}
    ${resp}    Lấy danh sách fanpage facebook đã kết nối
    should contains    ${resp.text}    @{check_msg}

Tạo hàng hóa livestream
    [Arguments]    ${so_luong}
    FOR    ${i}    IN RANGE    ${so_luong}
        ${random_number}   evaluate     ${i}+1
        ${ma_hh}    catenate    LS0${random_number}
        ${ten_hh}       catenate    Áo livesteam 0${random_number}
        Kiểm tra hàng hóa KV đã được tạo    ${ma_hh}    ${ten_hh}
    END

Đăng nhập acc facebook và comment vào luồng livestream
    [Arguments]    ${URL}    ${user_name}     ${password}    ${url_fb}    ${list_comment}    ${tu_khoa}
    Open browser url                    ${URL}   ${browser}
    Wait until page finish loading
    wait element and input text         ${textbox_email}        ${user_name}
    input text                          ${textbox_pass}         ${password}
    click element                       ${button_login}
    Wait until page finish loading
    go to                               ${url_fb}
    wait element and click              ${livestream_dang_phat_truc_tiep}
    ${check}    run keyword and return status    wait until element is visible       ${textbox_viet_binh_luan}
    run keyword if    '${check}'=='False'        click element at coordinates        ${video_watch_livestream}      10    10
    ${length}    get length    ${list_comment}
    ${length}    evaluate    ${length}-1
    FOR    ${i}     IN RANGE    ${length}
        ${numbers}=    Evaluate    random.sample(range(0, ${length}), 1)    random
        ${numbers}      set variable    ${numbers}[0]
        ${sdt}    generate random string    8    [NUMBERS]
        ${sdt}      catenate            09${sdt}
        ${so_luong}    Evaluate    random.sample(range(1, 9), 1)    random
        ${so_luong}     set variable    ${so_luong}[0]
        ${i}       Evaluate    random.sample(range(0, 7), 1)    random
        ${i}    set variable    ${i}[0]
        ${noi_dung}     catenate    ${tu_khoa}[${i}] ${so_luong} ${sdt} ${list_comment}[${numbers}]
        wait element and input text         ${textbox_viet_binh_luan}     ${noi_dung}
        press keys                          None     ENTER
        ${s}    Evaluate    random.sample(range(10, 20), 1)    random
        ${s}    set variable    ${s}[0]
        sleep   ${s}s
    END

*** Variables ***
${hoi_thoai_dau_tien}                //div[@class='chat-list-item'][1]
${button_dropdown_quan_ly_page}      //i[@class='far fa-angle-down']
${button_close_popup_quangcao_fb}    //span[@aria-hidden="true"]
${textbox_email}                     //*[@id='email']
${textbox_pass}                      //*[@id='pass']
${button_login}                      //button[@name='login']
${textbox_viet_binh_luan}            //span[text()='Chat trực tiếp']/following::div[text()='Viết bình luận...']/../div[@aria-label]/p
${video_watch_livestream}            //div[@aria-label="Video trên Facebook Watch"]//following::video
${btn_chat_truc_tiep}                //span[text()='Chat trực tiếp']