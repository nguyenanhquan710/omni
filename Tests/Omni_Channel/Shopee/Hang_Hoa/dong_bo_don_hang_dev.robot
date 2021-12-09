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
Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers

*** Variables ***
#case 1 tạo đơn đặt hàng
${ten_san_pham_tren_san_case_oder_1}    Muối sấy Ngọc Yến
${sku_san_pham_tren_san_case_oder_1}    MSNY1
${ten_san_pham_tren_KV_case_oder1}    auto create_oder_shopee_case1 son moi
@{list_sku_san_pham}        MSNY1
@{list_so_luong_san_pham}   1
@{list_gia_san_pham}        100000
# case 2 tạo hóa đơm
${ten_san_pham_KV}    inventoryCase1 vở học sinh
&{list_prs_num}        TPC001=3
@{list_shopee}     SHIPPED   TO_CONFIRM_RECEIVE     CANCELLED
#case 3 đồng bộ đơn hàng qua danh sách đơn lỗi
${ten_san_pham_tren_san_oder_erorr}     new product
@{list_ma_SKU_sna_pham_tren_san_case_oder_error}    SPT002
@{list_so_luong_san_pham_case_oder_erorr}    2
@{list_gia_san_pham_case_oder_erorr}    100000
${ten_san_pham_KV_case_invoice}    Auto oder erorr case nước hoa

*** Test Cases ***
Tạo đơn đặt hàng trên sàn Shopee
    [Tags]    shopee_Synch_Case1    song_chet_dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    #Tạo đơn đặt hàng trên sàn shopee với sản phẩm đã liên kết với hàng của KV
    Kiểm tra liên kết hàng hoá giữa sàn và KV    ${ten_san_pham_tren_san_case_oder_1}    ${ten_san_pham_tren_KV_case_oder1}
    Tạo đơn đặt hàng trên sàn shopee   ${shopee_shop}   ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công    ${ma_dh_kv}
    #Check trên giao diện
    Đi đến trang 'đặt hàng'
    Check kết quả tạo đơn hàng vừa đặt trên trang Giao dịch đặt hàng    ${ma_dh_kv}    ${ten_san_pham_tren_KV_case_oder1}
    [Teardown]    run keywords    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

Tạo hoá đơn cho sản phẩm thường
    [Tags]    shopee_Synch_Case2    song_chet_dev
     Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    #Tạo đơn đặt hàng trên sàn shopee với sản phẩm đã liên kết với hàng của KV nếu sản phẩm trên sàn chưa liên kết thì đơn đặt hàng sẽ nằm trong danh sách đơn lỗi
    Kiểm tra liên kết hàng hoá giữa sàn và KV    ${ten_san_pham_tren_san_case_oder_2}    ${ten_san_pham_KV_case_oder_2}
    Tạo đơn đặt hàng trên sàn shopee   ${shopee_shop}    ${list_sku_san_pham_tren_san_case_oder_2}     ${list_so_luong_dat_hang_case_2}    ${list_gia_san_pham_case_2}
    Chờ đến khi đơn hàng tạo thành công    ${ma_dh_kv}
    Chuyển trạng thái đơn hàng    ${shopee_shop}    ${ma_dh}    READY_TO_SHIP     LOGISTICS_READY
    Chờ đến khi hoá đơn được tạo thành công    ${ma_dh}
    [Teardown]    run keyword and ignore error    run keywords  Delete invoice by invoice code    ${ma_hd_kv}    AND    Delete order frm Order code    ${ma_dh_kv}

