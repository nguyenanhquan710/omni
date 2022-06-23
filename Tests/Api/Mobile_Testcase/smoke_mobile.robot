*** Settings ***
Library        String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/xteamauto01_app.robot
Resource      ../../../Api/Mobile/api/api_hang_hoa.robot
Resource      ../../../Api/Mobile/api/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api/api_bao_cao_ban_hang.robot
*** Test Cases ***
Tạo hàng hóa khi chọn nhập validate tên hàng hóa và nhóm hàng
    [Tags]    KOL-5517      KOL-9201
    ${ten_hh}    generate random string      4    [NUMBERS]abcdef
    ${x}    Tạo hàng hóa trên app      auto create hh ${ten_hh}    auto_test
    [Teardown]    run keyword and ignore error      xóa hàng hóa trên app     ${x}

Kiểm tra màn hình Thực thu - gian hàng có active shopee
    [Tags]      KOL-9163
    Kiểm tra hiển thị bảng báo cáo thực thu list theo các ngày trong tháng

*** Keywords ***
Kiểm tra hiển thị bảng báo cáo thực thu list theo các ngày trong tháng
    ${today}    Get báo cáo saleByTime
    ${current_date}     Get Current Date
    ${date}     convert date    ${current_date}         result_format=['%d/%m/%Y']
    Should Be Equal As Strings      ${today}    ${date}