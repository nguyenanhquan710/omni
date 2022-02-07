*** Settings ***
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Đi đến 'Quản lý người dùng'
    go to   ${url_quan_ly_nguoi_dung}
    wait until page finish loading

Tìm kiếm tên đăng nhập hoặc người dùng
    [Arguments]     ${ten_nguoi_dung}
    wait element and input text    ${textbox_tim_ten_dang_nhap}     ${ten_nguoi_dung}
    press keys     ${textbox_tim_ten_dang_nhap}    ENTER
    Wait until page finish loading
    ${check}    run keyword and return status   wait until element is visible    //strong[.='${ten_nguoi_dung}']
    run keyword if    '${check}'=='False'     FAIL    Người dùng hoặc tên đăng nhập không tồn tại

Click Phân Quyền
    wait element and click    ${lick_phan_quyen}

Click phân quyền cho Giao dịch - Đặt hàng
    ${check}    run keyword and return status    page should contain element    ${label_giao_dich_dat_hang}/preceding-sibling::a[@class="k-minus"]
    run keyword if    '${check}'=='False'    wait element and click    ${label_giao_dich_dat_hang}
    wait until element is visible    ${label_giao_dich_dat_hang}/preceding-sibling::a[@class="k-minus"]

Tích chọn bật chức năng trong Giao dịch - Đặt hàng
    [Arguments]  @{tinh_nang}
    FOR    ${i}    IN   @{tinh_nang}
        ${checkbox_tinh_nang_not_click}      replace string using regexp    ${checkbox_tinh_nang_dat_hang_not_active}    {}    ${i}
        ${check}    run keyword and return status    page should contain element    ${checkbox_tinh_nang_not_click}
        run keyword if    '${check}'=='True'    click element    ${checkbox_tinh_nang_not_click}
    END

Tich chọn tắt chức năng trong Giao dịch - Đặt hàng
    [Arguments]  @{tinh_nang}
    FOR    ${i}    IN   @{tinh_nang}
        ${checkbox_tinh_nang_click}          replace string using regexp    ${checkbox_tinh_nang_dat_hang_active}        {}    ${i}
        ${check}    run keyword and return status    page should contain element    ${checkbox_tinh_nang_click}
        run keyword if    '${check}'=='True'    click element    ${checkbox_tinh_nang_click}
    END

Click phân quyền cho Hàng hoá - Danh mục sản phẩm
    ${check}    run keyword and return status    page should contain element    ${label_hang_hoa_danh_muc_sp}/preceding-sibling::a[@class="k-minus"]
    run keyword if    '${check}'=='False'    wait element and click    ${label_hang_hoa_danh_muc_sp}
    wait until element is visible    ${label_hang_hoa_danh_muc_sp}/preceding-sibling::a[@class="k-minus"]

Tích chọn bật chức năng trong Hàng hoá - Danh mục sản phẩm
    [Arguments]  @{tinh_nang}
    FOR    ${i}    IN   @{tinh_nang}
        ${checkbox_tinh_nang_not_click}      replace string using regexp    ${checkbox_hh_danh_muc_sp_not_active}    {}    ${i}
        ${check}    run keyword and return status    page should contain element    ${checkbox_tinh_nang_not_click}
        run keyword if    '${check}'=='True'    click element    ${checkbox_tinh_nang_not_click}
    END

Click phân quyền cho Hàng hoá - Thiết lập giá
    ${check}    run keyword and return status    page should contain element    ${label_hh_thiet_lap_gia}/preceding-sibling::a[@class="k-minus"]
    run keyword if    '${check}'=='False'    wait element and click    ${label_hh_thiet_lap_gia}
    wait until element is visible    ${label_hh_thiet_lap_gia}/preceding-sibling::a[@class="k-minus"]

