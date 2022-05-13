*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Api/api_sendo.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Api/api_access.robot
Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers

*** Variables ***
&{list_prs_num_case1}               KLCB004=1    #  => NOTE: nếu kiểm tra thấy đơn hàng về trong đơn hàng lỗi, kiểm tra số lượng tồn kho
${ten_san_pham_KV_case1}            auto create_oder_sendo_case1 KLCB004
${ma_san_pham_tren_san_case1}       SKU31020
${ten_san_pham_tren_san_case1}      AUTOordercaseSendo
@{list_giaban_case1}                75000
#create_INVOCE_sendo_case1
@{list_trang_thai_van_don}          6     7       8
&{list_sanpham_case_hoa_don}        KLCB004=2
${gia_ban}                          30000

*** Test Cases ***
[Sendo] Tạo đơn đặt hàng trên KV
    [Tags]    omni          sendo    create_oder_sendo_case1        quick      song_chet_dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Sendo
    Mở menu cập nhật kết nối sàn giao dịch                                  ${sendo_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV    ${ten_san_pham_tren_san_case1}    ${ten_san_pham_KV_case1}
    ${ma_dh_kv}    Tạo đơn đặt hàng trên sàn Sendo đã có liên kết hàng hoá với hàng KV    ${sendo_shop}
    ...    ${list_prs_num_case1}    ${list_giaban_case1}    2000    Test kh sendo      1B Yết Kiêu     Phường Trần Hưng Đạo     0856936         True
    Đi đến trang 'đặt hàng'
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng    ${ma_dh_kv}    ${ten_san_pham_KV_case1}
    Kiểm tra thông tin số lượng đặt hàng, tiền hàng    ${ten_san_pham_KV_case1}    1    @{list_giaban_case1}    2000
    Kiểm tra thông tin khách hàng    ${ma_dh_kv}    Test kh sendo      1B Yết Kiêu     Phường Trần Hưng Đạo
    [Teardown]    run keywords    Delete order frm Order code    ${ma_dh_kv}     AND    close all browsers

*** Keywords ***
Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${hang_tren_san}    ${ten_hang_KV}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Sendo     ${sendo_shop}    ${hang_tren_san}
    ${check}    run keyword and return status    should contain     ${check_text}    ${ten_hang_KV}
    run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${hang_tren_san}     ${ten_hang_KV}
    Đóng menu danh sách hàng liên kết

Tạo đơn đặt hàng trên sàn Sendo đã có liên kết hàng hoá với hàng KV
    [Arguments]     ${input_sendo_shop}     ${list_product_num}       ${list_price}     ${discount}    ${ten_kh}     ${dia_chi}    ${phuong_xa}    ${dien_thoai}    ${get_id_kh}    ${gen_kh}=True
    ${get_ma_dh_sendo}    Create order Sendo    ${input_sendo_shop}     ${list_product_num}       ${list_price}     ${discount}    ${ten_kh}     ${dia_chi}    ${phuong_xa}    ${dien_thoai}
    ${ma_dh_kv}   Set Variable    DHSDO_${get_ma_dh_sendo}
    skip if
    Wait Until Keyword Succeeds    10x   15s    Assert order exist succeed    ${ma_dh_kv}
    [Return]    ${ma_dh_kv}

Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}    ${ten_hang_hoa_tren_KV}
    FOR    ${i}    IN RANGE    3
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
        run keyword if    '${check}'=='PASS'    exit for loop
        sleep    15s
    END
    Should contain    ${results}    ${ten_hang_hoa_tren_KV}

Kiểm tra thông tin khách hàng
    [Arguments]    ${ma_dh_kv}    ${ten_kh}    ${dia_chi}    ${phuong_xa}
    Assert delivery info by order code until succeed    ${ma_dh_kv}    SENDO    ${ten_kh}    ${dia_chi}   Hồ Chí Minh - Quận 7    ${phuong_xa}

Xoá khách hàng cũ
    [Arguments]     ${dien_thoai}
    Delete customer by phone number thr API      ${dien_thoai}

Kiểm tra trạng thái đơn hàng vận đơn
    [Arguments]    ${list_trangthai_sendo}
    ${result_trangthai_hoadon}       ${result_trangthai_vandon}      ${result_status_vandon}    Check status order and status delivery Sendo    ${list_trangthai_sendo}

Tạo đơn đặt hàng trên sàn Sendo
    [Arguments]    ${input_sendo}  ${list_product_num}    ${list_price}     ${discount}    ${ten_kh}   ${dia_chi}     ${phuong_xa}   ${dien_thoai}
    ${get_ma_dh_sendo}    Create order Sendo     ${input_sendo}  ${list_product_num}    ${list_price}     ${discount}    ${ten_kh}   ${dia_chi}     ${phuong_xa}   ${dien_thoai}
     ${ma_dh_kv}   Set Variable    DHSDO_${get_ma_dh_sendo}
     Wait Until Keyword Succeeds    10x    15s    Assert order exist succeed    ${ma_dh_kv}
    [Return]    ${ma_dh_kv}    ${get_ma_dh_sendo}

Chuyển trạng thái đơn hàng và tạo hoá đơn
    [Arguments]    ${ma_dh_kv}    ${get_ma_dh_sendo}    ${list_trangthai_sendo}
    ${ma_hd_kv}   Set Variable    HDSDO_${get_ma_dh_sendo}
    ${ma_kh}   Get customer code by ma dh frm API    ${ma_dh_kv}
    FOR      ${item_trangthai_sendo}   IN ZIP     ${list_trangthai_sendo}
         Update status Sendo     ${get_ma_dh_sendo}    ${item_trangthai_sendo}
    END
    Wait Until Keyword Succeeds    10x    15s    Kiểm tra hoá đơn tạo thành công    ${ma_hd_kv}
    [Return]       ${ma_hd_kv}

Kiểm tra kết quả tạo đơn hàng
    [Arguments]    ${ma_dh_kv}    ${ma_kh}     ${result_tongcong}     ${discount}
    Assert values by order code until succeed    ${ma_dh_kv}    ${ma_kh}    3    ${result_tongcong}    0    ${discount}

Kiểm tra thông tin hóa đơn
    [Arguments]     ${ma_hd_kv}    ${result_tongcong}    ${result_tongtienhang}    ${ma_kh}    0    ${discount}    ${list_trangthai_sendo}
    Assert values by invoice code until succeed    ${ma_hd_kv}    ${result_tongcong}    ${result_tongtienhang}    ${ma_kh}    0    ${discount}    ${list_trangthai_sendo}

Kiểm tra thông tin khách hàng 2
    [Arguments]      ${ma_hd_kv}    ${ten_kh}    ${dien_thoai}    ${dia_chi}    Hồ Chí Minh - Quận 7     ${phuong_xa}
    Assert delivery info by invoice code until succeed    ${ma_hd_kv}    SENDO    ${ten_kh}    ${dien_thoai}    ${dia_chi}    Hồ Chí Minh - Quận 7     ${phuong_xa}    5    1

Teardown cho tạo hoá đơn
    [Arguments]     ${ma_hd_kv}    ${ma_dh_kv}    ${ma_kh}