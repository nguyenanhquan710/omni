*** Settings ***
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../dang_nhap.robot
Resource           ../Hang_Hoa/danh_muc.robot
Resource           ../Hang_Hoa/thiet_lap_gia.robot
Resource           ../../../Common/Prepare/Hang_hoa/Sources/thietlap.robot
Resource           ../../../Common/Lib/common_keywords.robot

*** Keywords ***
Đi đến 'Quản lý người dùng'
    go to   ${url_quan_ly_nguoi_dung}
    wait until page finish loading
    ${check}    ${none}    run keyword and ignore error      wait element and click      ${popup_quang_cao}
    run keyword if    '${check}'=='PASS'    click element     ${button_close_qc}

Tìm kiếm tên đăng nhập hoặc người dùng
    [Arguments]     ${ten_nguoi_dung}
    wait element and input text    ${textbox_tim_ten_dang_nhap}     ${ten_nguoi_dung}
    Wait until page finish loading
    press keys     ${textbox_tim_ten_dang_nhap}    ENTER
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

Click phân quyền cho Giao dịch - Hóa đơn
    ${check}    run keyword and return status    page should contain element    ${label_giao_dich_hoa_don}/preceding-sibling::a[@class="k-minus"]
    run keyword if    '${check}'=='False'    wait element and click    ${label_giao_dich_hoa_don}
    wait until element is visible    ${label_giao_dich_hoa_don}/preceding-sibling::a[@class="k-minus"]

Tích chọn bật chức năng trong Giao dịch - Hóa đơn
    [Arguments]  @{tinh_nang}
    FOR    ${i}    IN   @{tinh_nang}
        ${checkbox_tinh_nang_not_click}      replace string using regexp    ${checkbox_tinh_nang_hoa_don_not_active}    {}    ${i}
        ${check}    run keyword and return status    page should contain element    ${checkbox_tinh_nang_not_click}
        run keyword if    '${check}'=='True'    click element    ${checkbox_tinh_nang_not_click}
    END

Tich chọn tắt chức năng trong Giao dịch - Hóa đơn
    [Arguments]  @{tinh_nang}
    FOR    ${i}    IN   @{tinh_nang}
        ${checkbox_tinh_nang_click}          replace string using regexp    ${checkbox_tinh_nang_hoa_don_active}        {}    ${i}
        ${check}    run keyword and return status    page should contain element    ${checkbox_tinh_nang_click}
        run keyword if    '${check}'=='True'    click element    ${checkbox_tinh_nang_click}
    END

Click phân quyền cho Giao dịch - Trả hàng
    ${check}    run keyword and return status    page should contain element    ${label_giao_dich_tra_hang}/preceding-sibling::a[@class="k-minus"]
    run keyword if    '${check}'=='False'    wait element and click    ${label_giao_dich_tra_hang}
    wait until element is visible    ${label_giao_dich_tra_hang}/preceding-sibling::a[@class="k-minus"]

Tích chọn bật chức năng trong Giao dịch - Trả hàng
    [Arguments]  @{tinh_nang}
    FOR    ${i}    IN   @{tinh_nang}
        ${checkbox_tinh_nang_not_click}      replace string using regexp    ${checkbox_tinh_nang_tra_hang_not_active}    {}    ${i}
        ${check}    run keyword and return status    page should contain element    ${checkbox_tinh_nang_not_click}
        run keyword if    '${check}'=='True'    click element    ${checkbox_tinh_nang_not_click}
    END

Tich chọn tắt chức năng trong Giao dịch - Trả hàng
    [Arguments]  @{tinh_nang}
    FOR    ${i}    IN   @{tinh_nang}
        ${checkbox_tinh_nang_click}          replace string using regexp    ${checkbox_tinh_nang_tra_hang_active}        {}    ${i}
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
    click element using js    ${button_cap_nhat_phan_quyen}
    Wait Element And Click    ${button_confirm_yes}
    wait until element is not visible    ${button_confirm_yes}
    wait until element is visible    ${toast_message}
    element should contain      ${toast_message}            thành công

Chọn phân quyền Chi nhánh
    [Arguments]    ${ten_chi_nhanh}
    ${label_chon_chi_nhanh_r}    replace string using regexp    ${label_chon_chi_nhanh}    {}    ${ten_chi_nhanh}
    wait element and click     ${label_chon_chi_nhanh_r}
    wait until element is visible     ${textbox_check_phan_quyen}

