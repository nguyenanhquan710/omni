*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Api/api_tiki.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Api/api_access.robot
Resource           ../../../../Api/api_mhbh_dathang.robot
Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
*** Variables ***
&{list_sanpham_case_oder}    GHDCB002=90000     #  => NOTE: nếu kiểm tra thấy đơn hàng về trong đơn hàng lỗi, kiểm tra số lượng tồn kho
${ten_san_pham_KV_case1}     auto LZD CREATE ODER Bộ mỹ phẩm 04
${ma_san_pham_tren_san_case1}     BSH
@{list_trang_thai_van_don}   ready_to_ship    shipped    #
&{list_sanpham_case_hoa_don}     auto478583414=20000    #tên sản phẩm KV auto LZD Create invoices Bánh Milano

*** Test Cases ***
Tạo đơn đặt hàng trên KV