Đồng bộ đơn hàng thành công qua danh sách lỗi
    [Documentation]    case1: Hàng hóa chưa được liên kết     expect: 1: Đơn hiển thị trong DS đơn lỗi
    ...    case2: liên kết hàng hoá với hàng trên KV      expect: đơn được đồng bộ thành công qua danh sách lỗi
    [Tags]    shopee_Synch_Case3    song_chet_dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    #case 1
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    #Tạo đơn đặt hàng trên sàn shopee với sản phẩm chưa có liên kết với hàng của KV
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV    ${ten_san_pham_tren_san_oder_erorr}
    Tạo đơn đặt hàng trên sàn shopee   ${shopee_shop}   ${list_ma_SKU_sna_pham_tren_san_case_oder_error}   ${list_so_luong_san_pham_case_oder_erorr}
    ...    ${list_gia_san_pham_case_oder_erorr}
    Đi đến trang 'đặt hàng'
    Check kết quả Tạo đơn đặt hàng trên sàn shopee với sản phẩm chưa có liên kết với hàng của KV    ${ma_dh_kv}    ${get_item_id}
    #CASE 2
    Đi đến 'Thiết lập cửa hàng'
    Tìm kiếm hàng hoá trên sàn tmdt    Shopee    ${shopee_shop}    ${ten_san_pham_tren_san_oder_erorr}
    Liên kết tay sản phẩm trên sàn với sản phẩm KV    ${ten_san_pham_tren_san_oder_erorr}     ${ten_san_pham_KV_case_invoice}
    Đóng menu danh sách hàng liên kết
    # đồng bộ đơn qua danh sách lỗi
    Đi đến trang 'đặt hàng'
    Đồng bộ đơn hàng qua danh sách đặt hàng lỗi    ${ma_dh_kv}
    Check kết quả tạo đơn hàng vừa đặt trên trang Giao dịch đặt hàng    ${ma_dh_kv}    ${ten_san_pham_KV_case_invoice}
    [Teardown]    run keywordS    Xoá liên kết hàng hoá    ${ten_san_pham_tren_san_oder_erorr}    AND    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

Tạo đơn đặt hàng cho hàng hóa thường
    [Tags]    SPE01
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV    ${ten_san_pham_tren_san_case_oder_1}    ${ten_san_pham_tren_KV_case_oder1}
    Tạo đơn đặt hàng trên sàn shopee   ${shopee_shop}    ${san_pham_case_order_1}
    Chờ đến khi đơn hàng tạo thành công    ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Kiểm tra thông tin đơn hàng trên Kiotviet
    [Teardown]    run keywords    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

Tạo đơn đặt hàng cho hàng hóa thường
    [Tags]    SPE03
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                  ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV    ${ten_san_pham_tren_san_case_oder_1}    ${ten_san_pham_tren_KV_case_oder1}
    Tạo đơn đặt hàng trên sàn shopee    ${shopee_shop}   ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}
    Update order status cancelled Shopee thr API    ${shopee_shop}   ${ma_dh}    CANCELLED  LOGISTICS_READY
    Chờ đến khi đơn hàng tạo thành công    ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Chọn filter 'Đã hủy'
    Kiểm tra thông tin đơn hàng trên Kiotviet   Đã Hủy

#    [Teardown]    run keywords    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

*** Keywords ***
Chờ đến khi hoá đơn được tạo thành công
    [Arguments]    ${ma_dh}
    ${ma_hd_kv}    set variable    HDSPE_${ma_dh}
    Wait Until Keyword Succeeds    10x    30s    Assert order exist succeed    ${ma_dh_kv}
    set test variable    ${ma_hd_kv}    ${ma_hd_kv}

Chuyển trạng thái đơn hàng
    [Arguments]    ${input_shop_shopee}   ${get_ma_dh_shopee}     ${trang_thai_dh}    ${logic_dh}
    Update order status Shopee thr API    ${input_shop_shopee}   ${get_ma_dh_shopee}     ${trang_thai_dh}    ${logic_dh}

Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV
    [Arguments]    ${ten_san_pham_tren_san}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Shopee     ${shopee_shop}    ${ten_san_pham_tren_san}
    ${check}    run keyword and return status    should contain     ${check_text}    Chọn hàng liên kết
    run keyword if     '${check}'=='False'    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết

Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${hang_tren_san}    ${ten_hang_KV}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Shopee     ${shopee_shop}    ${hang_tren_san}
    ${check}    run keyword and return status    should contain     ${check_text}    ${ten_hang_KV}
    run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${ten_hang_KV}     ${ten_hang_KV}
    Đóng menu danh sách hàng liên kết