Tích chọn bật chức năng trong Hàng hoá - Thiết lập giá
    [Arguments]  @{tinh_nang}
    FOR    ${i}    IN   @{tinh_nang}
        ${checkbox_tinh_nang_not_click}      replace string using regexp    ${checkbox_hh_thiet_lap_gia_not_active}    {}    ${i}
        ${check}    run keyword and return status    page should contain element    ${checkbox_tinh_nang_not_click}
        run keyword if    '${check}'=='True'    click element    ${checkbox_tinh_nang_not_click}
    END

Tích chọn tắt chức năng trong Hàng hoá - Danh mục sản phẩm
    [Arguments]  @{tinh_nang}
    FOR    ${i}    IN   @{tinh_nang}
        ${checkbox_tinh_nang_click}      replace string using regexp    ${checkbox_hh_thiet_lap_gia_active}    {}    ${i}
        ${check}    run keyword and return status    page should contain element    ${checkbox_tinh_nang_click}
        run keyword if    '${check}'=='True'    click element    ${checkbox_tinh_nang_click}
    END

Lưu cập nhật cho phân quyền
    wait element and click    ${button_cap_nhat_phan_quyen}
    Wait Element And Click    ${button_confirm_yes}
    wait until element is not visible    ${button_confirm_yes}
    wait until element is visible    ${toast_message}
    element should contain      ${toast_message}            thành công

Chọn phân quyền Chi nhánh
    [Arguments]    ${ten_chi_nhanh}
    ${label_chon_chi_nhanh_r}    replace string using regexp    ${label_chon_chi_nhanh}    {}    ${ten_chi_nhanh}
    wait element and click     ${label_chon_chi_nhanh_r}
    wait until element is visible     ${textbox_check_phan_quyen}

*** Variables ***
${url_quan_ly_nguoi_dung}                           ${web_url}/#/Users/
${textbox_tim_ten_dang_nhap}                        //input[@placeholder='Tên đăng nhập, người dùng']
${lick_phan_quyen}                                  //span[.='Phân quyền']
${label_giao_dich_dat_hang}                         //h3[.='Giao dịch']/parent::div//label[.='Đặt hàng']
${checkbox_tinh_nang_dat_hang_active}               //label[text()='Đặt hàng']//following-sibling::*//input[contains(@class,'ng-not-empty')]/following-sibling::label[text()='{}']
${checkbox_tinh_nang_dat_hang_not_active}           //label[text()='Đặt hàng']//following-sibling::*//input[contains(@class,'ng-empty')]/following-sibling::label[text()='{}']
${button_cap_nhat_phan_quyen}                       (//a[@ng-click="savePrivilege(user)" and .=' Cập nhật'])[1]
${button_confirm_yes}                               (//button[@ng-enter='onConfirm()'][text()='Đồng ý'])[last()]
${toast_message}                                    //div[@class="toast-message"]
${label_hang_hoa_danh_muc_sp}                       //h3[.='Hàng hóa']/parent::div//label[.='Danh mục sản phẩm']
${checkbox_hh_danh_muc_sp_active}                   //label[text()='Danh mục sản phẩm']//following-sibling::*//input[contains(@class,'ng-not-empty')]/following-sibling::label[text()='{}']
${checkbox_hh_danh_muc_sp_not_active}               //label[text()='Danh mục sản phẩm']//following-sibling::*//input[contains(@class,'ng-empty')]/following-sibling::label[text()='{}']
${label_hh_thiet_lap_gia}                           //h3[.='Hàng hóa']/parent::div//label[.='Thiết lập giá']
${checkbox_hh_thiet_lap_gia_active}                 //label[text()='Thiết lập giá']//following-sibling::*//input[contains(@class,'ng-not-empty')]/following-sibling::label[text()='{}']
${checkbox_hh_thiet_lap_gia_not_active}             //label[text()='Thiết lập giá']//following-sibling::*//input[contains(@class,'ng-empty')]/following-sibling::label[text()='{}']
${label_chon_chi_nhanh}                             //li[@ng-repeat='b in branchs'][text()=' {} ']
${textbox_check_phan_quyen}                         //div[text()='Không phân quyền cho chi nhánh này']|//h3[.='Giao dịch']/parent::div//label[.='Đặt hàng']