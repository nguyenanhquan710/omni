*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../Web/KiotViet/Hang_Hoa/thiet_lap_gia.robot
Resource           ../../../API/api_shopee.robot
Resource           ../../../Common/Lib/common_keywords.robot
Test Setup         Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
Suite Teardown     Close all browsers
Test Teardown      Close all browsers

*** Test Cases ***
Thêm kết nối shopee
    [Tags]    omni   connect-shopee
    Liên kết tài khoản shopee