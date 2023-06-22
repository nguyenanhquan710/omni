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
Kiểm tra cài đặt phát trực tiếp khi đã setting tại thiết lập chung
    [Tags]      KOL-21150    system      livestream
    Tạo thiết lập livestream    ${page_fb_1}    ${list_cu_phap_mac_dinh}
    Đăng nhập quản lý trên Kiotviet                 ${web_url}    ${account}    ${password}
    Đăng nhập Facebook Pos                          ${email_fb}   ${pass_fb}
    sale_online.Chuyển đổi page                     ${page_fb_1}
    Click phát trực tiếp
    Bỏ qua guideline "Đã Hiểu"
    Click tạo sự kiện và chọn page facebook         ${page_fb_1}
    Check các cài đặt đúng mặc định
*** Keywords ***
Click tạo sự kiện và chọn page facebook
    [Arguments]    ${ten_fb}
    wait element and click    ${button_tao_su_kien}
    run keyword and ignore error        wait element and click     ${button_tiep_theo}
    run keyword and ignore error        wait element and click     ${button_tiep_theo}
    run keyword and ignore error        wait element and click     ${button_tiep_theo}
    run keyword and ignore error        wait element and click     ${button_tiep_theo}
    run keyword and ignore error        wait element and click     ${button_da_hieu}
    wait element and click    ${button_chon_trang_fb}
    seleniumlibrary.mouse over       ${option_chon_trang_fb}
    seleniumlibrary.Scroll Element Into View        //li[text()='${ten_fb}']
    SeleniumLibrary.click element    //li[text()='${ten_fb}']

Check các cài đặt đúng mặc định
    page should contain element    ${item_cu_phap_tu_khoa}
    page should contain element    ${item_cu_phap_so_luong}
    page should not contain element    ${item_cu_phap_sdt}
    page should contain element    ${togle_tu_dong_in_binh_luan_active}
    page should contain element    ${togle_tu_dong_tao_don_hang_active}
    page should contain element    ${togle_tu_dong_them_khach_hang_active}
    page should contain element    ${togle_canh_bao_het_hang_deactive}

*** Variables ***
${button_tao_su_kien}                   //span[text()='Tạo sự kiện']
${button_tiep_theo}                     //a[text()='Tiếp theo']
${button_da_hieu}                       //a[text()='Đã hiểu']
${button_chon_trang_fb}                 //span[text()='Chọn trang Facebook']
${option_chon_trang_fb}                 //li[text()='Chọn trang Facebook']
${togle_tu_dong_in_binh_luan_active}    //div[text()='Tự động in bình luận']/following-sibling::span[@class="toggle-new active"]
${togle_tu_dong_tao_don_hang_active}    //div[text()='Tự động tạo đơn đặt hàng']/parent::*/following-sibling::span[@class="toggle-new active"]
${togle_tu_dong_them_khach_hang_active}     //div[text()='Tự động thêm khách hàng']/parent::*/following-sibling::span[@class="toggle-new active"]
${togle_canh_bao_het_hang_deactive}     //div[text()='Cảnh báo hết hàng']/parent::*/following-sibling::span[@class="toggle-new"]
${item_cu_phap_tu_khoa}                 //div[@class="livestream-rule flex-wrap"]//span[text()='Từ khóa']
${item_cu_phap_so_luong}                //div[@class="livestream-rule flex-wrap"]//span[text()='Số lượng']
${item_cu_phap_sdt}                     //div[@class="livestream-rule flex-wrap"]//span[text()='Số điện thoại']
