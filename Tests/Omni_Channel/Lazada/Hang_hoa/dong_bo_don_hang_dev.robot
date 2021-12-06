*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Api/api_lazada.robot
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
${ten_san_pham_tren_san_case2}    Auto lazada create_oder_lazada_case2 Đồ chơi 1
&{list_sanpham_case_oder_loi_case2}    GHDT0011=15000    #check mã sản phẩm trên https://kvpos.com:55023/ khi tạo đơn hàng với sản phẩm mới vì có thể gây confic giá sản phẩm
${ten_san_pham_KV_case2}    orderERORcase2 sản phẩm tạo đơn đặt hàng lỗi LZD

*** Test Cases ***
Tạo đơn đặt hàng trên KV
    [Tags]      LZD    create_oder_lazada_case1     song_chet_dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV    ${ma_san_pham_tren_san_case1}    ${ten_san_pham_KV_case1}
    ${ma_dh_kv}    Tạo đơn đặt hàng trên sàn Lazada đã có liên kết hàng hoá với hàng KV    ${lazada_shop}
    ...    ${list_sanpham_case_oder}     Hoa      0987456921    Hà Nội        Đống Đa         Yết Kiêu
    Đi đến trang 'đặt hàng'
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng    ${ma_dh_kv}    ${ten_san_pham_KV_case1}
    Kiểm tra thông tin số lượng đặt hàng, tiền hàng    ${ten_san_pham_KV_case1}    1    90000
    Kiểm tra thông tin khách hàng    ${ma_dh_kv}    Hoa    Hà Nội        Đống Đa         Yết Kiêu
    [Teardown]    run keywords    Delete customer by Customer Code    ${ma_dh_kv}     AND    close all browsers

Tạo hoá đơn trên KV
    [Tags]      LZD    create_invoice_lazada_case1     song_chet_dev
    Xoá khách hàng cũ     0986547896
    Kiểm tra trạng thái đơn hàng vận đơn    ${list_trang_thai_van_don}
    ${ma_don_hang_kv}    ${ma_hoa_don_kv}    Tạo đơn và chuyển trạng thái đơn hàng    ${lazada_Shop}    ${list_sanpham_case_hoa_don}      Hoa      0986547896    Hà Nội        Đống Đa         Yết Kiêu     ${list_trang_thai_van_don}
    Kiểm tra kết quả tạo đơn hàng và hoá đơn    ${ma_don_hang_kv}    ${ma_hoa_don_kv}    20000    20000
    Kiểm tra thông tin hoá đơn    ${ma_hoa_don_kv}    Hoa    Hà Nội        Đống Đa         Yết Kiêu
    [Teardown]    Teardown cho tạo hoá đơn     ${ma_don_hang_kv}    ${ma_hoa_don_kv}    0986547896

Đồng bộ đơn hàng thành công qua danh sách lỗi
    [Documentation]    CASE: Chưa có liên kết hàng hoá giữa hàng trên sàn LAZADA và KiotViet
    [Tags]      LZD    create_oder_lazada_case2     song_chet_dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV    ${ten_san_pham_tren_san_case2}
    ${ma_dh_kv}    Tạo đơn đặt hàng trên sàn Lazada với hàng hoá chưa có liên kết với KV    ${lazada_shop}
    ...    ${list_sanpham_case_oder_loi_case2}     Hoa      0987456921    Hà Nội        Đống Đa         Yết Kiêu
    Đi đến trang 'đặt hàng'
    Check kết quả Tạo đơn đặt hàng lỗi trên trang đặt hàng với sản phẩm chưa có liên kết với hàng của KV    ${ma_dh_kv}    GHDT0011
    Đi đến 'Thiết lập cửa hàng'
    Tìm kiếm hàng hoá trên sàn tmdt    Lazada    ${lazada_shop}    ${ten_san_pham_tren_san_case2}
    Liên kết tay sản phẩm trên sàn với sản phẩm KV    ${ten_san_pham_tren_san_case2}    ${ten_san_pham_KV_case2}
    Đóng menu danh sách hàng liên kết
    # đồng bộ đơn qua danh sách lỗi
    Đi đến trang 'đặt hàng'
    Đồng bộ đơn hàng qua danh sách đặt hàng lỗi    ${ma_dh_kv}
    Check kết quả tạo đơn hàng vừa đặt trên trang Giao dịch đặt hàng    ${ma_dh_kv}    ${ten_san_pham_KV_case2}
    Kiểm tra thông tin số lượng đặt hàng, tiền hàng    ${ten_san_pham_KV_case2}    1    15000
    Kiểm tra thông tin khách hàng    ${ma_dh_kv}    Hoa    Hà Nội        Đống Đa         Yết Kiêu
    [Teardown]    run keywords    Xoá liên kết hàng hoá    ${ten_san_pham_tren_san_case2}   AND    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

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

Xoá khách hàng cũ
    [Arguments]    ${dien_thoai}
    Delete customer by phone number thr API      ${dien_thoai}

Kiểm tra trạng thái đơn hàng vận đơn
    [Arguments]    ${list_trangthai_lzd}
     ${result_trangthai_hoadon}       ${result_trangthai_vandon}      ${result_status_vandon}    Check status order and status delivery Lazada    ${list_trangthai_lzd}

