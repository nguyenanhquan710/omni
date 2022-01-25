*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/thiet_lap_gia.robot
Resource           ../../../../../Common/Prepare/Hang_hoa/Sources/thietlap.robot
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource           ../../../../../API/api_nhanvien.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/quan_ly_nguoi_dung.robot
Library     DateTime
Suite Setup           Get BearerToken as suite variable    admin
*** Variables ***
*** Test Cases ***
Phân quyền user xem bảng giá
    Tạo người dùng mới                                                     Hoàng Thị Sinh          userTest8
#    ${new_user}    set variable    userTest1
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                  ${new_user}
    Click Phân Quyền
    Click phân quyền cho Hàng hoá - Danh mục sản phẩm
    Tích chọn bật chức năng trong Hàng hoá - Danh mục sản phẩm              Xem DS      Xuất file
    Click phân quyền cho Hàng hoá - Thiết lập giá
    Tích chọn bật chức năng trong Hàng hoá - Thiết lập giá                  Xem DS      Xuất file
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                         ${new_user}     ${password}
    Đi đến 'Danh mục'
    Chọn hàng hoá đầu tiên
    Click thao tác
    Chọn chức năng trên thao tác                                    Xuất file mẫu Shopee
    #check hiển thị chọn Bảng giá
    Chọn bảng giá để xuất file                                      AutoPricebook
    Kiểm tra popup xuất file theo bảng giá                          Product_SaleChannel_KV${date}*

test
#    Tạo người dùng mới                                                     Hoàng Thị Sinh          userTest6
    ${date}    Get Current Date
    ${date}    convert date    ${date}    result_format=%d%m%Y

#    CLOSE BROWSER
*** Keywords ***
Kiểm tra popup xuất file theo bảng giá
    [Arguments]     ${file_name}
    ${date}    Get Current Date
    ${date}    convert date    ${date}    result_format=%d%m%Y
    ${res}    Popup Xử lý thiết lập, Import, xuất file, thanh toán
    should contain     ${res}    ${file_name}

Kiểm tra file đã tải xuống thành công
    [Arguments]    ${file_name}
Tạo người dùng mới
    [Arguments]    ${ten_nguoi_dung}    ${ten_dang_nhap}
    ${sdt}   generate random string    7    [NUMBERS]
    Tạo mới người dùng    ${ten_nguoi_dung}        ${ten_dang_nhap}              123         098${sdt}       Nhân viên thu ngân
    set test variable    ${new_user}    ${ten_dang_nhap}

Đăng nhập tài khoản mới
    [Arguments]    ${ten_dang_nhap}    ${mat_khau}
    Nhập 'Tên đăng nhập'    ${ten_dang_nhap}
    Nhập 'Mật khẩu'         ${mat_khau}
    Đăng nhập quản lý
    Wait until page finish loading
