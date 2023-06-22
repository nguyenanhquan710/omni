*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot

*** Keywords ***
Đăng nhập Facebook Pos
    [Arguments]    ${email}     ${pass}
    go to       ${url_sale_online}
    wait element and click                  ${button_dang_nhap_fb}
    wait element and input text             ${input_email_fb}       ${email}
    SeleniumLibrary.input text              ${input_password_fb}    ${pass}
    SeleniumLibrary.click element                           ${button_login_fb}
    run keyword and ignore error            wait element and click      ${button_close_popup_quangcao_fb}       10s
    run keyword and ignore error            wait element and click     ${button_tiep_tuc_duoi_tk_fb}
    SeleniumLibrary.wait until element is visible           ${view_chatbox}
    SeleniumLibrary.wait until element is not visible       ${icon_loading}         15s
    run keyword and ignore error            wait element and click    ${button_close_popup_quangcao_fb}    20s

Đăng nhập facebook
    [Arguments]    ${email}     ${pass}
    wait element and input text     ${input_email_fb}       ${email}
    SeleniumLibrary.input text                      ${input_password_fb}    ${pass}
    wait element and click          ${button_login_fb}
    SeleniumLibrary.wait until element is visible   ${button_tiep_tuc_dang_nhap}
    click element using js          ${button_tiep_tuc_dang_nhap}

Thêm kết nối facebook
    [Arguments]    ${email}     ${pass}
    wait element and click          ${button_fbpos}
    @{windows}                      get window handles
    switch window                   ${windows}[1]
    wait element and click          ${button_dang_nhap_fb}
    wait element and input text     ${input_email_fb}       ${email}
    input text                      ${input_password_fb}    ${pass}
    click element                   ${button_login_fb}
    wait element and click          ${button_tiep_tuc_duoi_tk_fb}
    wait until element is visible   ${view_chatbox}
    run keyword and ignore error    wait element and click    ${button_tat_qc_fbpos}
    ${check}    run keyword and return status    wait until element is not visible     ${button_tat_qc_fbpos}
    run keyword if     ${check}     click element using js     ${button_tat_qc_fbpos}

Chuyển đổi page
    [Arguments]     ${ten_page}
    wait element and click                          ${dropdown_danh_sach_page}
    sleep    1s
    wait element and click                  //span[@class='name-page' and text()='${ten_page}']
    wait until element is not visible       ${icon_loading}         30s
    run keyword and ignore error            wait until element is visible           ${label_loading_item}
    wait until element is not visible       ${label_loading_item}

Kiểm tra gộp fanpage thành công
    wait until element is visible           ${label_gop_page}

Gộp page
    [Arguments]     ${ten_page_1}   ${ten_page_2}
    click element               ${dropdown_danh_sach_page}
    sleep    1s
    click element               ${button_gop_trang}
    click element using js      //label[@class='checkbox-btn' and preceding-sibling::a/span[text()='${ten_page_1}']]/span
    click element using js      //label[@class='checkbox-btn' and preceding-sibling::a/span[text()='${ten_page_2}']]/span
    click element               ${button_dong_y_gop_trang}
    wait until element is not visible       ${icon_loading}         15s

Mở facebook messenger trên tab khác
    execute javascript    window.open('')
    get window titles
    switch window    title=undefined
    go to   https://www.facebook.com/messages

Nhắn tin vào page
    [Arguments]    ${ten_page}
    wait until element is visible       //div[@role="gridcell"]//span[text()="${ten_page}"]      10s
    click element                       //div[@role="gridcell"]//span[text()="${ten_page}"]
    ${random_str}                       generate random string      5     [LETTERS]
    set test variable                   ${tin_nhan}                 ${random_str}
    sleep   5s
    wait until element is visible       ${input_nhap_tin_nhan}
    input text                          ${input_nhap_tin_nhan}      ${random_str}
    wait element and click              ${button_gui_tin_nhan}
    @{windows}                          get window handles
    switch window                       ${windows}[0]

Bình luận vào page
#    [Arguments]    ${fb_link}=https://www.facebook.com/permalink.php?story_fbid=327857792508541&id=101837475110575       ${user}=Thiên Thiên
    [Arguments]    ${fb_link}=https://www.facebook.com/permalink.php?story_fbid=pfbid02AUStJ2g7EXVLVHmNBAFGv6ztBX3GsLXp3F3bwRGCyFfunEvRczAAmdAFYVWTdT13l&id=101837475110575      ${user}=Thùy Minh
    go to                               ${fb_link}
    wait until page finish loading