Cài đặt quyền người dùng ở chi nhánh
    [Arguments]    ${ten_nguoi_dung}    ${ten_chi_nhanh}
    Tạo người dùng mới                                                      Hoàng Thị Sinh          ${ten_nguoi_dung}     ${ten_chi_nhanh}
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                  ${ten_nguoi_dung}
    Click Phân Quyền
    Chọn phân quyền Chi nhánh                                               ${ten_chi_nhanh}
    Click phân quyền cho Hàng hoá - Danh mục sản phẩm
    Tích chọn bật chức năng trong Hàng hoá - Danh mục sản phẩm              Xem DS      Xuất file
    Click phân quyền cho Hàng hoá - Thiết lập giá
    Tích chọn bật chức năng trong Hàng hoá - Thiết lập giá                  Xem DS      Xuất file
    Lưu cập nhật cho phân quyền

Kiểm tra không có tên bảng giá trong Xuất file hh mẫu Shopee
    [Arguments]    @{list_ten_bang_gia_shopee}
    mouse over    ${dropdown_list_bang_gia}
    wait element and click    ${dropdown_list_bang_gia}
    wait until element is visible    //li[.='Bảng giá chung']
    ${text}     wait element and get text    ${listbox_shopee_price_info}
    should not contains    @{list_ten_bang_gia_shopee}
    Click đóng popup xuất file hàng hoá mẫu Shopee

Tạo bảng giá mới
    [Arguments]    ${ten_bang_gia}     ${input_brand_name}=default
    ${none}    ${get_br_name}    run keyword and ignore error    get current branch name
    ${brand_name}    set variable if    '${input_brand_name}'!='default'    ${get_br_name}    ${input_brand_name}
    ${branch_id}    Get ID của bảng giá qua API    ${ten_bang_gia}
    run keyword if    ${branch_id}    LOG    Bảng giá ${ten_bang_gia} đã tồn tại
    ...    ELSE    Tạo bảng giá theo tên chi nhánh và discount %     ${ten_bang_gia}    ${brand_name}    10

Kiểm tra chi nhánh đã được tạo
    [Arguments]     ${input_ten_branch}
    ${check}    ${get_id_branch}    run keyword and ignore error    Get BranchID by BranchName    ${input_ten_branch}
    run keyword if    '${get_id_branch}'=='0'
    ...    Create new branch       ${input_ten_branch}       1B Yết Kiêu     Hà Nội - Quận Hoàn Kiếm       Phường Cửa Nam        0985632145

Kiểm tra người dùng không có quyền Xuất file mẫu Shopee
    ${text}    Click thao tác
    should not contain    ${text}    Xuất file mẫu Shopee

Kiểm tra popup xuất file theo bảng giá
    ${res}    Popup Xử lý thiết lập, Import, xuất file, thanh toán
    ${file_export}    should match regexp     ${res}    Product_SaleChanne.*.xlsx
    set test variable    ${file_name}    ${file_export}
    [Return]    ${file_name}

Chờ đến khi file đã tải xuống thành công
    [Arguments]    ${file_name}
    FOR    ${i}    IN RANGE    3
        ${check}    run keyword and return status    file should exist    C:\\auto_download\\${file_name}
        run keyword if    '${check}'=='False'    sleep    10s
        exit for loop if    ${check}
        run keyword if    '${i}'=='2'    fail      "${file_name}" tải xuống không thành công
    END

Tạo người dùng mới
    [Arguments]    ${ten_nguoi_dung}    ${ten_dang_nhap}    ${branch_name}=default
    ${sdt}   generate random string    7    [NUMBERS]
    run keyword and ignore error    xoá người dùng   ${ten_dang_nhap}
    Tạo mới người dùng    ${ten_nguoi_dung}        ${ten_dang_nhap}              123         098${sdt}       Nhân viên thu ngân    branch_name=${branch_name}
    set test variable    ${new_user}    ${ten_dang_nhap}

Đăng nhập tài khoản mới
    [Arguments]    ${ten_dang_nhap}    ${mat_khau}
    Nhập 'Tên đăng nhập'    ${ten_dang_nhap}
    Nhập 'Mật khẩu'         ${mat_khau}
    Đăng nhập quản lý
    Wait until page finish loading
    ${check}    ${none}    run keyword and ignore error    wait element and click     ${button_xem_ngay}
    run keyword if    '${check}'=='PASS'    Wait until page finish loading

