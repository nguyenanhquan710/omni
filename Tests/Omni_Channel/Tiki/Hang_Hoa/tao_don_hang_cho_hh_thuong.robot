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
#case 1 tạo đơn đặt hàng
@{list_SKU_sp_tren_san_1}    12111841
@{list_ten_sp_tren_san_1}    Gấu Bông Gối Ôm Hình Hải Cẩu Dễ Thương Vải 3D Siêu Mịn 50cm Quà Tặng Độc Lạ
@{list_gia_sp_1}    6000
@{list_so_luong_sp_1}    2
@{list_ten_sp_KV_1}    Auto create oder Tiki Bút bi
@{list_ma_hang_KV_1}    ATtikicreateODERcase1
@{thanh_tien_1}     12000
#case 2 tạo hoá đơn
@{list_trang_thai_van_don}   picking     packaging    finished_packing      ready_to_ship      shipping    successful_delivery
&{list_sanpham_case_invoice}     TPG01autoInvoice=2     #Auto create invoce Tiki Dầu gội số 1 - list gồm mã sản phẩm KV và số lượng đặt hàng
@{gia_san_pham_case1_invoice}      20000
${ten_san_pham_tren_san_case_invoice}    Gấu bông sư tử nằm nhồi bông size 70cm
#case 3 Đồng bộ đơn hàng thành công qau danh sách đơn lỗi
${ten_san_pham_tren_san_case2}    GẤU BÔNG set 3 ANH EM NHÀ GẤU
&{list_sanpham_case_oder_loi_case2}    TIKI1102=2    #check mã sản phẩm trên https://kvpos.com:55023/ khi tạo đơn hàng với sản phẩm mới vì có thể gây confic giá sản phẩm
@{gia_san_pham_order_error}    140000
${ten_san_pham_KV_case2}    Auto tạo đơn đặt hàng lỗi Tiki son môi

*** Test Cases ***
Tạo sản phẩm Kv khi lần đầu chạy TC trên shop mới
    [Tags]   Tiki    Prepare
    [Template]    Tạo hàng hoá KV trên trang Danh mục qua API
    ATtikicreateODERcase1               Auto create oder Tiki Bút bi                auto_test    6000          1000           9999

Tạo đơn đặt hàng trên KV
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV
    [Tags]      Tiki    create_oder_TIKI_case1     smoke      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_1}                   ${list_ten_sp_KV_1}
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                                ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                            ...    ${list_gia_sp_1}                     ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng    ${ma_dh_kv}
    Kiểm tra thông tin trên phiếu đặt hàng                                  ${list_ma_hang_KV_1}                        ${list_ten_sp_KV_1}             ${list_so_luong_sp_1}
                                                                            ...    ${list_gia_sp_1}                     ${list_gia_sp_1}                ${thanh_tien_1}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo đơn đặt hàng: ${ma_dh_kv} từ đơn đặt hàng ${get_ma_dh_tiki} trên Tiki
    [Teardown]    run keywords    Delete customer by Customer Code    ${ma_dh_kv}     AND    close all browsers

Tạo hoá đơn trên KV
    [Documentation]     tạo hoá đơn với case "đơn hàng được giao thành công
    [Tags]      LZD    create_invoice_tiki_case1     smoke      dev
    ${ma_dh_kv}    ${ma_hd_kv}    ${ma_kh}    Tạo đơn đặt hàng trên sàn Tiki và chuyển trạng thái giao hàng   ${tiki_shop}    ${list_sanpham_case_invoice}    ${ten_san_pham_tren_san_case_invoice}
    ...    ${gia_san_pham_case1_invoice}    0    0    Test kh tiki      1B Yết Kiêu     Hà Nội     Quận Hoàn Kiếm    Phường Trần Hưng Đạo     none    ${list_trang_thai_van_don}
    Kiểm tra kết quả tạo đơn hàng và hoá đơn    ${ma_dh_kv}    ${ma_hd_kv}    ${ma_kh}     40000
    Kiểm tra thông tin hoá đơn    ${ma_hd_kv}    TIKI    Test kh tiki    none      1B Yết Kiêu     Hà Nội     Quận Hoàn Kiếm    Phường Trần Hưng Đạo
    [Teardown]    Teardown cho tạo hoá đơn      ${ma_dh_kv}    ${ma_hd_kv}    ${ma_kh}

