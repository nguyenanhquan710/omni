*** Settings ***
Resource        ../../../Common/Lib/common_kiotviet_keywords.robot
Resource        ../../../Common/Lib/common_web_keywords.robot
Resource        ../../../Resources/Environment_Data/Env_Product/${env}.robot
Library         ../../../Common/Lib/number.py
*** Keywords ***
Đi đến 'Khách hàng'
    go to   ${url_khach_hang}
    wait until page finish loading

Click thêm mới KH
    wait element and click      ${button_them_khach_hang}
    wait until element is visible      ${textbox_ten_kh}

Nhập tên KH vào from
    [Arguments]     ${ten_kh}
    wait element and input text    ${textbox_ten_kh}    ${ten_kh}

Nhập địa chỉ KH
    [Arguments]    ${dia_chi}
    wait element and input text     ${textarea_dia_chi}    ${dia_chi}

Nhập khu vực
    [Arguments]    ${khu_vuc}     #yêu cầu điền chính xác tên khu vực nếu kết quả ngần đúng sẽ lấy kết quả đầu tiên xuất hiện trên combobox
    ${suggestion_khu_vuc}    replace string using regexp     ${suggestion_khu_vuc_phuong_xa}    {}    ${khu_vuc}
    wait element and input text     ${textbox_khu_vuc}    ${khu_vuc}
    run keyword and ignore error    wait until element is visible      (${suggestion_khu_vuc})[1]
    builtin.run keyword and ignore error    run keywords     mouse over    (${suggestion_khu_vuc})[1]    AND    click element    (${suggestion_khu_vuc})[1]
    wait until element is not visible    (${suggestion_khu_vuc})[1]

Nhập phường xã
    [Arguments]     ${phuong_xa}
    ${suggestion_phuong_xa}    replace string using regexp     ${suggestion_khu_vuc_phuong_xa}    {}    ${phuong_xa}
    wait element and input text     ${textbox_phuong_xa}    ${phuong_xa}
    run keyword and ignore error    wait until element is visible     (${suggestion_phuong_xa})[1]
    run keyword and ignore error    run keywords     mouse over    (${suggestion_phuong_xa})[1]    AND    click element    (${suggestion_phuong_xa})[1]
    wait until element is not visible    (${suggestion_phuong_xa})[1]

Nhập số điện thoại
    [Arguments]     ${so_dt}
    wait element and input text     ${texbox_sdt}    ${so_dt}

Nhập facebook
    [Arguments]     ${fb_link}
    wait element and input text     ${texbox_fb_link}    ${fb_link}

Nhập ghi chú
    [Arguments]     ${ghi_chu}
    wait element and input text     ${textarea_ghi_chu}    ${ghi_chu}

Lưu thông tin KH
    Wait Element And Click      ${button_luu_kh}
    wait until page finish loading

Kiểm tra message
    [Arguments]     ${text_msg}
    wait until page contains element     (${toast_msg})[1]
    wait until keyword succeeds      4x    2s    element should contain     (${toast_msg})[1]    ${text_msg}

Tìm kiếm Khách hàng
    [Arguments]     ${ten_kh}       # tên hoặc sdt kh
    wait element and input text    ${searchbox_ten_kh}    ${ten_kh}
    press keys      ${searchbox_ten_kh}    ENTER
    wait until page finish loading

Click close popup thêm KH
    wait element and click      (${button_close_add_cus})[2]
    wait until element is not visible      (${button_close_add_cus})[2]

Click Cập nhật
    wait element and click      ${button_cap_nhat}
    wait until element is not visible     ${textbox_ten_kh}
*** Variables ***
${url_khach_hang}                           ${web_url}/#/Customers
${button_them_khach_hang}                   //span[text()='Khách hàng']
${textbox_ten_kh}                           //input[@ng-change='changeOrganizationFromName()']
${textarea_dia_chi}                         //textarea[@ng-model="customer.Address"]
${textbox_khu_vuc}                          (//input[@placeholder='Chọn Tỉnh/TP - Quận/Huyện'])[1]
${textbox_phuong_xa}                        (//input[@placeholder='Chọn Phường/Xã'])[1]
${texbox_sdt}                               //input[@ng-model="customer.ContactNumber"]
${texbox_fb_link}                           //input[@ng-model="customer.Facebook"]
${textarea_ghi_chu}                         //textarea[@ng-model="customer.Comments"]
${button_luu_kh}                            //A[@ng-click='saveCustomer()']
${toast_msg}                                //div[@class='toast-message']
${suggestion_khu_vuc_phuong_xa}             //li/span[contains(translate(text(), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'abcdefghijklmnopqrstuvwxyz'), '{}')]|//li/span[contains(text(),'{}')]
${searchbox_ten_kh}                         //input[@placeholder="Theo mã, tên, điện thoại"]
${button_close_add_cus}                     //span[@role='presentation']
${button_cap_nhat}                          //a[@ng-click="editCustomer(dataItem)"]