*** Variables ***
${url_quan_ly_nguoi_dung}                           ${web_url}/man/#/Users
${textbox_tim_ten_dang_nhap}                        //input[@placeholder='Tên đăng nhập, người dùng']
${lick_phan_quyen}                                  //span[.='Phân quyền']
${label_giao_dich_dat_hang}                         //h3[.='Giao dịch']/parent::div//label[.='Đặt hàng']
${label_giao_dich_hoa_don}                          //h3[.='Giao dịch']/parent::div//label[.='Hóa đơn']
${checkbox_tinh_nang_dat_hang_active}               //label[text()='Đặt hàng']//following-sibling::*//input[contains(@class,'ng-not-empty')]/following-sibling::label[text()='{}']
${checkbox_tinh_nang_dat_hang_not_active}           //label[text()='Đặt hàng']//following-sibling::*//input[contains(@class,'ng-empty')]/following-sibling::label[text()='{}']
${button_cap_nhat_phan_quyen}                       (//a[@ng-click='savePrivilege(user)' and .=' Cập nhật'])[1]
${button_confirm_yes}                               (//button[@ng-enter='onConfirm()'][text()='Đồng ý'])[last()]
${toast_message}                                    //div[@class="toast-message"]
${label_hang_hoa_danh_muc_sp}                       //h3[.='Hàng hóa']/parent::div//label[.='Danh mục sản phẩm']
${checkbox_hh_danh_muc_sp_active}                   //label[text()='Danh mục sản phẩm']//following-sibling::*//input[contains(@class,'ng-not-empty')]/following-sibling::label[text()='{}']
${checkbox_hh_danh_muc_sp_not_active}               //label[text()='Danh mục sản phẩm']//following-sibling::*//input[contains(@class,'ng-empty')]/following-sibling::label[text()='{}']
${label_hh_thiet_lap_gia}                           //h3[.='Hàng hóa']/parent::div//label[.='Thiết lập giá']
${checkbox_hh_thiet_lap_gia_active}                 //label[text()='Thiết lập giá']//following-sibling::*//input[contains(@class,'ng-not-empty')]/following-sibling::label[text()='{}']
${checkbox_hh_thiet_lap_gia_not_active}             //label[text()='Thiết lập giá']//following-sibling::*//input[contains(@class,'ng-empty')]/following-sibling::label[text()='{}']
${label_chon_chi_nhanh}                             //li[@ng-repeat='b in branchs'][text()=' {} ']
${textbox_check_phan_quyen}                         //div[text()='Không phân quyền cho chi nhánh này' and not(contains(@class,'ng-hide'))]|//h3[.='Giao dịch']/parent::div//li[contains(@class,'prettyShow')]/label[.='Đặt hàng']
${listbox_shopee_price_info}                        (//ul[@aria-live="polite"])[last()]
${checkbox_tinh_nang_hoa_don_active}                //label[text()='Hóa đơn']//following-sibling::*//input[contains(@class,'ng-not-empty')]/following-sibling::label[text()='{}']
${checkbox_tinh_nang_hoa_don_not_active}            //label[text()='Hóa đơn']//following-sibling::*//input[contains(@class,'ng-empty')]/following-sibling::label[text()='{}']
${dropdown_list_vai_tro}                            //span[@class="k-widget k-dropdown k-header form-control"]
${option_nhan_vien_thu_ngan}                        //div[text()='Không phân quyền']/following-sibling::div[@class='k-list-scroller']//li[text()='Nhân viên thu ngân']
${chi_nhanh_A}                                      //li[text()=' Chi nhánh A ']
${label_giao_dich_tra_hang}                         //h3[.='Giao dịch']/parent::div//label[.='Trả hàng']
${checkbox_tinh_nang_tra_hang_not_active}           //label[text()='Trả hàng']//following-sibling::*//input[contains(@class,'ng-empty')]/following-sibling::label[text()='{}']
${checkbox_tinh_nang_tra_hang_active}               //label[text()='Trả hàng']//following-sibling::*//input[contains(@class,'ng-not-empty')]/following-sibling::label[text()='{}']
${button_khong_hien_thi_lan_sau}                    //label[text()=' Không hiển thị lần sau']
${button_xem_ngay_qc_ban_online}                    //button[text()='Xem ngay']