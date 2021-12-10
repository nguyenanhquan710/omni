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
&{list_prs_num_case1}        KLCB004=1    #  => NOTE: nếu kiểm tra thấy đơn hàng về trong đơn hàng lỗi, kiểm tra số lượng tồn kho
${ten_san_pham_KV_case1}     auto create_oder_sendo_case1 KLCB004
${ma_san_pham_tren_san_case1}     SKU31020
@{list_giaban_case1}        75000
#create_INVOCE_sendo_case1
@{list_trang_thai_van_don}    6     7       8
&{list_sanpham_case_hoa_don}    KLCB004=2
${gia_ban}    30000

*** Test Cases ***
Tạo đơn đặt hàng trên KV
    [Tags]      Sendo    create_oder_sendo_case1        song_chet_dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Sendo
    Mở menu cập nhật kết nối sàn giao dịch                                  ${sendo_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV    ${ma_san_pham_tren_san_case1}    ${ten_san_pham_KV_case1}
    ${ma_dh_kv}    Tạo đơn đặt hàng trên sàn Sendo đã có liên kết hàng hoá với hàng KV    ${sendo_shop}
    ...    ${list_prs_num_case1}    ${list_giaban_case1}    2000    Test kh sendo      1B Yết Kiêu     Phường Trần Hưng Đạo     0856936         True
    Đi đến trang 'đặt hàng'
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng    ${ma_dh_kv}    ${ten_san_pham_KV_case1}
    Kiểm tra thông tin số lượng đặt hàng, tiền hàng    ${ten_san_pham_KV_case1}    1    @{list_giaban_case1}    2000
    Kiểm tra thông tin khách hàng    ${ma_dh_kv}    Test kh sendo      1B Yết Kiêu     Phường Trần Hưng Đạo
    [Teardown]    run keywords    Delete customer by Customer Code    ${ma_dh_kv}     AND    close all browsers

Tạo hoá đơn KV
    [Tags]    Sendo    create_INVOCE_sendo_case1        song_chet_dev
    Xoá khách hàng cũ     02582
    Kiểm tra trạng thái đơn hàng vận đơn    ${list_trang_thai_van_don}
    ${ma_dh_kv}    ${get_ma_dh_sendo}    Tạo đơn đặt hàng trên sàn Sendo    ${sendo_Shop}    ${list_sanpham_case_hoa_don}     ${gia_ban}     0
    ...    Test kh sendo      1B Yết Kiêu     Phường Trần Hưng Đạo     02582
    ${ma_hd_kv}    Chuyển trạng thái đơn hàng và tạo hoá đơn    ${ma_dh_kv}    ${get_ma_dh_sendo}    ${list_trang_thai_van_don}
    Kiểm tra kết quả tạo đơn hàng và hoá đơn    ${ma_don_hang_kv}    ${ma_hoa_don_kv}    20000    20000
    Kiểm tra thông tin hoá đơn    ${ma_hoa_don_kv}    Hoa    Hà Nội        Đống Đa         Yết Kiêu
    [Teardown]    Teardown cho tạo hoá đơn     ${ma_dh_kv}    ${ma_hd_kv}    02582


Đồng bộ đơn hàng thành công qua danh sách lỗi
    [Tags]      Sendo    create_oder_sendo_case3        song_chet_dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    #Tạo đơn đặt hàng trên sàn shopee với sản phẩm chưa có liên kết với hàng của KV
    ${ten_san_pham_tren_san}    ${ma_sku}    Lấy Danh sách tên và Sku hàng hoá Chưa liên kết trên sàn TMDT    Sendo    ${sendo_shop}
    ${list_prs_num_case3}    Tạo list gồm SKU sản phẩm và số lượng đặt hàng    ${ma_sku}[6]    2
    ${ma_dh_kv}    ${get_item_id}    Tạo đơn đặt hàng trên sàn Sendo đã có liên kết hàng hoá với hàng KV   ${sendo_shop}    ${list_prs_num_case3}   80000    0   Test kh shopee   Quận Hoàn Kiếm     Nguyễn Du    098745214    True
    # check trên giao diện
    Đi đến trang 'đặt hàng'

*** Keywords ***
Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${hang_tren_san}    ${ten_hang_KV}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Sendo     ${sendo_shop}    ${hang_tren_san}
    ${check}    run keyword and return status    should contain     ${check_text}    ${ten_hang_KV}
    run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${ten_hang_KV}     ${ten_hang_KV}
    Đóng menu danh sách hàng liên kết

Tạo đơn đặt hàng trên sàn Sendo đã có liên kết hàng hoá với hàng KV
    [Arguments]     ${input_sendo_shop}     ${list_product_num}       ${list_price}     ${discount}    ${ten_kh}     ${dia_chi}    ${phuong_xa}    ${dien_thoai}    ${get_id_kh}    ${gen_kh}=True
    ${get_ma_dh_sendo}    Create order Sendo    ${input_sendo_shop}     ${list_product_num}       ${list_price}     ${discount}    ${ten_kh}     ${dia_chi}    ${phuong_xa}    ${dien_thoai}
    ${ma_dh_kv}   Set Variable    DHSDO_${get_ma_dh_sendo}
    Wait Until Keyword Succeeds    10x    30s    Assert order exist succeed    ${ma_dh_kv}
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
     Wait Until Keyword Succeeds    10x    30s    Assert order exist succeed    ${ma_dh_kv}
    [Return]    ${ma_dh_kv}    ${get_ma_dh_sendo}

Chuyển trạng thái đơn hàng và tạo hoá đơn
    [Arguments]    ${ma_dh_kv}    ${get_ma_dh_sendo}    ${list_trangthai_sendo}
    ${ma_hd_kv}   Set Variable    HDSDO_${get_ma_dh_sendo}
    ${ma_kh}   Get customer code by ma dh frm API    ${ma_dh_kv}
    FOR      ${item_trangthai_sendo}   IN ZIP     ${list_trangthai_sendo}
         Update status Sendo     ${get_ma_dh_sendo}    ${item_trangthai_sendo}
    END
    Wait Until Keyword Succeeds    10x    30s    Assert invoice exist succeed    ${ma_hd_kv}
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