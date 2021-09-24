*** Settings ***
Suite Setup       Init Test Environment    ${env}    ${remote}    ${account}    ${headless_browser}
Test Setup        Before Test Lazada      testomni12345@gmail.com      Acd123456
Library           Selenium2Library
Resource          ../../../../core/Thiet_lap/thiet_lap_nav.robot
Resource          ../../../../core/Thiet_lap/thiet_lap_cuahang_list_action.robot
Resource          ../../../../core/API/api_thietlap.robot
Resource          ../../../../core/API/api_lazada.robot
Resource          ../../../../core/API/api_mhbh_dathang.robot
Resource          ../../../../core/API/api_hoadon_banhang.robot
Resource          ../../../../core/API/api_dathang.robot
Resource          ../../../../core/API/api_hanghoa.robot
Resource          ../../../../share/constants.robot
Resource          ../../../../prepare/Hang_hoa/Sources/hanghoa.robot
Resource          ../../../../core/hang_hoa/hang_hoa_add_action.robot
Resource          ../../../../core/hang_hoa/hang_hoa_add_page.robot
Resource          ../../../../core/hang_hoa/danh_muc_list_action.robot
Resource          ../../../../core/Lazada/lazada_list_action.robot

*** Variables ***
&{dict_sp}     GHDCB003=85000     GHDDV003=90000     GHDT001=112000   GHDU004=65000
@{list_lzd1}     ready_to_ship
@{list_lzd2}     ready_to_ship   shipped
@{list_lzd3}     ready_to_ship   shipped     delivered

*** Test Cases ***      Tên shop lazada      SP - GB         Tên KH      SDT          Địa chỉ        Khu vực         Phường xã    Xóa KH
Create order            [Tags]        abc
                        [Template]    lzd1
                        [Timeout]     15 minutes
                        VKAM - VI TEST             ${dict_sp}         Hoa      0987456921    Hà Nội        Đống Đa         Yết Kiêu     True


*** Keywords ***
lzd1
    [Arguments]     ${input_shop_lzd}     ${list_product_price}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}   ${gen_kh}
    Log    tính tổng tiền hàng, số lượng đặt