#    wait element and click              ${button_chon_vai_tro}
#    wait element and click              //div[@role='menu']//span[text()='${user}']
#    sleep   1s
    ${random_str}                       generate random string      5     [LETTERS]
    set test variable                   ${binh_luan}                ${random_str}
    wait element and input text         ${input_nhap_binh_luan}     ${random_str}
    press keys                          ${input_nhap_binh_luan}     ENTER
    @{windows}                          get window handles
    switch window                       ${windows}[0]

Kiểm tra tin nhắn mới
    [Arguments]    ${tin_nhan}
    wait until element is visible       //span[@class='conversation-description' and text()='${tin_nhan}']     15s

Kiểm tra bình luận mới
    [Arguments]    ${binh_luan}
    wait until element is visible       //span[@class='conversation-description' and text()='${binh_luan}']     60s

Kiểm tra chi tiết tin nhắn
    [Arguments]    ${tin_nhan}
    wait element and click              ${item_danh_sach_chat_1st}
#    wait until element is visible       //span[@class='conversation-description' and contains(text(),'${tin_nhan}')]     15s
#    wait element and click              //span[@class='conversation-description' and contains(text(),'${tin_nhan}')]
    wait until element is visible       //div[@class='message-box']//span[text()='${tin_nhan}']

Kiểm tra chi tiết bình luận
    [Arguments]    ${binh_luan}
    wait until element is visible       //span[@class='conversation-description' and contains(text(),'${binh_luan}')]     15s
    wait element and click              //span[@class='conversation-description' and contains(text(),'${binh_luan}')]
    wait until element is visible       //div[@class='message-box']//span[text()='${binh_luan}']

Trả lời tin nhắn/bình luận từ facebook pos
    reload page
    run keyword and ignore error        wait until element is visible       ${label_loading_item}       15s
    wait element and click              ${item_danh_sach_chat_1st}
    run keyword and ignore error        wait element and click              ${popup_tao_kh_map_voi_dia_chi}
    run keyword and ignore error        click element at coordinates        ${label_ten_fanpage}      0    0
    ${random_str}                       generate random string      5     [LETTERS]
    set test variable                   ${tin_nhan}                         ${random_str}
    set test variable                   ${binh_luan}                        ${random_str}
#    wait element and input text         ${textarea_tra_loi_tin_nhan}        ${random_str}
    press keys                          ${textarea_tra_loi_tin_nhan}        ${random_str}
    click element                       ${button_gui_tin_nhan_fbpos}
    wait until element is visible       //span[text()='${binh_luan}']

Xóa bình luận
    [Arguments]    ${binh_luan}
    reload page
    run keyword and ignore error        wait until element is visible       ${label_loading_item}
    wait element and click              ${menu_binh_luan}
    wait element and click              ${item_danh_sach_chat_1st}
    reload page
    wait element and click              ${item_danh_sach_chat_1st}
    run keyword and ignore error        wait element and click              ${popup_tao_kh_map_voi_dia_chi}
    run keyword and ignore error        click element at coordinates        ${label_ten_fanpage}      0    0
    wait element and click              //div[preceding-sibling::div[@class='comment-content-primary' and div//span[text()='${binh_luan}']] and @class='comment-actions']//a[text()='Xóa']
    wait element and click              ${button_dong_y}
    wait until element is visible       ${popup_xoa_binh_luan_thanh_cong}

Chờ tin nhắn/bình luận cập nhật vào fb pos
    [Arguments]    ${text}
    wait until element is visible       //div[@class='conversation-info-chat']/span[text()='${text}']   30s

Gửi tin nhắn từ bình luận facebook pos
    wait element and click              ${menu_binh_luan}
    wait element and click              ${item_danh_sach_chat_1st}
    run keyword and ignore error        wait element and click              ${popup_tao_kh_map_voi_dia_chi}
    run keyword and ignore error        click element at coordinates        ${label_ten_fanpage}      0    0
    wait element and click              ${icon_gui_tin_nhan}
    ${random_str}                       generate random string      5     [LETTERS]
    set test variable                   ${tin_nhan_reply}                 ${random_str}
    sleep   1s
    click element at coordinates        ${textarea_tin_nhan_reply}        0       0
    press keys                          ${textarea_tin_nhan_reply}        ${random_str}
    click element                       ${icon_gui_tin_nhan_reply}

Kiểm tra nội dung tin nhắn gửi tới messenger
    @{windows}                          get window handles
    switch window                       ${windows}[1]
    click element                       ${icon_messenger}
    wait until element is visible       //div[text()='${tin_nhan_reply}']
    switch window                       ${windows}[0]

