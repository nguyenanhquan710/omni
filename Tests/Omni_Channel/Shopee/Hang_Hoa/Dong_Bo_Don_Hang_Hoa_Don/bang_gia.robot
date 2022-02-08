*** Settings ***
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/thiet_lap_gia.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/lich_su_thao_tac.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Api/api_hanghoa.robot
Resource           ../../../../../Api/api_shopee.robot
Resource           ../../../../../Api/api_access.robot
Resource           ../../../../../Api/api_mhbh_dathang.robot

Suite Setup        Get BearerToken as suite variable    admin
Suite Teardown     Close all browsers
Test Setup         Check test run condition

*** Variables ***

*** Test Cases ***
Check bảng giá trong dropdown-list được sắp xếp theo thứ tự alpha beta
    [Tags]    KOL-931-08      smoke   dev   system   important
    Đăng nhập quản lý trên Kiotviet           ${web_url}    ${account}    ${password}
    Check mặc định hiển thị bảng giá chung
    Check bảng giá còn hiệu lực                 bảng giá a
    Check dropdown-list sắp xếp theo thứ tự alpha beta
    [Teardown]    close all browsers

Check export hàng hóa không thuộc bảng giá đang được chọn
    [Tags]    KOL-931-09    smoke       dev    system       important
    Đăng nhập quản lý trên Kiotviet          ${web_url}    ${account}    ${password}
    Đi đến 'Danh mục'
    Lấy giá bán của sản phẩm                                  Hàng này thuộc bảng giá a         Hàng này thuộc bảng giá b
    Chọn hàng hóa theo tên hàng hóa                           Hàng này thuộc bảng giá a
    Chọn hàng hóa theo tên hàng hóa                           Hàng này thuộc bảng giá b
    Xuất file mẫu Shopee                                      bảng giá a
    Lấy tên file excel tải về
    Đọc file download                                         C:/Users/quan.na3/Downloads/${ten_file}.xlsx      Bản đăng tải
    Check export hàng hóa không thuộc bảng giá được chọn

Check case xóa bảng giá trong combobox
    [Tags]    KOL-931-18    smoke       dev    system
    Đăng nhập quản lý trên Kiotviet          ${web_url}    ${account}    ${password}
    Thêm bảng giá                                       Bảng giá này để xóa
    Kiểm tra tồn tại tên bảng giá trong combobox        Bảng giá này để xóa
    Xóa bảng giá                                        Bảng giá này để xóa
    Verify bảng giá đã được xóa                         Bảng giá này để xóa

Check case sửa giá trị bảng giá
    [Tags]    KOL-931-19    smoke       dev    system
    Đăng nhập quản lý trên Kiotviet         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập giá'
    Thêm bảng giá                           Bảng giá này để sửa
    Sửa tên bảng giá và verify update bảng giá trong combobox       Bảng giá này đã được sửa
    Sửa giá trị bảng giá và verify update bảng giá                  Bảng giá này đã được sửa
    Xóa bảng giá                                                    Bảng giá này đã được sửa

