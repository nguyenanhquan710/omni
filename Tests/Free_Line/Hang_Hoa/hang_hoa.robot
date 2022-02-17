*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/ban_hang_online.robot
Resource           ../../../Web/Free_Line/Hang_Hoa/danh_muc.robot
Resource           ../../../Api/Free_Line/api_hang_hoa.robot
Resource           ../../../Api/api_shopee.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/da_xu_ly.robot
#Library            String.py
Suite Setup        Get BearerToken as suite variable    admin
#Suite Teardown    CLOSE ALL BROWSERS
*** Variables ***
${labe_gia_ban}                     //label[.='Giá bán:']/following-sibling::div
${label_gia_von}                    //label[.='Giá vốn:']/following-sibling::div
${label_ton_kho}                    (//td[@role="gridcell"])[6]
${label_ten_hh}                     //h3[@class="title ng-binding"]
*** Test Cases ***
Tạo hàng hóa thường với thông tin hợp lệ
    [Documentation]     1. Tạo được hàng hóa với thông tin hợp lệ
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    Tạo hàng hoá với from thêm hàng hoá thường
    Kiểm tra message thông báo thành công                                                  Hàng hóa đã được tạo thành công
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_hang}
    Kiểm tra thông tin hàng hoá    ${ma_hang}     ${ten_hang}    ${nhom_hang}    ${thuong_hieu}    ${gia_ban}    ${gia_von}    ${ton_kho}
    Xoá hàng hoá vừa tạo
    [Teardown]     close browser

Tạo hàng hoá thường với mã hàng chứa kí tự đặc biệt
    [Documentation]     1. Tạo được hàng hóa với thông tin hợp lệ
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    Tạo hàng hoá với from thêm hàng hoá thường                                  ~!#$%^&*     yes
    Kiểm tra message thông báo thành công                                        Hàng hóa đã được tạo thành công
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ten_hang}
    Kiểm tra thông tin hàng hoá    ${ma_hang}     ${ten_hang}    ${nhom_hang}    ${thuong_hieu}    ${gia_ban}    ${gia_von}    ${ton_kho}
    Xoá hàng hoá vừa tạo
    [Teardown]     close browser

Tạo hàng hoá thường với mã hàng đã tồn tại
    [Documentation]     1. Tạo được hàng hóa với thông tin hợp lệ
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    Tạo hàng hoá với from thêm hàng hoá thường                                  SP000011
    Kiểm tra message thông báo lỗi                                              ${ma_hang} đã tồn tại
    [Teardown]     close browser

Kiểm tra các trường bắt buộc của hàng hoá
    [Setup]     set selenium speed     0.1s
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Click button Thêm mới
    Tạo mã hàng 45 kí tự
    Nhập mã hàng hoá                        ${ma_hh_45}
    #CASE 1 bỏ trống tên hh
    Lưu hàng hoá vừa tạo
    Kiểm tra message thông báo lỗi                                              Vui lòng nhập Tên hàng trước khi lưu
    #case 2: tên toàn khoảng trăng
    Nhập tên hàng hoá                                                           ${SPACE}${SPACE}${SPACE}${SPACE}${SPACE}
    Lưu hàng hoá vừa tạo
    Kiểm tra message thông báo lỗi                                              Vui lòng nhập Tên hàng trước khi lưu
    Tạo tên hàng hoá 280 kí tự
    nhập tên hàng hoá                                                           ${ten_hh_280}
    #kiểm tra bỏ lựa chọn nhóm hàn
    Lưu hàng hoá vừa tạo
    Kiểm tra message thông báo lỗi                                              Vui lòng chọn Nhóm hàng hóa.
    chọn nhóm hàng hoá              auto_test
    #nhập giá vốn > 13 số
    Tạo giá vốn 15 kí tự số
    nhập giá vốn     ${gia_von_15}
    #nhập giá bán > 13 kí tự
    Tạo giá bán 15 kí tự số
    Nhập giá bán      ${gia_ban_15}
    #KIỂM TRA tồn kho
    Tạo tồn kho 15 kí tự số
    Nhập giá trị tồn kho      ${ton_kho_15}
    Lưu hàng hoá vừa tạo
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${ma_hh}
    Kiểm tra thông tin hàng hoá với các trường đặc biệt            ${ma_hh}    ${ten_hh}    ${gia_ban}    ${gia_von}    ${ton_kho}     #giá bán, giá vốn, tồn kho hiển thị đủ 13 số, tên hh đủ 255 kí tự
    Xoá hàng hoá vừa tạo
    [Teardown]     close browser