Tạo đơn và chuyển trạng thái đơn hàng
    [Arguments]    ${input_shop_lzd}     ${list_product_price}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}     ${list_trangthai_lzd}
    ${list_product}   Get Dictionary Keys     ${list_product_price}
    ${list_price}   Get Dictionary Values     ${list_product_price}
    ${list_sku}    Change price sku in lazada client thr API     ${input_shop_lzd}     ${list_product}     ${list_price}
    ${order_number}     Create order Lazada     ${list_sku}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}
    ${get_oder_id}    Get order id by order number thr API    ${order_number}
    ${ma_don_hang_kv}   Set Variable    DHLZD_${get_oder_id}
    ${ma_hoa_don_kv}   Set Variable    HDLZD_${get_oder_id}.1
    Wait Until Keyword Succeeds    5x    50s    Assert order exist succeed    ${ma_don_hang_kv}
    FOR      ${item_trangthai_lzd}   IN ZIP     ${list_trangthai_lzd}
         Update status order Lazada    ${order_number}    ${list_sku}    ${list_price}     ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}    ${item_trangthai_lzd}
    END
    ${ma_kh}   Get customer code by ma dh frm API    ${ma_don_hang_kv}
    Wait Until Keyword Succeeds    5x    50s    Assert invoice exist succeed    ${ma_hoa_don_kv}
    [Return]    ${ma_don_hang_kv}    ${ma_hoa_don_kv}

Kiểm tra kết quả tạo đơn hàng và hoá đơn
    [Arguments]    ${ma_dh_kv}    ${ma_hd_kv}    ${input_tongtienhang}    ${input_khachcantra}
     ${ma_kh}   Get customer code by ma dh frm API    ${ma_dh_kv}
     Assert values by order code until succeed    ${ma_dh_kv}     ${ma_kh}    3   ${input_tongtienhang}    0    0
    Assert values by invoice code until succeed    ${ma_hd_kv}    ${input_khachcantra}    ${input_tongtienhang}    ${ma_kh}    0    0     Đang xử lý

Kiểm tra thông tin hoá đơn
    [Arguments]    ${ma_hd_kv}     ${ten_kh}    ${dia_chi}    ${khu_vuc}    ${phuong_xa}
    Assert delivery info by invoice code until succeed    ${ma_hd_kv}     LAZADA     ${ten_kh}${SPACE}    0    ${dia_chi}    ${khu_vuc}    ${phuong_xa}   2    1

Teardown cho tạo hoá đơn
    [Arguments]    ${ma_dh_kv}    ${ma_hd_kv}    ${dien_thoai}
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
    ${get_id_kh}   ${get_ma_kh}    Get customer id and code by number phone thr API   ${dien_thoai}
    Delete customer   ${get_id_kh}

Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV
    [Arguments]    ${ten_san_pham_tren_san}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Lazada     ${lazada_shop}    ${ten_san_pham_tren_san}
    ${check}    run keyword and return status    should contain     ${check_text}    Chọn hàng liên kết
    run keyword if     '${check}'=='False'    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết

Tạo đơn đặt hàng trên sàn Lazada với hàng hoá chưa có liên kết với KV
    [Arguments]     ${input_shop_lzd}     ${list_product_price}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}
    ${list_product}   Get Dictionary Keys     ${list_product_price}
    ${list_price}   Get Dictionary Values     ${list_product_price}
    ${list_sku}    Change price sku in lazada client thr API by lazada product     ${input_shop_lzd}     ${list_product}     ${list_price}
    ${order_number}     Create order Lazada     ${list_sku}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}
    ${get_oder_id}    Get order id by order number thr API    ${order_number}
    ${ma_dh_kv}   Set Variable    DHLZD_${get_oder_id}
    [Return]    ${ma_dh_kv}

Check kết quả Tạo đơn đặt hàng lỗi trên trang đặt hàng với sản phẩm chưa có liên kết với hàng của KV
    [Arguments]    ${ma_dh_kv}    ${item_id}
    FOR    ${i}    IN RANGE    4
        Wait Element And Click    ${button_kvopenSyncSalesChannel}
        Wait Element And Input Text    ${text_box_tim_kiem_theo_ma_dat_hang}    ${ma_dh_kv}
        press keys    ${text_box_tim_kiem_theo_ma_dat_hang}    ENTER
        wait until page finish loading
        ${chk}    run keyword and return status    wait until element is enabled     ${xpath_results_search}
        ${results}    run keyword if    '${chk}'=='True'     get text    ${xpath_results_search}
        ${check}    run keyword and return status    should contains      ${results}     Hàng hóa (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;    ${ma_dh_kv}
        click element   ${button_close_oder_errors}
        exit for loop if   '${check}'=='True'
        sleep    30s
        run keyword if    '${i}'=='3'   failure occurred
    END

Liên kết tay sản phẩm trên sàn với sản phẩm KV
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_kv}
    Wait Element And Click    ${textbox_chon_hang_lien_ket}
    wait element and input text    ${input_chon_hang_lien_ket}    ${ten_san_pham_kv}
    wait until page finish loading
    press keys    ${input_chon_hang_lien_ket}    ENTER
    wait until page finish loading

Đồng bộ đơn hàng qua danh sách đặt hàng lỗi
    [Arguments]    ${ma_dh_kv}
    Wait Element And Click    ${button_kvopenSyncSalesChannel}
    Wait Element And Input Text    ${text_box_tim_kiem_theo_ma_dat_hang}    ${ma_dh_kv}
    press keys    ${text_box_tim_kiem_theo_ma_dat_hang}    ENTER
    wait until page finish loading
    wait element and click    ${button_dong_bo_lai}
    wait until page finish loading
    run keyword and ignore error    click element   ${button_close_oder_errors}

Check kết quả tạo đơn hàng vừa đặt trên trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}    ${ten_hang_hoa_tren_KV}
    FOR    ${i}    IN RANGE    3
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
        run keyword if    '${check}'=='PASS'    exit for loop
        sleep    20s
    END
    Should contain    ${results}    ${ten_hang_hoa_tren_KV}

Xoá liên kết hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}
    Đi đến 'Thiết lập cửa hàng'
    xoá hàng hoá liên kết trên sàn và KV    Lazada    ${lazada_shop}    ${ten_san_pham_tren_san}