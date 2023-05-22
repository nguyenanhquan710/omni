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
@{list_cu_phap}                       từ khóa    số lượng    số điện thoại

*** Test Cases ***
Kiểm tra trường hợp liên kết nhiều page đã có bài đăng phát trực tiếp
#    Tạo sự kiên phát trực tiếp                                  ${page_fb_1}    ${access_token_fb_thuy_minh}    từ khóa     số lượng        số điện thoại
    Get link livestream facebook trên page      ${page_fb_1}    ${access_token_fb_thuy_minh}

Kiểm tra mã phát trực tiếp
    [Tags]    KOL-20977-5       system      livestream
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện      ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Tạo biến thứ tự cho mã sự kiện      ${live_id}    1
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện      ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Tạo biến thứ tự cho mã sự kiện      ${live_id}    2
    Kiểm tra mã phát trực tiếp tăng lên theo thứ tự tạo    ${live_id_1}    ${live_id_2}
    [Teardown]   run keywords     Xóa sự kiên phát trực tiếp      ${live_id_1}
    ...          AND              Xóa sự kiên phát trực tiếp      ${live_id_2}

Kiểm tra cột trạng thái bài đăng livetream đã lên lịch
    [Documentation]    status = 1 : trạng thái Đã lên lịch
    ...                status = 2 : trạng thái Đang diễn ra
    ...                status = 3 : trạng thái Đã kết thúc
    [Tags]    KOL-20977-8       system      livestream
    Tạo sự kiên phát trực tiếp và lấy mã sự kiện            ${page_fb_1}    ${access_token_fb_thuy_minh}       ${list_cu_phap}
    Kiểm tra trạng thái bài đăng livetream                  ${live_id}      1
    [Teardown]   run keywords     Xóa sự kiên phát trực tiếp      ${live_id}

*** Keywords ***
Kiểm tra trạng thái bài đăng livetream
    [Documentation]    status = 1 : trạng thái Đã lên lịch
    ...                status = 2 : trạng thái Đang diễn ra
    ...                status = 3 : trạng thái Đã kết thúc
    [Arguments]    ${live_id}       ${trang_thai}
    ${response}    Lấy thông tin tất cả sự kiện phát trực tiếp
    ${status}    Get data from response json   ${response.json()}    $.data[?(@.id=='${live_id}')].status
    should be equal as strings    ${status}    ${trang_thai}

Tạo sự kiên phát trực tiếp và lấy mã sự kiện
    [Arguments]    ${ten_page_fb}    ${access_token_user_fb}    ${list_cu_phap}     ${ten_su_kien}=random        ${auto_printing}=true   ${auto_creating_order}=true   ${tu_dong_them_kh}=true   ${warning_out_of_quantity}=false
    ${response}    Tạo sự kiên phát trực tiếp     ${ten_page_fb}    ${access_token_user_fb}    ${list_cu_phap}     ${ten_su_kien}      ${auto_printing}   ${auto_creating_order}   ${tu_dong_them_kh}   ${warning_out_of_quantity}
    ${live_id}      get value from json      ${response.json()}    $..id
    set test variable    ${live_id}    ${live_id}[0]

Tạo biến thứ tự cho mã sự kiện
    [Documentation]    gán biến thứ tự cho live id
    [Arguments]    ${live_id}       ${number}
    set test variable    ${live_id_${number}}      ${live_id}

Kiểm tra mã phát trực tiếp tăng lên theo thứ tự tạo
    [Arguments]    ${live_id_1}     ${live_id_2}
    ${live_id_1}    remove string    ${live_id_1}    LIVE
    ${live_id_1}    convert to number    ${live_id_1}
    ${live_id_2}    remove string    ${live_id_2}    LIVE
    ${live_id_2}    convert to number    ${live_id_2}
    ${check}    evaluate    ${live_id_2}-${live_id_1}
    should be equal as numbers    ${check}    1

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