Đăng bài viết mới
    click element                       ${button_tao_bai_viet_moi}
    ${random_str}                       generate random string      5     [LETTERS]
    set test variable                   ${bai_viet_moi}                     ${random_str}
    wait element and input text         ${textarea_noi_dung_bai_viet}       ${bai_viet_moi}
    click element                       ${button_dang_ngay}
    click element                       ${button_dong_y}

Kiếm tra bài viết mới được tạo thành công
    [Arguments]    ${page}
    wait until element is visible    //div[@aria-label='Đăng bài lên fanpage ${page} thành công']

Vào menu tạo bài viết mới
    wait element and click              ${menu_setting}
    wait element and click              ${menu_bai_viet}
    wait until element is visible       ${button_tao_bai_viet_moi}

Chuyển sang tab tin nhắn
    wait element and click              ${tab_tin_nhan}

Xem thông tin khách hàng đầu tiên
    wait element and click              ${item_danh_sach_chat_1st}
    run keyword and ignore error        wait element and click              ${popup_tao_kh_map_voi_dia_chi}
    run keyword and ignore error        click element at coordinates        ${label_ten_fanpage}      0    0

Xóa thông tin khách hàng
    wait element and click              ${button_sua_thong_tin_kh}
    wait element and click              ${button_xoa_thong_tin_kh}
    press keys                          ${input_ten_kh}     CTRL+a+BACKSPACE
    Clear text using JS                 ${input_ten_kh}
    click element                       ${button_luu}

Thêm mới thông tin khách hàng
    wait element and click              ${button_them_moi_kh}
    ${sdt}       generate random string     7    [NUMBERS]
    ${sdt}       catenate    09${sdt}
    ${dia_chi}   generate random string     5    [LETTERS]
    set test variable                   ${sdt}                  ${sdt}
    set test variable                   ${dia_chi}              ${dia_chi}
    wait element and input text         ${input_sdt_kh}         ${sdt}
    wait element and input text         ${input_dia_chi_kh}     ${dia_chi}
    click element                       ${button_luu}

Kiểm tra khách hàng đã tạo
    wait until element is visible       ${button_sua_thong_tin_kh}

Tạo đơn hàng với 1 sản phẩm bất kỳ
    wait element and click              ${button_tao_don}
    run keyword and ignore error        click element             ${button_chuyen_sang_dat_hang}
    wait element and click              ${item_san_pham_dau_tien}
    run keyword and ignore error        wait until element is visible    ${popup_icon_qr_code}
    run keyword and ignore error        click element at coordinates     ${label_dat_hang_hoac_hoa_don}   0   0
    click element                       ${button_dat_hang}
    wait until element is visible       ${popup_giao_dich_cap_nhat_success}     10s
    ${ma_dh_kv}     wait element and get text    ${label_ma_dh}
    [Return]    ${ma_dh_kv}

Tạo hóa đơn với 1 sản phẩm bất kỳ
    wait element and click              ${button_tao_don}
    run keyword and ignore error        click element       ${button_chuyen_sang_hoa_don}
    wait element and click              ${item_san_pham_dau_tien}
    run keyword and ignore error        wait until element is visible    ${popup_icon_qr_code}
    run keyword and ignore error        click element at coordinates     ${label_dat_hang_hoac_hoa_don}   0   0
    click element                       ${button_hoan_thanh}
    wait until element is visible       ${popup_giao_dich_cap_nhat_success}
    ${ma_hd_kv}     wait element and get text    ${label_ma_dh}
    [Return]    ${ma_hd_kv}

Tắt tùy chỉnh in khi tạo hóa đơn
    wait element and click              ${icon_print_setting}
    click element                       ${switch_tat_in_hoa_don}

Tắt tùy chỉnh in khi tạo đơn hàng
    wait element and click              ${icon_print_setting}
    click element                       ${switch_tat_in_dat_hang}

Tắt tùy chỉnh in khi tạo giao hàng
    wait element and click              ${icon_print_setting}
    click element                       ${switch_tat_in_giao_hang}

Vào menu quản lý đơn hàng
    wait element and click              ${menu_setting}
    wait element and click              ${menu_quan_ly_don_hang}

