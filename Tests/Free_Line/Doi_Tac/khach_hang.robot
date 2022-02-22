*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Free_Line/Doi_Tac/khach_hang.robot
Resource           ../../../Api/Free_Line/api_khach_hang.robot

Suite Setup        Get BearerToken as suite variable    admin
*** Variables ***
${label_ten_KH}             //label[.='Tên khách:']/following-sibling::div
${label_fb_link}            //label[.='Facebook:']/following-sibling::div
${label_sdt}                //label[.='Điện thoại:']/following-sibling::div
${label_dia_chi}            //label[.='Địa chỉ:']/following-sibling::div
${label_khu_vuc}            //label[.='Khu vực giao hàng:']/following-sibling::div
${label_phuong_xa}          //label[.='Phường xã:']/following-sibling::div
${label_ngay_tao}           //label[.='Ngày tạo:']/following-sibling::div
*** Test Cases ***
Tạo khách hàng mới với thông tin hợp lệ
    [Tags]    free_line    dev      khach_hang
    Đăng nhập quản lý trên Kiotviet             ${web_url}          ${account}          ${password}
    Đi đến 'Khách hàng'
    Click thêm mới kh
    #case 1check trường KH bắt buộc tên KH
    lưu thông tin kh
    kiểm tra message                            Bạn chưa nhập Tên khách hàng
    #case 2 điền thông tin khách hàng hợp lệ
    Tạo khách hàng mới trên UI
    Kiểm tra message                            Thông tin khách hàng được cập nhật thành công
    Tìm kiếm Khách hàng                         ${ten_kh}
    Kiểm tra thông tin khách hàng vừa tạo       ${ten_kh}           ${sdt}          ${sdt}    1A Yết Kiêu    Hà Nội - Quận Hoàn Kiếm    Phường Trần Hưng Đạo
    #TẠO kh VỚI số điện thoại đã tồn tại
    Click thêm mới KH
    nhập tên kh vào from      ${ten_kh}
    Nhập số điện thoại        ${sdt}
    Lưu thông tin KH
    kiểm tra message      Số điện thoại ${sdt} đã tồn tại trong hệ thống.
    Click close popup thêm KH
    [Teardown]    close browser

Tạo khách hàng với thông tin đặc biệt
    [Tags]    free_line    dev      khach_hang
    [Setup]     set selenium speed     0.3s
    Đăng nhập quản lý trên Kiotviet             ${web_url}      ${account}      ${password}
    Đi đến 'Khách hàng'
    Click thêm mới kh
    # chỉ nhập tên khách hàng
    Tạo tên KH ngẫu nhiên
    Nhập tên KH vào from                        ${ten_kh}
    Lưu thông tin KH
    kiểm tra message                            Thông tin khách hàng được cập nhật thành công
    Tìm kiếm Khách hàng                         ${ten_kh}
    Kiểm tra thông tin khách hàng vừa tạo       ${ten_kh}    ${EMPTY}     ${EMPTY}    ${EMPTY}    ${EMPTY}    ${EMPTY}
     ###cập nhật lại tên KH
    Click Cập nhật
    nhập tên kh vào from                        auto_test ${ten_kh}
    lưu thông tin kh
    kiểm tra message                            Thông tin khách hàng được cập nhật thành công
    Kiểm tra thông tin khách hàng vừa tạo       auto_test ${ten_kh}    ${EMPTY}     ${EMPTY}    ${EMPTY}    ${EMPTY}    ${EMPTY}
    #Kiểm tra điền sai tt khu vực phường xã
    Click Cập nhật
    Nhập khu vực                     !#$%
    Lưu thông tin KH
    Kiểm tra message                    Khu vực không hợp lệ
    Click close popup thêm KH
    # kt phường xã không hợp lệ
    Click Cập nhật
    Nhập khu vực                     Hai Bà Trưng
    Nhập phường xã                   7d8@#$
    Lưu thông tin KH
    Kiểm tra message                    Phường xã không hợp lệ
    Click close popup thêm KH
    [Teardown]      close browser

Tạo KH qua API và kiểm tra thông tin
    Tạo KH mới qua API bằng số điện thoại free line
    Get thông tin KH qua API bằng sdt free line    ${mobile_number}
*** Keywords ***
Tạo tên KH ngẫu nhiên
    ${ten_kh}    String.generate random string       4    [LETTERS]
    set test variable     ${ten_kh}     AUTO KH ${ten_kh}

Tạo số điện thoại KH ngẫu nhiên
    ${sdt}    generate random string     8    [NUMBERS]
    set test variable     ${sdt}    08${sdt}

Tạo khách hàng mới trên UI
    Tạo tên KH ngẫu nhiên
    Tạo số điện thoại KH ngẫu nhiên
    Nhập tên KH vào from      ${ten_kh}
    Nhập địa chỉ KH      1A Yết Kiêu
    Nhập khu vực       Hoàn Kiếm
    nhập phường xã     Trần Hưng Đạo
    Nhập số điện thoại      ${sdt}
    Nhập facebook      ${sdt}
    nhập ghi chú     Auto test Kh hợp lệ
    Lưu thông tin KH

Kiểm tra thông tin khách hàng vừa tạo
    [Arguments]     ${ten_KH}    ${fb_link}    ${sdt}    ${dia_chi}    ${khu_vuc}    ${phuong_xa}
    ${date}    get current date    result_format=%d/%m/%Y
    @{cus_inf_input}    create list      ${ten_KH}    ${fb_link}    ${sdt}    ${dia_chi}    ${khu_vuc}    ${phuong_xa}    ${date}
    ${cus_inf_ui}    create list     ${label_ten_KH}    ${label_fb_link}    ${label_sdt}     ${label_dia_chi}     ${label_khu_vuc}     ${label_phuong_xa}    ${label_ngay_tao}
    FOR    ${i}    ${j}    IN ZIP    ${cus_inf_input}    ${cus_inf_ui}
        ${inf_ui}    Wait Element And Get Text    ${j}
        should be equal as strings    ${i}    ${inf_ui}
    END
