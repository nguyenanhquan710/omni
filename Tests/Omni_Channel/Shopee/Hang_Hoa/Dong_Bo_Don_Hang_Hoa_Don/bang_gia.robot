*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/thiet_lap_gia.robot
Resource           ../../../../../Common/Prepare/Hang_hoa/Sources/thietlap.robot
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/quan_ly_nguoi_dung.robot
Library            ExcelLibrary
Suite Setup           Get BearerToken as suite variable    admin
*** Variables ***
${listbox_shopee_price_info}            (//ul[@aria-live="polite"])[last()]
*** Test Cases ***
Tạo thêm chi nhánh
        ${get_id_branch}    Get BranchID by BranchName    ${input_ten_branch}
        ${get_id_promo}     Get Id promotion    ${promotion_code}
        Create new branch       Nhánh A       1B Yết Kiêu     Hà Nội - Quận Hoàn Kiếm       Phường Cửa Nam        0985632145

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
    [Teardown]     run keywords    xoá người dùng    ${new_user}    AND    close browser    AND    remove file    C:\\Users\\sinhht\\Downloads\\${file_name}

[Shopee] User có quyền xem bảng giá
    [Tags]    shopee    new    dev    live
    Tạo người dùng mới                                                     Hoàng Thị Sinh          userTestB
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    #case 1 user có quyền xem bản giá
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
    Kiểm tra popup xuất file theo bảng giá
    Chờ đến khi file đã tải xuống thành công            ${file_name}
    [Teardown]     run keywords    xoá người dùng    ${new_user}    AND    close browser    AND    remove file    C:\\Users\\sinhht\\Downloads\\${file_name}

Check export hàng hoá khi chọn bảng giá của chi nhánh khác
    Kiểm tra chi nhánh đã được tạo                                          Chi nhánh A
    Kiểm tra chi nhánh đã được tạo                                          Chi nhánh B
    Tạo bảng giá mới                                                        Bảng giá AT 1
    Tạo người dùng mới                                                      Hoàng Thị Sinh          userTestC     Chi nhánh B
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
    Kiểm tra không có tên bảng giá trong Xuất file hh mẫu Shopee    Bảng giá AT 1
    close browser

Tạo bảng giá mới
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}

test
#    Tạo người dùng mới                                                     Hoàng Thị Sinh          userTest6
    ${date}    Get Current Date
    ${date}    convert date    ${date}    result_format=%d%m%Y
    open excel document    C:\\Users\\sinhht\\Downloads\\Product_SaleChannel_KV26012022-151701-637.xlsx    doc1
    ${a}    read_excel_cell    6    2    Bản đăng tải
    ${text}     get_sheet          Bản đăng tải
    close browser

*** Keywords ***
Kiểm tra không có tên bảng giá trong Xuất file hh mẫu Shopee
    [Arguments]    @{list_ten_bang_gia_shopee}
    mouse over    ${dropdown_list_bang_gia}
    wait element and click    ${dropdown_list_bang_gia}
    wait until element is visible    //li[.='Bảng giá chung']
    ${text}     wait element and get text    ${listbox_shopee_price_info}
    should not contains    @{list_ten_bang_gia_shopee}

Tạo bảng giá mới
    [Arguments]    ${ten_bang_gia}
    ${branch_id}    Get ID của bảng giá qua API    ${ten_bang_gia}
    run keyword if    ${branch_id}    LOG    Bảng giá ${ten_bang_gia} đã tồn tại
    ...    ELSE    Tạo bảng giá theo tên chi nhánh và discount %     ${ten_bang_gia}    Nhánh A    10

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
        ${check}    run keyword and return status    file should exist    C:\\Users\\sinhht\\Downloads\\${file_name}
        run keyword if    '${check}'=='False'    sleep    10s
        exit for loop if    ${check}
        run keyword if    '${i}'==2    fail      "${file_name}" tải xuống không thành công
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