Tạo hóa đơn từ đơn hàng
    [Arguments]    ${ma_dh}
    wait until element is visible       //td[preceding-sibling::td[contains(@class,'order-code') and text()='${ma_dh}']]/span[text()='Phiếu tạm']   10s
    mouse over                          //td[preceding-sibling::td[contains(@class,'order-code') and text()='${ma_dh}']]/span[text()='Phiếu tạm']
    click element                       //td[preceding-sibling::td[contains(@class,'order-code') and text()='${ma_dh}']]/a/span[text()='Tạo hóa đơn']
    sleep    1s
    @{windows}                          get window handles
    switch window                       ${windows}[1]
    wait element and click              ${button_hoan_thanh}
    wait until element is visible       ${popup_giao_dich_cap_nhat_success}
    ${ma_hd_kv}                         wait element and get text    ${label_ma_dh}
    switch window                       ${windows}[0]
    [Return]    ${ma_hd_kv}

Lấy tổng số hội thoại
    sleep    5s
    wait until element is visible       ${label_tong_so_hoi_thoai}      10s
    ${tong}     get text                ${label_tong_so_hoi_thoai}
    [Return]    ${tong}

Click phát trực tiếp
    wait element and click      ${menu_setting}     timeout=30s
    wait element and click      ${lable_phat_truc_tiep}

Bỏ qua guideline "Đã Hiểu"
    ${check}    run keyword and return status    seleniumlibrary.wait until element is visible    ${button_guideline}
    run keyword if      ${check}     seleniumlibrary.click element     ${button_guideline}

Click kết nối sự kiện đã lên lịch đầu tiên
    wait element and click      ${lable_event_dau_tien}

click xem chi tiết sự kiện phát trực tiếp đang diễn ra đầu tiên
    wait element and click              ${label_xem_chi_tiet_event_dau_tien}

Ẩn bình luận đầu tiên trong danh sách bình luận trực tiếp
    wait element and click              ${button_3_cham_dau_tien}
    wait element and click              ${button_an_binh_luan}
    seleniumlibrary.wait until element is visible     ${noti_an_binh_luan_thanh_cong}   timeout=10s

Hiển thị bình luận đầu tiên trong danh sách bình luận trực tiếp
    wait element and click              ${button_3_cham_dau_tien}
    wait element and click              ${button_hien_thi_binh_luan}
    seleniumlibrary.wait until element is visible     ${noti_hien_binh_luan_thanh_cong}   timeout=10s