Tạo hoá đơn     #SẼ XOÁ VÀO LẦN TỚI
    [Arguments]    ${input_shop_shopee}     ${list_product_num}       ${input_price}    ${giam_gia_dh}    ${ten_kh}     ${dia_chi}   ${phuong_xa}   ${dien_thoai}     ${list_trangthai_shopee}
    ${get_id_kh}   ${get_ma_kh}    Get customer id and code by number phone thr API   ${dien_thoai}
    Run Keyword If    ${get_id_kh}!=0     Delete customer   ${get_id_kh}
    Log   check trạng thái đơn hàng, vận đơn
    ${result_trangthai_hoadon}       ${result_trangthai_vandon}      ${result_status_vandon}    Check status order and status delivery Shopee    ${list_trangthai_shopee}
    Log    tính tổng tiền hàng, tồn kho
    ${list_product}   Get Dictionary Keys     ${list_product_num}
    ${list_nums}   Get Dictionary Values     ${list_product_num}
    ${result_tongtienhang}    Multiplication and round    ${input_price}     ${list_nums[0]}
    ${result_khachcantra}      Minus   ${result_tongtienhang}      ${giam_gia_dh}
    ${get_list_product_type}    ${get_list_imei_status}      Get list product type and imei status frm API   ${list_product}
    ${result_onhand}   Get onhand frm API       ${list_product[0]}
    ${result_onhand}      Minus    ${result_onhand}    ${list_nums[0]}
    ${result_onhand_af_ex}      Run Keyword If    ${get_list_product_type[0]}==1 or ${get_list_product_type[0]}==3     Set Variable      0     ELSE    Set Variable      ${result_onhand}
    ${list_result_onhand_af_ex}   Create List    ${result_onhand_af_ex}
    Log    tạo đơn shopee và chuyển trạng thái
    ${get_ma_dh_shopee}    Create order Shopee thr API      ${input_shop_shopee}  ${list_product_num}    ${input_price}     ${giam_gia_dh}    ${ten_kh}     ${dia_chi}   ${phuong_xa}   ${dien_thoai}
    Update order status Shopee thr API    ${input_shop_shopee}   ${get_ma_dh_shopee}   READY_TO_SHIP     LOGISTICS_READY
    ${ma_dh_kv}   Set Variable    DHSPE_${get_ma_dh_shopee}
    ${ma_hd_kv}   Set Variable    HDSPE_${get_ma_dh_shopee}
    Wait Until Keyword Succeeds    10x    30s    Assert order exist succeed    ${ma_dh_kv}
    ${ma_kh}   Get customer code by ma dh frm API    ${ma_dh_kv}
    Wait Until Keyword Succeeds    10x    30s    Assert invoice exist succeed    ${ma_hd_kv}
    FOR      ${item_trangthai_shopee}   IN ZIP     ${list_trangthai_shopee}
         Run Keyword If     '${item_trangthai_shopee}'=='READY_TO_SHIP'    Update order status Shopee thr API    ${input_shop_shopee}   ${get_ma_dh_shopee}    ${item_trangthai_shopee}     LOGISTICS_READY
         ...   ELSE IF     '${item_trangthai_shopee}'=='TO_CONFIRM_RECEIVE'      Update order status Shopee thr API    ${input_shop_shopee}   ${get_ma_dh_shopee}    ${item_trangthai_shopee}    none    ELSE IF     '${item_trangthai_shopee}'=='CANCELLED'     Update logistics status Shopee thr API      ${get_ma_dh_shopee}      ${item_trangthai_shopee}    LOGISTICS_DELIVERY_FAILED
         ...   ELSE IF     '${item_trangthai_shopee}'=='COMPLETED'     Update logistics status Shopee thr API     ${get_ma_dh_shopee}      ${item_trangthai_shopee}    	LOGISTICS_DELIVERY_DONE
    END
    Log    validate af ex
    Assert values by order code until succeed    ${ma_dh_kv}    ${ma_kh}    3    ${result_khachcantra}    0    ${giam_gia_dh}
    Assert values by invoice code until succeed    ${ma_hd_kv}     ${result_khachcantra}    ${result_tongtienhang}    ${ma_kh}    0    ${giam_gia_dh}    ${result_trangthai_hoadon}
    Assert delivery info by invoice code until succeed    ${ma_hd_kv}    SHOPEE    ${ten_kh}    ${dien_thoai}    0    ${dia_chi}    ${phuong_xa}    ${result_status_vandon}    1
    Assert list of Onhand after execute      ${list_product}    ${list_result_onhand_af_ex}
    [Return]    ${ma_hd_kv}    ${ma_dh_kv}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    Wait Until Keyword Succeeds    10x    30s    Assert order exist succeed    ${ma_dh_kv}

