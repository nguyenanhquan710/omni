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