Đồng bộ đơn hàng thành công qua danh sách lỗi
    [Documentation]    CASE: Chưa có liên kết hàng hoá giữa hàng trên sàn TIKI và KiotViet
    [Tags]      TIKI    create_oder_tiki_case2     smoke      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV    ${ten_san_pham_tren_san_case2}
    ${ma_dh_kv}    Tạo đơn đặt hàng trên sàn Tiki với hàng hoá chưa có liên kết với KV    ${tiki_shop}    ${list_sanpham_case_oder_loi_case2}
    ...    ${ten_san_pham_tren_san_case2}    ${gia_san_pham_order_error}      0    0    Test kh tiki    1B Yết Kiêu     Hà Nội     Quận Hoàn Kiếm    Phường Trần Hưng Đạo     0985214563
    Đi đến trang 'đặt hàng'
    Check kết quả Tạo đơn đặt hàng lỗi trên trang đặt hàng với sản phẩm chưa có liên kết với hàng của KV    ${ma_dh_kv}    667567
    Đi đến 'Thiết lập cửa hàng'
    Tìm kiếm hàng hoá trên sàn tmdt    Tiki    ${tiki_shop}    ${ten_san_pham_tren_san_case2}
    Liên kết tay sản phẩm trên sàn với sản phẩm KV    ${ten_san_pham_tren_san_case2}    ${ten_san_pham_KV_case2}
    Đóng menu danh sách hàng liên kết
    # đồng bộ đơn qua danh sách lỗi
    Đi đến trang 'đặt hàng'
    Đồng bộ đơn hàng qua danh sách đặt hàng lỗi    ${ma_dh_kv}
    Check kết quả tạo đơn hàng vừa đặt trên trang Giao dịch đặt hàng    ${ma_dh_kv}    ${ten_san_pham_KV_case2}
    Kiểm tra thông tin số lượng đặt hàng, tiền hàng    ${ten_san_pham_KV_case2}    2    280000
    Kiểm tra thông tin khách hàng case đơn lỗi    ${ma_dh_kv}   TIKI    Test kh tiki     1B Yết Kiêu     Việt Nam    Phường Trần Hưng Đạo
    [Teardown]    run keywords    Xoá liên kết hàng hoá    ${ten_san_pham_tren_san_case2}   AND    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

*** Keywords ***
Kiểm tra thông tin trên phiếu đặt hàng
   [Arguments]    ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    ${list_so_luong_san_pham}    ${list_don_gia_san_pham}
    ...     ${list_gia_ban_san_pham}    ${list_thanh_tien}     ${trang_thai}=Phiếu tạm    ${list_giam_gia_san_pham}=0    ${giam_gia}=0
    ${tong_so_luong}    evaluate    0
    ${tong_tien_hang}   evaluate    0
    ${length}   get length    ${list_so_luong_san_pham}
    FOR    ${index}    IN RANGE    ${length}
        ${tong_so_luong}    evaluate    ${tong_so_luong}+${list_so_luong_san_pham[${index}]}
        ${tong_tien_hang}   evaluate    ${tong_tien_hang}+${list_gia_ban_san_pham[${index}]}*${list_so_luong_san_pham[${index}]}
    END
    ${tong_cong}        evaluate    ${tong_tien_hang}-${giam_gia}
    Kiểm tra giá trị mã đặt hàng                    ${ma_dh_kv}
    Kiểm tra trạng thái đơn hàng                    ${trang_thai}
    Kiểm tra giá trị người nhận                     ${ten_kh}${SPACE}
    Kiểm tra giá trị điện thoại                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ                        ${dia_chi}
    Kiểm tra giá trị khu vực                        ${thanh_pho} - ${khu_vuc}
    Kiểm tra giá trị phường xã                      ${phuong_xa}
    Kiểm tra danh sách hàng hóa trong đơn hàng
    ...     ${list_ma_hang_tren_kv}
    ...     ${list_ten_san_pham_tren_kv}
    ...     ${list_so_luong_san_pham}
    ...     ${list_don_gia_san_pham}
    ...     ${list_giam_gia_san_pham}
    ...     ${list_gia_ban_san_pham}
    ...     ${list_thanh_tien}
    Kiểm tra tổng số lượng của đơn hàng             ${tong_so_luong}
    Kiểm tra tổng tiền hàng của đơn hàng            ${tong_tien_hang}
    Kiểm tra giảm giá của đơn hàng                  0
    Kiểm tra tổng giá của đơn hàng                  ${tong_cong}
    Kiểm tra số tiền khách đã trả của đơn hàng      0

