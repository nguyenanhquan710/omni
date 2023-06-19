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
Library            DateTime
*** Variables ***
${hoi_thoai_dau_tien}                 //div[@class='chat-list-item'][1]
${button_dropdown_quan_ly_page}       //i[@class='far fa-angle-down']
${button_close_popup_quangcao_fb}     //span[@aria-hidden="true"]
${textbox_email}                      //*[@id='email']
${textbox_pass}                       //*[@id='pass']
${button_login}                       //button[@name='login']
${textbox_viet_binh_luan}             //span[text()='Chat trực tiếp']/following::div[text()='Viết bình luận...']/../div[@aria-label]/p
${video_watch_livestream}             //div[@aria-label="Video trên Facebook Watch"]//following::video
${btn_chat_truc_tiep}                 //span[text()='Chat trực tiếp']
${lable_notfound_text}                //div[@class="livestream-connect-notfound-text"]
${livestream_dang_phat_truc_tiep}     (//span[text()=" đang phát trực tiếp."]/ancestor::div[1]/following-sibling::div//child::span)[1]/span/span[2]

*** Keywords ***
Tạo hàng hóa livestream
    [Arguments]    ${so_luong}
    FOR    ${i}    IN RANGE    ${so_luong}
        ${random_number}   evaluate     ${i}+1
        ${ma_hh}    catenate    LS0${random_number}
        ${ten_hh}       catenate    Áo livesteam 0${random_number}
        Kiểm tra hàng hóa KV đã được tạo    ${ma_hh}    ${ten_hh}
    END

Đăng nhập acc facebook và comment vào luồng livestream
    [Arguments]    ${URL}    ${email_fb}     ${pass_fb}    ${url_fb}
    Open browser url                    ${URL}   ${browser}
    Wait until page finish loading
    wait element and input text         ${textbox_email}        ${email_fb}
    wait element and input text         ${textbox_pass}         ${pass_fb}
    wait element and click              ${button_login}
    Wait until page finish loading
    go to                               ${url_fb}
    wait element and click              ${livestream_dang_phat_truc_tiep}
    ${check}    run keyword and return status    Wait for element to appear on page       ${textbox_viet_binh_luan}
    run keyword if    '${check}'=='False'        SeleniumLibrary.click element at coordinates        ${video_watch_livestream}      10    10
    ${length}    get length    ${list_comment}
    FOR    ${i}     IN RANGE    ${length}
        ${numbers}=    Evaluate    random.sample(range(0, ${length}), 1)    random
        ${numbers}      set variable    ${numbers}[0]
        ${sdt}    generate random string    8    [NUMBERS]
        ${sdt}      catenate            09${sdt}
        ${so_luong}    Evaluate    random.sample(range(1, 9), 1)    random
        ${so_luong}     set variable    ${so_luong}[0]
        ${noi_dung}     catenate    ${tu_khoa} ${so_luong} ${sdt} ${list_comment}[${numbers}]
        wait element and input text         ${textbox_viet_binh_luan}     ${noi_dung}
        press keys                          None     ENTER
        ${s}    Evaluate    random.sample(range(10, 20), 1)    random
        ${s}    set variable    ${s}[0]
        sleep   ${s}s
    END

Đăng nhập acc facebook và comment nội dung đúng cú pháp vào luồng livestream
    [Arguments]    ${URL}    ${email_fb}     ${pass_fb}    ${url_fb}     ${tu_khoa}
    Open browser url                    ${URL}   ${browser}
#    Wait until page finish loading
    wait element and input text         ${textbox_email}        ${email_fb}
    wait element and input text         ${textbox_pass}         ${pass_fb}
    wait element and click              ${button_login}
    Wait until page finish loading
    go to                               ${url_fb}
    wait element and click              ${livestream_dang_phat_truc_tiep}
    ${check}    run keyword and return status    Wait for element to appear on page       ${textbox_viet_binh_luan}
    run keyword if    '${check}'=='False'        SeleniumLibrary.click element at coordinates        ${video_watch_livestream}      10    10
    ${sdt}    generate random string    7    [NUMBERS]
    ${sdt}      catenate            098${sdt}
    ${so_luong}    Evaluate    random.sample(range(1, 9), 1)    random
    ${so_luong}     set variable    ${so_luong}[0]
    ${noi_dung}    catenate    ${tu_khoa} ${so_luong} ${sdt}
    wait element and input text         ${textbox_viet_binh_luan}     ${noi_dung}
    press keys                          None     ENTER
    set test variable    ${so_luong}    ${so_luong}

Đăng nhập acc facebook và comment nội dung sai cú pháp vào luồng livestream
    [Arguments]    ${URL}    ${email_fb}     ${pass_fb}    ${url_fb}
    Open browser url                    ${URL}   ${browser}
#    Wait until page finish loading
    wait element and input text         ${textbox_email}        ${email_fb}
    wait element and input text         ${textbox_pass}         ${pass_fb}
    wait element and click              ${button_login}
    Wait until page finish loading
    go to                               ${url_fb}
    wait element and click              ${livestream_dang_phat_truc_tiep}
    ${check}    run keyword and return status    Wait for element to appear on page       ${textbox_viet_binh_luan}
    run keyword if    '${check}'=='False'        SeleniumLibrary.click element at coordinates        ${video_watch_livestream}      10    10
    ${sdt}    generate random string    7    [NUMBERS]
    ${sdt}      catenate            098${sdt}
    wait element and input text         ${textbox_viet_binh_luan}     ${sdt}
    press keys                          None     ENTER

Kiểm tra danh sách fanpage đã được kết nối
    [Arguments]    ${ten_page_fb}    ${access_token_user_fb}
    ${id_page}    Lấy pageId trong danh sách facebook page    ${ten_page_fb}
    ${resp}     run keyword if    '${id_page}'=='0'    Thêm kết nối fanpage facebook theo tên page    ${access_token_user_fb}     ${ten_page_fb}

Kiểm tra hiển thị tất cả bài đăng phát trực tiếp của cả 2 page trong danh sách phát trực tiếp
    [Arguments]    ${live_id_1}     ${live_id_2}
    ${response}    Lấy thông tin tất cả sự kiện phát trực tiếp
    should contain    ${response.text}    ${live_id_1}
    should contain    ${response.text}    ${live_id_2}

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

Tạo sự kiên phát trực tiếp có hàng hóa livestream và lấy mã sự kiện
    [Arguments]    ${ten_page_fb}    ${access_token_user_fb}    ${list_cu_phap}     ${ma_hh_kv}     ${tu_khoa}=random     ${ten_su_kien}=random        ${auto_printing}=true   ${auto_creating_order}=true   ${tu_dong_them_kh}=true   ${warning_out_of_quantity}=false
    ${response}    Tạo sự kiên phát trực tiếp có hàng hóa livestream và từ khóa     ${ten_page_fb}    ${access_token_user_fb}    ${list_cu_phap}     ${ma_hh_kv}     ${tu_khoa}     ${ten_su_kien}        ${auto_printing}   ${auto_creating_order}   ${tu_dong_them_kh}   ${warning_out_of_quantity}
    ${live_id}      get value from json      ${response.json()}    $..id
    set test variable    ${live_id}    ${live_id}[0]
    ${tu_khoa}      get value from json      ${response.json()}    $..ProductKey
    ${tu_khoa}    convert to string    ${tu_khoa}
    ${tu_khoa}    remove string    ${tu_khoa}    [    '    ]
    set test variable    ${tu_khoa_comment}    ${tu_khoa}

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

Kiểm tra đã có livestream trên facebook và kết nối với sự kiện phát trực tiếp có từ khóa và hàng hóa livestream
    [Arguments]    ${ten_page_fb}       ${access_token_user_fb}    ${ma_su_kien}        ${product_key}     ${ma_hh_kv}
    FOR    ${i}    IN RANGE    ${retry}
        ${resp1}   Get link livestream facebook trên page      ${ten_page_fb}    ${access_token_user_fb}
        ${video_id_lst}    get value from json    ${resp1.json()}     $..data[?(@.live_status=='LIVE')].id
        ${check}  run keyword and return status    Should Not Be Empty     ${video_id_lst}
        run keyword if      ${check}   Kết nối livetream với sự kiện phát trực tiếp có từ khóa và hàng hóa livestream    ${ten_page_fb}       ${access_token_user_fb}    ${ma_su_kien}        ${product_key}     ${ma_hh_kv}
        exit for loop if    ${check}
        run keyword if     '${check}' == 'False'       sleep    10s
        run keyword if     '${i}'=='5'    fail    Không có livestream đang phát trực tiếp trên page
    END

Kiểm tra đã có livestream trên facebook và kết nối livetream với sự kiện phát trực tiếp
    [Arguments]    ${ten_page_fb}       ${access_token_user_fb}    ${ma_su_kien}
    FOR    ${i}    IN RANGE    ${retry}
        ${resp1}   Get link livestream facebook trên page      ${ten_page_fb}    ${access_token_user_fb}
        ${video_id_lst}    get value from json    ${resp1.json()}     $..data[?(@.live_status=='LIVE')].id
        ${check}  run keyword and return status    Should Not Be Empty     ${video_id_lst}
        run keyword if      ${check}   Kết nối livetream với sự kiện phát trực tiếp        ${ten_page_fb}       ${access_token_user_fb}    ${ma_su_kien}
        exit for loop if    ${check}
        run keyword if     '${check}' == 'False'       sleep    10s
        run keyword if     '${i}'=='5'    fail    Không có livestream đang phát trực tiếp trên page
    END

Kiểm tra không có sự kiện phát trực tiếp
    [Arguments]    @{check_msg}
    wait until element is visible     ${lable_notfound_text}
    ${text}    get text    ${lable_notfound_text}
    should contains        ${text}     @{check_msg}