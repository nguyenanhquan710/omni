*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Api/api_lazada.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Api/api_access.robot
Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
*** Variables ***
&{list_sanpham}    GHDCB002=90000     #  => NOTE: nếu kiểm tra thấy đơn hàng về trong đơn hàng lỗi, kiểm tra số lượng tồn kho
${ten_san_pham_KV_case1}     auto LZD CREATE ODER Bộ mỹ phẩm 04
${ma_san_pham_tren_san_case1}     BSH
#${list_prs_num_case3}    SP1234567=2

*** Test Cases ***
Tạo đơn đặt hàng trên KV
    [Tags]      LZD    create_oder_lazada_case1     song_chet_dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Kiểm tra liên kết hàng hoá giữa sàn và KV    ${ma_san_pham_tren_san_case1}    ${ten_san_pham_KV_case1}
    ${ma_dh_kv}    Tạo đơn đặt hàng trên sàn Lazada đã có liên kết hàng hoá với hàng KV    ${lazada_shop}
    ...    ${list_sanpham}     Hoa      0987456921    Hà Nội        Đống Đa         Yết Kiêu
    Đi đến trang 'đặt hàng'
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng    ${ma_dh_kv}    ${ten_san_pham_KV_case1}
    Kiểm tra thông tin số lượng đặt hàng, tiền hàng    ${ten_san_pham_KV_case1}    1    90000
    Kiểm tra thông tin khách hàng    ${ma_dh_kv}    Hoa    Hà Nội        Đống Đa         Yết Kiêu
    [Teardown]    run keywords    Delete customer by Customer Code    ${ma_dh_kv}     AND    close all browsers

*** Keywords ***
Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${hang_tren_san}    ${ten_hang_KV}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Lazada     ${lazada_shop}    ${hang_tren_san}
    ${check}    run keyword and return status    should contain     ${check_text}    ${ten_hang_KV}
    run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${ten_hang_KV}     ${ten_hang_KV}
    Đóng menu danh sách hàng liên kết

Tạo đơn đặt hàng trên sàn Lazada đã có liên kết hàng hoá với hàng KV
    [Arguments]     ${input_shop_lzd}     ${list_product_price}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}
    ${list_product}   Get Dictionary Keys     ${list_product_price}
    ${list_price}   Get Dictionary Values     ${list_product_price}
    ${list_sku}    Change price sku in lazada client thr API     ${input_shop_lzd}     ${list_product}     ${list_price}
    ${order_number}     Create order Lazada     ${list_sku}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}
    ${get_oder_id}    Get order id by order number thr API    ${order_number}
    ${ma_dh_kv}   Set Variable    DHLZD_${get_oder_id}
    Wait Until Keyword Succeeds    4x    50s    Assert order exist succeed    ${ma_dh_kv}
    [Return]    ${ma_dh_kv}

Tạo đơn đặt hàng trên sàn Sendo chưa có liên kết với hàng KV


Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}    ${ten_hang_hoa_tren_KV}
    FOR    ${i}    IN RANGE    3
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
        run keyword if    '${check}'=='PASS'    exit for loop
        sleep    15s
    END
    Should contain    ${results}    ${ten_hang_hoa_tren_KV}

Kiểm tra thông tin khách hàng
    [Arguments]    ${ma_dh_kv}    ${ten_kh}    ${dia_chi}    ${khu_vuc}    ${phuong_xa}
    Assert delivery info by order code until succeed    ${ma_dh_kv}    LAZADA    ${ten_kh}${SPACE}    ${dia_chi}    ${khu_vuc}    ${phuong_xa}