Tạo đơn đặt hàng trên sàn Tiki
        [Arguments]    ${input_shop_tiki}    ${list_sku_san_pham}     ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}
    ${info}    Tạo đơn đặt hàng sàn Tiki     ${input_shop_tiki}    ${list_sku_san_pham}   ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}
    ${get_ma_dh_tiki}     get from dictionary    ${info}     ma_dh_tiki
    ${item_id}              get from dictionary    ${info}     item_id
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${thanh_pho}            get from dictionary    ${info}     thanh_pho
    ${khu_vuc}              get from dictionary    ${info}     khu_vuc
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    set test variable    ${ma_dh_kv}     DHTIKI_${get_ma_dh_tiki}
    set test variable    ${ma_kh}        KHTIKI${get_ma_dh_tiki}
    set test variable    ${ma_hd_Kv}     HDTIKI_${get_ma_dh_tiki}
    set test variable    ${get_ma_dh_tiki}        ${get_ma_dh_tiki}
    set test variable    ${get_item_id}  ${item_id}
    set test variable    ${ten_kh}       ${ten_kh}
    set test variable    ${dien_thoai}   ${dien_thoai}
    set test variable    ${dia_chi}      ${dia_chi}
    set test variable    ${phuong_xa}    ${phuong_xa}
    set test variable    ${thanh_pho}    ${thanh_pho}
    set test variable    ${khu_vuc}      ${khu_vuc}
    log to console      Check mã đơn hàng ${ma_dh_kv}

Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${list_san_pham_san}    ${list_san_pham_kv}
    ${length}     Get Length    ${list_san_pham_san}
    FOR    ${index}      IN RANGE    ${length}
        ${text}    Tìm kiếm hàng hoá trên sàn TMDT     Tiki     ${tiki_shop}    ${list_san_pham_san[${index}]}
        ${check}    run keyword and return status    should contain     ${text}    ${list_san_pham_kv[${index}]}
        run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${list_san_pham_san[${index}]}     ${list_san_pham_kv[${index}]}
        Đóng menu danh sách hàng liên kết
    END

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${check}    Wait Until Keyword Succeeds    6x    30s    Assert order exist succeed    ${ma_dh_kv}
    run keyword if    '${check}'=='False'    FAIL    Đơn hàng ${ma_dh_kv} tạo không thành công

Tạo đơn đặt hàng trên sàn Tiki đã có liên kết hàng hoá với hàng KV
    [Arguments]     ${input_shop_tiki}    ${list_product_num}    ${product_name}    ${list_price}     ${list_discount}     ${list_discount_point}     ${ten_kh}     ${dia_chi}   ${thanh_pho}    ${khu_vuc}      ${phuong_xa}   ${dien_thoai}
    ${get_ma_dh_tiki}    Create order Tiki thr API     ${input_shop_tiki}  ${list_product_num}    ${product_name}    ${list_price}     ${list_discount}     ${list_discount_point}     ${ten_kh}     ${dia_chi}   ${thanh_pho}    ${khu_vuc}      ${phuong_xa}   ${dien_thoai}
    ${ma_dh_kv}   Set Variable    DHTIKI_${get_ma_dh_tiki}
    Wait Until Keyword Succeeds    5x    30s    Assert order exist succeed    ${ma_dh_kv}
    [Return]    ${ma_dh_kv}

Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}
    FOR    ${i}    IN RANGE    3
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
        run keyword if    '${check}'=='PASS'    exit for loop
        sleep    15s
    END

Kiểm tra thông tin khách hàng
    [Arguments]   ${ma_dh_kv}     ${input_dtgh}     ${input_ten_kh}   ${input_diachi}   ${input_thanhpho}    ${input_khuvuc}   ${input_phuongxa}
    Assert delivery info by order code until succeed   ${ma_dh_kv}    ${input_dtgh}    ${input_ten_kh}    ${input_diachi}   ${input_thanhpho} - ${input_khuvuc}    ${input_phuongxa}

Kiểm tra thông tin khách hàng case đơn lỗi
    [Arguments]   ${ma_dh_kv}     ${input_dtgh}     ${input_ten_kh}   ${input_diachi}    ${input_khuvuc}   ${input_phuongxa}
    Assert delivery info by order code until succeed   ${ma_dh_kv}    ${input_dtgh}    ${input_ten_kh}    ${input_diachi}     ${input_khuvuc}    ${input_phuongxa}