Kiểm tra API hàng hoá
    Tạo hàng hoá thường qua API Free line    478954    hshjdkbg hshfb    auto_test    1400    5000    12
#    Tạo hàng hoá KV trên trang Danh mục qua API    1235f46    hshjdkbg hshfb    auto_test    1400    5000    12

*** Keywords ***
Kiểm tra mã hàng hoá đã tồn tại
    [Arguments]     ${ma_hh}
    ${check}    run keyword and return status      Get product ID HH Free line      ${ma_hh}
    run keyword if    '${check}'=='False'     fail    hàng hoá chưa được tạo

Kiểm tra thông tin hàng hoá với các trường đặc biệt
    [Arguments]     ${ma_hh}    ${ten_hh}    ${gia_ban}    ${gia_von}    ${ton_kho}
    ${ten_hh_255}     wait element and get text    ${label_ten_hh}
    should be equal as strings     ${ten_hh}     ${ten_hh_255}
    page should contain element     //strong[text()='${ma_hh}']    #mã hh mặc định
    @{check_list}     create list      ${labe_gia_ban}    ${label_gia_von}     #${label_ton_kho}
    @{type}     create list      ${gia_ban}    ${gia_von}
    FOR    ${i}    ${j}    IN ZIP    ${check_list}    ${type}
        ${check_num}     wait element and get text       ${i}
        ${j}    format vnd price     ${j}
        should be equal as strings      ${j}    ${check_num}
    END

Xoá tên hàng hoá đã nhập
    input text    ${textbox_ten_hang}    ${EMPTY}

Tạo mã hàng 45 kí tự
    ${ma_hh_45}     generate random string      45    [LETTERS][NUMBERS]
    ${ma_hh_40}     get substring    ${ma_hh_45}    0    40
    set test variable      ${ma_hh_45}     ${ma_hh_45}
    set test variable      ${ma_hh}     ${ma_hh_40}

Tạo tồn kho 15 kí tự số
    ${ton_kho_15}     generate random string      15    [NUMBERS]
    ${ton_kho}    get substring    ${ton_kho_15}    0    13
    set test variable      ${ton_kho_15}     ${ton_kho_15}
    set test variable      ${ton_kho}     ${ton_kho}

Tạo giá vốn 15 kí tự số
    ${gia_von_15}     generate random string      15    [NUMBERS]
    ${gia_von}    get substring    ${gia_von_15}    0    13
    set test variable      ${gia_von_15}     ${gia_von_15}
    set test variable      ${gia_von}     ${gia_von}


Tạo giá bán 15 kí tự số
    ${gia_ban_15}     generate random string      15    [NUMBERS]
    ${gia_ban}    get substring    ${gia_ban_15}    0    13
    set test variable      ${gia_ban_15}     ${gia_ban_15}
    set test variable      ${gia_ban}     ${gia_ban}

Tạo tên hàng hoá 280 kí tự
    ${ten_hh_280}     generate random string      280    [LETTERS][NUMBERS]
    ${ten_hh}    get substring    ${ten_hh_280}    0    255
    set test variable      ${ten_hh_280}     ${ten_hh_280}
    set test variable      ${ten_hh}     ${ten_hh}


Tạo hàng hoá với from thêm hàng hoá thường
    [Arguments]    ${special_code}=no    ${special_code_stt}=no
    ${ma_hang_raw}      generate random string      6    [LETTERS][NUMBERS]
    ${ma_hang}      set variable if    '${special_code_stt}'!='no'     ${special_code}_${ma_hang_raw}
    ...      '${special_code}'!='no'      ${special_code}      ${ma_hang_raw}
    set test variable      ${ma_hang}     ${ma_hang}
    set test variable      ${ten_hang}      Auto free line goods ${ma_hang}
    set test variable      ${nhom_hang}      auto_test
    set test variable      ${thuong_hieu}     auto
    set test variable      ${gia_ban}     10000
    set test variable      ${gia_von}     50000
    set test variable      ${ton_kho}     101
    set selenium speed      0.1s
    Nhập mã hàng hoá     ${ma_hang}
    Nhập tên hàng hoá    ${ten_hang}
    Chọn nhóm hàng hoá    ${nhom_hang}
    Chọn thương hiệu     ${thuong_hieu}
    upload ảnh hàng hoá      D:/dowload/Na_sinh.jpg
    Nhập giá vốn     10000
    nhập giá bán     ${gia_von}
    nhập giá trị tồn kho     ${ton_kho}
    Lưu hàng hoá vừa tạo
    run keyword if      '${special_code_stt}'!='no'    Đồng ý mã hàng chứa kí tự đặc biệt


