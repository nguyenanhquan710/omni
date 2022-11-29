*** Settings ***
*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_ky.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot

Suite Teardown     Close all browsers
Test Teardown      Close all browsers

*** Test Cases ***
Kiểm tra nhập thông tin hợp lệ và click dùng thử ngay
    [Tags]    KOL-12377     omni    dev     live    system
    Đăng ký tài khoản kiotviet
    Đăng nhập lần đầu trên Kiotviet    ${web_url}    ${account}    ${password}
    Đăng ký dùng thử bán online
    Hiện thị đăng ký dùng thử thành công

Kiểm tra nhập thông tin hợp lệ và click dùng thử ngay
    [Tags]    KOL-12378    omni    dev     live    system
    Đăng ký tài khoản kiotviet
    Đăng nhập lần đầu trên Kiotviet    ${web_url}    ${account}    ${password}
    Đăng ký dùng thử bán online
    Click vào thiết lập kênh bán trên popup
    Kiểm tra đi tới màn hình thiết lập