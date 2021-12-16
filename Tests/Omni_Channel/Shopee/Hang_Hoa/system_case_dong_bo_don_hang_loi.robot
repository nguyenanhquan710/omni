*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Api/api_hanghoa.robot
Resource           ../../../../Api/api_shopee.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Api/api_access.robot
Resource           ../../../../Api/api_mhbh_dathang.robot
Resource           ../../../../Common/Lib/common_keywords.robot
Resource           ../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/lich_su_thao_tac.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
*** Variables ***
oderInvoces47885    auto đồng bộ đơn hàng lỗi cho case oder invoce
*** Test Cases ***
Dong bo tung don dat hang loi case Fail
    [Documentation]    Đồng bộ lại từng đơn (đồng bộ fail). Trường hợp không đủ tồn kho
    [Tags]    shopee_Synch_Lodate_Case1    system_oder_case
    [Setup]    Đăng nhập quản lý trên Kiotviet              ${web_url}    ${account}    ${password}


Dong bo tung don dat hang loi case Pass