*** Variables ***
${url_sale_online}                      ${fb_pos_web_url}/saleonlinev2/#/
${button_guideline}                     //div[.='Chuẩn bị kịch bản phát trực tiếp để liên kết với bài livestream trên Facebook']/following-sibling::div[@class="introjs-tooltipbuttons"]/a
${lable_event_dau_tien}                 (//span[.='Đã lên lịch']/parent::td/following-sibling::td//span[@class="btn-icon btn-icon-sm btn-icon-transparent"])[1]
${label_xem_chi_tiet_event_dau_tien}    (//span[.='Đang diễn ra']/parent::td/following-sibling::td//span[@class="btn-icon btn-icon-sm btn-icon-transparent ng-star-inserted"])[1]
${button_3_cham_dau_tien}               (//span[@class="btn-icon btn-icon-sm btn-icon-transparent ng-star-inserted" and @outsideclick="true"])[1]
${button_an_binh_luan}                  //li[text()='Ẩn bình luận']
${button_hien_thi_binh_luan}            //li[text()='Hiển thị']
${noti_an_binh_luan_thanh_cong}         //div[text()=' Ẩn bình luận thành công ']
${noti_hien_binh_luan_thanh_cong}       //div[text()=' Hiện bình luận thành công ']
${lable_phat_truc_tiep}                 //span[text()='Phát trực tiếp']
${button_fbpos}                         //kv-ol-fbpos-button
${button_dang_nhap_fb}                  //button[text()=' Đăng nhập Facebook ']
${input_email_fb}                       //input[@id='email']
${input_password_fb}                    //input[@id='pass']
${button_login_fb}                      //button[@id='loginbutton']
${button_tiep_tuc_duoi_tk_fb}           //div[preceding-sibling::div/div[@aria-label='Chỉnh sửa cài đặt']]
${view_chatbox}                         //chat-box
${button_tat_qc_fbpos}                  //button[@aria-label='Close']
${dropdown_danh_sach_page}              //chat-page-header/div/a
${label_tong_so_hoi_thoai}              //div[@class='conversation-total']/span
${button_gop_trang}                     //a[text()='Gộp trang']
${button_dong_y_gop_trang}              //button[text()='Đồng ý']
${input_search_user_fb_mess}            //input[@placeholder='Tìm kiếm trên Messenger']
${input_nhap_tin_nhan}                  //div[@aria-label='Tin nhắn']/p
${button_gui_tin_nhan}                  //div[@aria-label='Nhấn Enter để gửi']
${icon_badge_mess}                      (//div[contains(@class,'chat-list-item')])[1]//div[@class='badge']
${input_nhap_binh_luan}                 //div[@aria-label='Viết bình luận']/p
${label_loading_item}                   //div[@class='loading-items']
${item_danh_sach_chat_1st}              (//div[contains(@class,'chat-list-item')])[1]
${textarea_tra_loi_tin_nhan}            //textarea[@id='chatReplyTextArea']
${button_gui_tin_nhan_fbpos}            //a[@title='Gửi']
${button_dong_y}                        //button[text()=' Đồng ý ']
${popup_xoa_binh_luan_thanh_cong}       //div[@aria-label='Xóa bình luận thành công']
${button_chon_vai_tro}                  //button[@aria-label='Nút chọn vai trò']
${nut_chon_vai_tro}                     //div[@aria-label="Công cụ chọn vai trò"]
${icon_gui_tin_nhan}                    //a[@title='Gửi tin nhắn']
${textarea_tin_nhan_reply}              //chat-private-reply//textarea[@id='chatReplyTextArea']
${icon_gui_tin_nhan_reply}              //div[preceding-sibling::div/h4[text()='Tin nhắn mới']]//a[@title='Gửi']
${icon_messenger}                       //div[contains(@aria-label,'Messenger') and @role='button']/*[local-name() = 'svg']
${menu_setting}                         (//div[@containerclass='popover-setting'])[last()]
${menu_bai_viet}                        //a/span[text()='Bài viết']
${button_tao_bai_viet_moi}              //a[text()=' Bài viết']
${textarea_noi_dung_bai_viet}           //post-create//textarea
${button_dang_ngay}                     //button[text()='Đăng ngay']
${tab_tin_nhan}                         //span[text()='Tin nhắn']
${button_them_moi_kh}                   //a[@id='addNewCustomer']
${input_sdt_kh}                         //input[@placeholder='Điện thoại']
${input_dia_chi_kh}                     //input[@placeholder='Số nhà, ngõ, hẻm, đường...']
${button_luu}                           //a/span[text()='Lưu']
${button_sua_thong_tin_kh}              //a[@ng-reflect-tooltip='Sửa khách hàng']
${button_xoa_thong_tin_kh}              //a[@title="Xóa khách hàng"]
${input_ten_kh}                         //input[@id='customerName']
${popup_tao_kh_map_voi_dia_chi}         //*[@class="btn-icon btn-map"]
${button_tao_don}                       //a[contains(text(),'Tạo đơn')]
${item_san_pham_dau_tien}               (//div[@class="list-product"]/div/div)[1]
${button_chuyen_sang_dat_hang}          //button[@id="switch-cart" and @ng-reflect-intro-disabled="true"]
${button_chuyen_sang_hoa_don}           //button[@id="switch-cart" and @ng-reflect-intro-disabled="false"]
${button_dat_hang}                      //button[contains(text(),'Đặt hàng')]
${button_hoan_thanh}                    //button[contains(text(),'Hoàn thành')]
${popup_giao_dich_cap_nhat_success}     //div[contains(text(),'Giao dịch được cập nhật thành công')]
${label_ma_dh}                          (//div[@class="list-order"]//div[@class='order order-top'])[1]/span[1 and (contains(text(),'HD') or contains(text(),'DH'))]
${popup_icon_qr_code}                   //div[contains(@class,'highest-index')]//span[text()='Gửi QR']
${label_dat_hang_hoac_hoa_don}          //span[text()='Hóa đơn']|//span[text()='Đặt hàng']
${icon_print_setting}                   (//span[contains(@containerclass,'print')])[1]
${switch_tat_in_hoa_don}                //div[preceding-sibling::div/label[text()='Hóa đơn']]/div/span[@class="toggle active"]
${switch_tat_in_dat_hang}               //div[preceding-sibling::div/label[text()='Đặt hàng']]/div/span[@class="toggle active"]
${switch_tat_in_giao_hang}              //div[preceding-sibling::div/label[text()='Giao hàng']]/div/span[@class="toggle active"]
${icon_loading}                         //div[@class='spinner-container']
${menu_quan_ly_don_hang}                //span[text()='Quản lý đơn hàng']
${label_gop_page}                       //div[@class="show-fanpage-merged"]/span[text()='2 Fanpage']
${label_ten_fanpage}                    //div[@class="info-fanpage-container"]
${menu_binh_luan}                       //span[@class='tab-title' and text()='Bình luận']
${button_close_popup_quangcao_fb}       //span[@aria-hidden="true"]
${button_tiep_tuc_dang_nhap}            //div[@role='button' and contains(@aria-label,'Tiếp tục')]