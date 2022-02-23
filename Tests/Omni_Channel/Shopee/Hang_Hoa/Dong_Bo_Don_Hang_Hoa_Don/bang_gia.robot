*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/thiet_lap_gia.robot
Resource           ../../../../../Common/Prepare/Hang_hoa/Sources/thietlap.robot
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/quan_ly_nguoi_dung.robot
Library            ExcelLibrary
Suite Setup           Get BearerToken as suite variable    admin
*** Variables ***

*** Test Cases ***
[Shopee] User không có quyền xem bảng giá
    [Tags]     shopee    new    dev    live
    Tạo người dùng mới                                                     Hoàng Thị Sinh          userTestA
    #case 1 user không có quyền xem bản giá và không có quyền xuất file
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}      ${account}    ${password}
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                  ${new_user}
    Click Phân Quyền
    Click phân quyền cho Hàng hoá - Danh mục sản phẩm
    Tích chọn bật chức năng trong Hàng hoá - Danh mục sản phẩm              Xem DS
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                                 ${new_user}     ${password}
    Đi đến 'Danh mục'
    Chọn hàng hoá đầu tiên
    Kiểm tra người dùng không có quyền Xuất file mẫu Shopee
    Click đăng xuất tài khoản
    ##case 2 user không có quyền xem bảng giá và có quyền xuất file
    Đăng nhập tài khoản mới                                                 ${account}     ${password}
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                  ${new_user}
    Click Phân Quyền
    Click phân quyền cho Hàng hoá - Danh mục sản phẩm
    Tích chọn bật chức năng trong Hàng hoá - Danh mục sản phẩm              Xem DS   Xuất file
    Click phân quyền cho Hàng hoá - Thiết lập giá
    Tích chọn bật chức năng trong Hàng hoá - Thiết lập giá                  Xuất file
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                                 ${new_user}     ${password}
    Đi đến 'Danh mục'
    Chọn hàng hoá đầu tiên
    Click thao tác
    Chọn chức năng trên thao tác                                            Xuất file mẫu Shopee
    Kiểm tra popup xuất file theo bảng giá
    Chờ đến khi file đã tải xuống thành công                                ${file_name}
    [Teardown]     run keywords    xoá người dùng    ${new_user}    AND    close browser    AND    remove file    C:\\auto_download\\${file_name}

[Shopee] User có quyền xem bảng giá
    [Tags]    shopee    new    dev    live
    Tạo người dùng mới                                                     Hoàng Thị Sinh          userTestB
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    ##case 1 user có quyền xem bản giá
    Đi đến 'Quản lý người dùng'
    Tìm kiếm tên đăng nhập hoặc người dùng                                  ${new_user}
    Click Phân Quyền
    Click phân quyền cho Hàng hoá - Danh mục sản phẩm
    Tích chọn bật chức năng trong Hàng hoá - Danh mục sản phẩm              Xem DS      Xuất file
    Click phân quyền cho Hàng hoá - Thiết lập giá
    Tích chọn bật chức năng trong Hàng hoá - Thiết lập giá                  Xem DS      Xuất file
    Lưu cập nhật cho phân quyền
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                                 ${new_user}     ${password}
    Đi đến 'Danh mục'
    Chọn hàng hoá đầu tiên
    Click thao tác
    Chọn chức năng trên thao tác                                            Xuất file mẫu Shopee
    #check hiển thị chọn Bảng giá
    Chọn bảng giá để xuất file                                          AutoPricebook
    Kiểm tra popup xuất file theo bảng giá
    Chờ đến khi file đã tải xuống thành công            ${file_name}
    [Teardown]     run keywords    xoá người dùng    ${new_user}    AND    close browser    AND    remove file    C:\\auto_download\\${file_name}

[Shopee] Check export hàng hoá khi chọn bảng giá của chi nhánh khác và Sửa phạm vi bảng giá
    [Tags]    shopee    new    dev    live
    Kiểm tra chi nhánh đã được tạo                                          Chi nhánh A
    Kiểm tra chi nhánh đã được tạo                                          Chi nhánh B
    Tạo bảng giá mới                                                        Bảng giá AT 1       Chi nhánh A
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    ### đổi phạm vi bảng giá từ chi nhánh A -> B
    Đi đến 'Thiết lập giá'
    Xóa bộ lọc bảng giá                                                     Bảng giá chung
    Chọn bảng giá trong dropdown-list bảng giá                              Bảng giá AT 1
    click sửa bảng giá
    Click phạm vi áp dụng
    Xoá chi nhánh tại sửa bảng giá
    Chọn chi nhánh tại sửa bảng giá                                         Chi nhánh B
    Lưu thông tin sửa bảng giá
    #CÀI ĐẶT người dùng có quyền ở chi nhánh A, B (xem DS, xuất file hàng hoá, BẢNG GIÁ)
    Cài đặt quyền người dùng ở chi nhánh                                    userTestA     Chi nhánh A
    Cài đặt quyền người dùng ở chi nhánh                                    userTestB     Chi nhánh B
    #Kiểm tra người dùng không xem được bảng giá 'Bảng giá AT 1' tại chi nhánh A
    Click đăng xuất tài khoản
    Đăng nhập tài khoản mới                                                 userTestA     ${password}
    Đi đến 'Danh mục'
    Chọn hàng hoá đầu tiên
    Click thao tác
    Chọn chức năng trên thao tác                                            Xuất file mẫu Shopee
    Kiểm tra không có tên bảng giá trong Xuất file hh mẫu Shopee            Bảng giá AT 1
    Click đăng xuất tài khoản
    #đăng nhập người dùng có quyền ở chi nhánh B, người dùng xem được bảng giá 'Bảng giá AT 1'
    Đăng nhập tài khoản mới                                                 userTestB     ${password}
    Đi đến 'Danh mục'
    Chọn hàng hoá đầu tiên
    Click thao tác
    Chọn chức năng trên thao tác                                            Xuất file mẫu Shopee
    #check hiển thị chọn Bảng giá
    Chọn bảng giá để xuất file                                              Bảng giá AT 1
    Kiểm tra popup xuất file theo bảng giá
    Chờ đến khi file đã tải xuống thành công                                ${file_name}
    [Teardown]     run keywords    xoá người dùng    userTestA    AND    xoá người dùng    userTestB
    ...     AND    close browser    AND    remove file    C:\\auto_download\\${file_name}
*** Keywords ***
