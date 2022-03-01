*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Free_Line/Ban_Hang/man_hinh_ban_hang.robot
Resource           ../../../Api/Free_Line/api_khach_hang.robot

Suite Setup        Get BearerToken as suite variable    admin
*** Variables ***
*** Test Cases ***
Tìm sản phẩm
    [Documentation]      - Check Chi tiết sản phẩm trong Danh sách kết quả tìm kiếm
                  ...    - Nhập tìm kiếm mã SP/ Tên SP đã bị xóa trên hệ thống
                  ...    - Nhập tìm kiếm mã SP/ Tên SP đã bị ngừng kinh doanh trên hệ thống
    [Tags]    dev   new
    Đăng nhập quản lý trên Kiotviet                 ${web_url}          ${account}          ${password}
    Đi đến 'Bán hàng'
    Tìm mặt hàng
    [Teardown]      close browser

*** Variables ***