Tạo đơn đặt hàng trên sàn Tiki và chuyển trạng thái giao hàng
    [Arguments]    ${input_shop_tiki}  ${list_product_num}   ${product_name}     ${list_price}     ${list_discount}     ${list_discount_point}     ${ten_kh}     ${dia_chi}   ${thanh_pho}    ${khu_vuc}      ${phuong_xa}   ${dien_thoai}    ${list_trangthai_tiki}
    ${get_ma_dh_tiki}    Create order Tiki thr API     ${input_shop_tiki}  ${list_product_num}    ${product_name}    ${list_price}     ${list_discount}     ${list_discount_point}     ${ten_kh}     ${dia_chi}   ${thanh_pho}    ${khu_vuc}      ${phuong_xa}   ${dien_thoai}
    #chuyển sang trạng thái picking
    Update status delivery in Tiki order        ${get_ma_dh_tiki}    ${list_trangthai_tiki[0]}
    ${ma_dh_kv}   Set Variable    DHTIKI_${get_ma_dh_tiki}
    ${ma_hd_kv}   Set Variable    HDTIKI_${get_ma_dh_tiki}
    ${ma_kh}      Set Variable    KHTIKI${get_ma_dh_tiki}
    Wait Until Keyword Succeeds    5x    40s    Assert order exist succeed    ${ma_dh_kv}
    #chuyển các trạng thái giao hàng
    FOR      ${item_trangthai_tiki}   IN ZIP     ${list_trangthai_tiki}
         Update status delivery in Tiki order        ${get_ma_dh_tiki}    ${item_trangthai_tiki}
    END
    Wait Until Keyword Succeeds    4x    60s    Assert invoice exist succeed     ${ma_hd_kv}
    [Return]    ${ma_dh_kv}    ${ma_hd_kv}    ${ma_kh}

Kiểm tra kết quả tạo đơn hàng và hoá đơn
    [Arguments]    ${ma_dh_kv}    ${ma_hd_kv}    ${ma_kh}    ${input_tongtienhang}
    Assert values by order code until succeed    ${ma_dh_kv}    ${ma_kh}    3    ${input_tongtienhang}    0    0
    Assert values by invoice code until succeed     ${ma_hd_kv}     ${input_tongtienhang}    ${input_tongtienhang}    ${ma_kh}     0    0     Đang xử lý

Kiểm tra thông tin hoá đơn
    [Arguments]    ${ma_hd_kv}     ${input_dtgh}     ${input_ten_kh}    ${input_sdt}    ${input_diachi}   ${input_thanhpho}    ${input_khuvuc}   ${input_phuongxa}
    Assert delivery info by invoice code until succeed    ${ma_hd_kv}     ${input_dtgh}    ${input_ten_kh}    ${EMPTY}    ${input_diachi}    ${input_thanhpho} - ${input_khuvuc}    ${input_phuongxa}    3    1

Teardown cho tạo hoá đơn
    [Arguments]    ${ma_dh_kv}    ${ma_hd_kv}    ${ma_kh}
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
    Delete customer by Customer Code    ${ma_kh}

Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV
    [Arguments]    ${ten_san_pham_tren_san}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Tiki    ${tiki_shop}    ${ten_san_pham_tren_san}
    ${check}    run keyword and return status    should contain     ${check_text}    Chọn hàng liên kết
    run keyword if     '${check}'=='False'    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết

Tạo đơn đặt hàng trên sàn Tiki với hàng hoá chưa có liên kết với KV
    [Arguments]     ${input_shop_tiki}    ${list_product_num}    ${product_name}    ${list_price}     ${list_discount}     ${list_discount_point}     ${ten_kh}     ${dia_chi}   ${thanh_pho}    ${khu_vuc}      ${phuong_xa}   ${dien_thoai}
    ${get_ma_dh_tiki}    Create order Tiki thr API by Sku product of Tiki     ${input_shop_tiki}   ${list_product_num}    ${product_name}    ${list_price}     ${list_discount}     ${list_discount_point}     ${ten_kh}     ${dia_chi}   ${thanh_pho}    ${khu_vuc}      ${phuong_xa}   ${dien_thoai}
    ${ma_dh_kv}   Set Variable    DHTIKI_${get_ma_dh_tiki}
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
        ${check}    run keyword and return status    should match regexp      ${results}     Hàng hóa ${ten_san_pham_tren_san_case2}.*chưa liên kết với hàng hóa nào trên KiotViet;    ${ma_dh_kv}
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
    xoá hàng hoá liên kết trên sàn và KV    Tiki    ${tiki_shop}    ${ten_san_pham_tren_san}