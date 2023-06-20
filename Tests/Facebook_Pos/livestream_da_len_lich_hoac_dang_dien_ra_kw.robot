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
${binh_luan_cuoi_cung}                  (//div[@style="text-align: start;"])[last()]
${button_edit_binh_luan_cuoi_cung}      (//div[@aria-label="Chỉnh sửa hoặc xóa bình luận này"])[last()]
${button_chinh_sua}                  //span[text()='Chỉnh sửa']
${textbox_sua_binh_luan}             //span[@data-lexical-text="true"]/parent::*
${button_xoa_binh_luan}              (//span[text()='Xóa'])[last()]

*** Keywords ***
Chỉnh sửa bình luận không đúng cú pháp thành đúng cú pháp
    [Arguments]    ${tu_khoa}
    Mouse Over                ${binh_luan_cuoi_cung}
    wait element and click    ${button_edit_binh_luan_cuoi_cung}
    wait element and click    ${button_chinh_sua}
    ${sdt}    generate random string    8    [NUMBERS]
    ${sdt}      catenate            09${sdt}
    ${so_luong}    Evaluate    random.sample(range(1, 9), 1)    random
    ${so_luong}     set variable    ${so_luong}[0]
    ${noi_dung}     catenate    ${tu_khoa} ${so_luong} ${sdt}
    Press Keys      ${textbox_sua_binh_luan}      CTRL+a
    sleep    1s
    press keys    None    BACKSPACE
    wait element and input text    (//div[@aria-label="Viết bình luận..."])[last()]    ${noi_dung}
    press keys                          None     ENTER

Chỉnh sửa bình luận đúng cú pháp thành sai cú pháp
    Mouse Over                ${binh_luan_cuoi_cung}
    wait element and click    ${button_edit_binh_luan_cuoi_cung}
    wait element and click    ${button_chinh_sua}
    ${sdt}    generate random string    8    [NUMBERS]
    ${sdt}      catenate            09${sdt}
    Press Keys      ${textbox_sua_binh_luan}      CTRL+a
    sleep    1s
    press keys    None    BACKSPACE
    wait element and input text    (//div[@aria-label="Viết bình luận..."])[last()]    ${sdt}
    press keys                          None     ENTER

Xóa bình luận
    Mouse Over                ${binh_luan_cuoi_cung}
    wait element and click    ${button_edit_binh_luan_cuoi_cung}
    wait element and click    ${button_xoa_binh_luan}
    wait element and click    ${button_xoa_binh_luan}

Lấy tổng số bình luận của livestream và tạo biến gán cho tổng số bình luận
    [Arguments]    ${live_id}       ${number}
    ${total_comment}    Lấy tổng số bình luận trực tiếp trên livestream         ${live_id}
    set test variable    ${total_comment_${number}}      ${total_comment}

Kiểm tra tổng số bình luận tăng khi có bình luận mới
    [Arguments]    ${live_id}       ${tong_so_binh_luan_ban_dau}
    FOR    ${i}    IN RANGE    ${retry}
        ${tong_so_binh_luan_hien_tai}    Lấy tổng số bình luận trực tiếp trên livestream         ${live_id}
        ${value}    evaluate    ${tong_so_binh_luan_hien_tai}-${tong_so_binh_luan_ban_dau}
        ${check}    run keyword and return status    should be equal as strings    1      ${value}
        exit for loop if    ${check}
        run keyword if     '${i}'=='4'    fail     tổng số bình luận KHÔNG tăng khi có bình luận mới
        sleep    3s
    END

Lấy số lượng bình luận đúng cú pháp
    [Arguments]    ${live_id}
    sleep    3s
    ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       ${live_id}
    ${total_comment}    set variable    ${response.json()['data']['totalComments']}
    ${total_valid_comments}    set variable    ${response.json()['data']['totalValidComments']}
    set test variable    ${binh_luan_dung_cu_phap}    ${total_valid_comments}
    set test variable    ${total_comment}            ${total_comment}

Lấy số lượng bình luận sai cú pháp
    [Arguments]    ${live_id}
    sleep    3s
    ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       ${live_id}
    ${total_comment}    set variable    ${response.json()['data']['totalComments']}
    ${total_valid_comments}    set variable    ${response.json()['data']['totalValidComments']}
    set test variable    ${binh_luan_dung_cu_phap}    ${total_valid_comments}
    set test variable    ${total_comment}            ${total_comment}
    ${binh_luan_sai_cu_phap}    evaluate    ${total_comment}-${binh_luan_dung_cu_phap}
    set test variable    ${so_binh_luan_sai_cu_phap}   ${binh_luan_sai_cu_phap}

Kiểm tra có thêm bình luận sai cú pháp
    [Arguments]    ${live_id}    ${so_binh_luan_sai_cu_phap}
    FOR    ${i}    IN RANGE    ${retry}
        ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       ${live_id}
        ${total_comment}    set variable    ${response.json()['data']['totalComments']}
        ${total_valid_comments}    set variable    ${response.json()['data']['totalValidComments']}
        ${binh_luan_sai_cu_phap}    evaluate    ${total_comment}-${total_valid_comments}
        ${value}    evaluate    ${binh_luan_sai_cu_phap}-${so_binh_luan_sai_cu_phap}
        ${check}    run keyword and return status    should be equal as strings    ${value}    1
        exit for loop if    ${check}
        run keyword if     '${i}'=='4'    fail     KHÔNG có thêm bình luận sai cú pháp
        sleep    3s
    END

Kiểm tra có thêm bình luận đúng cú pháp
    [Arguments]    ${live_id}    ${so_binh_luan_dung_cu_phap}
    FOR    ${i}    IN RANGE    ${retry}
        ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       ${live_id}
        ${total_comment}    set variable    ${response.json()['data']['totalComments']}
        ${total_valid_comments}    set variable    ${response.json()['data']['totalValidComments']}
        ${value}    evaluate    ${so_binh_luan_dung_cu_phap}-${total_valid_comments}
        ${check}    run keyword and return status    should be equal as strings    ${value}    1
        exit for loop if    ${check}
        run keyword if     '${i}'=='4'    fail     KHÔNG có thêm bình luận đúng cú pháp
        sleep    3s
    END

Kiểm tra cập nhật lại tổng số các bình luận ĐÚNG CÚ PHÁP tăng thêm 1 trong buổi phát trực tiếp
    [Arguments]    ${live_id}    ${binh_luan_dung_cu_phap}
    FOR    ${i}    IN RANGE    ${retry}
        ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       ${live_id}
        ${total_valid_comments}    set variable    ${response.json()['data']['totalValidComments']}
        ${value}    evaluate    ${total_valid_comments}-${binh_luan_dung_cu_phap}
        ${check}    run keyword and return status    should be equal as strings   ${value}    1
        exit for loop if    ${check}
        run keyword if     '${i}'=='4'    fail     KHÔNG cập nhật lại tổng số các bình luận ĐÚNG CÚ PHÁP trong buổi phát trực tiếp
        sleep    3s
    END

Kiểm tra cập nhật lại tổng số các bình luận ĐÚNG CÚ PHÁP giảm đi 1 trong buổi phát trực tiếp
    [Arguments]    ${live_id}    ${binh_luan_dung_cu_phap}
    FOR    ${i}    IN RANGE    ${retry}
        ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       ${live_id}
        ${total_valid_comments}    set variable    ${response.json()['data']['totalValidComments']}
        ${value}    evaluate    ${total_valid_comments}-${binh_luan_dung_cu_phap}
        ${check}    run keyword and return status    should be equal as strings   ${value}    -1
        exit for loop if    ${check}
        run keyword if     '${i}'=='4'    fail     KHÔNG cập nhật lại tổng số các bình luận ĐÚNG CÚ PHÁP trong buổi phát trực tiếp
        sleep    3s
    END

Kiểm tra tổng doanh thu ước cho các bình luận đúng cú pháp trong buổi phát trực tiếp
    [Documentation]    truyền vào số lượng mua trong comment trên facebook
    [Arguments]     ${so_luong}     ${ma_hh_kv}
    FOR    ${i}    IN RANGE    ${retry}
        ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       LIVE000070
        ${tong_doanh_thu}    set variable    ${response.json()['data']['revenue']}
        ${info}          Lấy thông tin hàng hóa KV    ${ma_hh_kv}
        ${price}       set variable     ${info['Data'][0]['BasePrice']}
        ${total}    evaluate    ${price}*${so_luong}
        ${check}    run keyword and return status      should be equal as strings    ${tong_doanh_thu}     ${total}
        exit for loop if    ${check}
        run keyword if     '${i}'=='4'    fail     tổng doanh thu không tăng
        sleep    3s
    END

Kiểm tra thông tin bài phát trực tiếp Facebook đã kết nối
    [Arguments]    ${live_id}
    ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       ${live_id}
    should contain    ${response.text}      totalComments
    should contain    ${response.text}      totalOrders
    should contain    ${response.text}      revenue
    should contain    ${response.text}      livestreamId

Lấy số lượng đơn hàng đã chốt trong khi livestream
    [Arguments]    ${live_id}
    ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       ${live_id}
    ${sl_don_hang}    get value from json    ${response.json()}      $..OrderQuantity
    set test variable    ${sl_don_hang}    ${sl_don_hang}[0]

Kiểm tra số lượng đã chốt khi có bình luận đúng cú pháp mới và thêm vào giỏ thành công số lượng = 1
    [Arguments]    ${live_id}    ${sl_don_hang_ban_dau}
    FOR    ${i}    IN RANGE    ${retry}
        ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       ${live_id}
        ${order_quantity}    get value from json    ${response.json()}      $..OrderQuantity
        ${order_quantity}    convert to string    ${order_quantity}[0]
        ${value}    evaluate    ${order_quantity}-${sl_don_hang_ban_dau}
        ${check}    run keyword and return status    should be equal as strings    ${value}    1
        exit for loop if    ${check}
        run keyword if     '${i}'=='4'    fail     số lượng đơn hàng không tăng
        sleep    3s
    END
    set test variable    set test variable    ${sl_don_hang}    ${order_quantity}

Kiểm tra số lượng đã chốt khi update bình luận đúng cú pháp thành không đúng cú pháp
    [Arguments]    ${live_id}    ${sl_don_hang_ban_dau}
    FOR    ${i}    IN RANGE    ${retry}
        ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       ${live_id}
        ${order_quantity}    get value from json    ${response.json()}      $..OrderQuantity
        ${order_quantity}    convert to string    ${order_quantity}[0]
        ${value}    evaluate    ${order_quantity}-${sl_don_hang_ban_dau}
        ${check}    run keyword and return status    should be equal as strings    ${value}    -1
        exit for loop if    ${check}
        run keyword if     '${i}'=='4'    fail     số lượng đơn hàng không tăng
        sleep    3s
    END
    set test variable    set test variable    ${sl_don_hang}    ${order_quantity}

Kiểm tra số lượng đã chốt khi xóa bình luận
    [Arguments]    ${live_id}    ${sl_don_hang_ban_dau}
    FOR    ${i}    IN RANGE    ${retry}
        ${response}    Lấy thông tin chi tiết của sự kiện phát trực tiếp       ${live_id}
        ${order_quantity}    get value from json    ${response.json()}      $..OrderQuantity
        ${order_quantity}    convert to string    ${order_quantity}[0]
        ${value}    evaluate    ${order_quantity}-${sl_don_hang_ban_dau}
        ${check}    run keyword and return status    should be equal as strings    ${value}    -1
        exit for loop if    ${check}
        run keyword if     '${i}'=='4'    fail     số lượng đơn hàng không tăng
        sleep    3s
    END
    set test variable    set test variable    ${sl_don_hang}    ${order_quantity}





