Check kết quả tạo đơn hàng vừa đặt trên trang Giao dịch đặt hàng
    [Arguments]    ${ma_dh_kv}      ${ten_hang_hoa_tren_KV}
    FOR    ${i}    IN RANGE    3
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_dh_kv}
        run keyword if    '${check}'=='PASS'    exit for loop
        sleep    15s
    END
    Should contain    ${results}    ${ten_hang_hoa_tren_KV}

Kiểm tra thông tin đơn hàng trên Kiotviet
    [Arguments]    ${trang_thai}=Phiếu tạm
    Tìm kiếm đơn hàng theo mã phiếu đặt     ${ma_dh_kv}
    Kiểm tra giá trị mã đặt hàng            ${ma_dh_kv}
    Kiểm tra giá trị tên khách hàng         ${ma_kh}
    Kiểm tra trạng thái đơn hàng            ${trang_thai}

Liên kết tay sản phẩm trên sàn với sản phẩm KV
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_kv}
    Wait Element And Click    ${textbox_chon_hang_lien_ket}
    wait element and input text    ${input_chon_hang_lien_ket}    ${ten_san_pham_kv}
    wait until page finish loading
    press keys    ${input_chon_hang_lien_ket}    ENTER
    wait until page finish loading

Tạo đơn đặt hàng trên sàn shopee
     [Arguments]    ${input_shop_shopee}     ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}
#    ${get_ma_dh_shopee}    ${item_id}    Create order Shopee     ${input_shop_shopee}  ${list_product_num}
    ${info}    create order Shopee     ${input_shop_shopee}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}
    ${get_ma_dh_shopee}    get from dictionary    ${info}     ma_dh_shopee
    ${item_id}             get from dictionary    ${info}     item_id
    ${ten_kh}             get from dictionary    ${info}     ten_kh
    ${ma_dh_kv}   Catenate    DHSPE_${get_ma_dh_shopee}
    ${ma_kh}      Catenate    KHSPE${get_ma_dh_shopee} - ${ten_kh}
    set test variable   ${ma_dh}        ${get_ma_dh_shopee}
    set test variable   ${ma_dh_kv}     ${ma_dh_kv}
    set test variable   ${get_item_id}  ${item_id}
    set test variable   ${ma_kh}        ${ma_kh}

Check kết quả Tạo đơn đặt hàng trên sàn shopee với sản phẩm chưa có liên kết với hàng của KV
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
        sleep    10
        run keyword if    '${i}'=='3'   failure occurred
    END

Đồng bộ đơn hàng qua danh sách đặt hàng lỗi
    [Arguments]    ${ma_dh_kv}
    Wait Element And Click    ${button_kvopenSyncSalesChannel}
    Wait Element And Input Text    ${text_box_tim_kiem_theo_ma_dat_hang}    ${ma_dh_kv}
    press keys    ${text_box_tim_kiem_theo_ma_dat_hang}    ENTER
    wait until page finish loading
    wait element and click    ${button_dong_bo_lai}
    wait until page finish loading
    run keyword and ignore error    click element   ${button_close_oder_errors}

Xoá liên kết hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}
    Đi đến 'Thiết lập cửa hàng'
    xoá hàng hoá liên kết trên sàn và KV    Shopee    ${shopee_shop}    ${ten_san_pham_tren_san}

