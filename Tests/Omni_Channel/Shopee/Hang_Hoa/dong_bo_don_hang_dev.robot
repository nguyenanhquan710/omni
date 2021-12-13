*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource           ../../../../Api/api_hanghoa.robot
Resource           ../../../../Api/api_shopee.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Api/api_access.robot
Resource           ../../../../Api/api_mhbh_dathang.robot
Resource           ../../../../Common/Lib/common_keywords.robot
Suite Setup           Get BearerToken as suite variable    admin
#Suite Teardown        Close all browsers

*** Variables ***
@{list_ten_san_pham_tren_san}                       Muối sấy Ngọc Yến   Bánh đậu xanh
@{list_sku_san_pham}                                MSNY1   bbbbb
@{list_ma_hang_tren_kv}                             taoDonHangShopee147     TP142
@{list_ten_san_pham_tren_kv}                        auto create_oder_shopee_case1 son moi   Bộ Kem Chống Nắng Không Gây Nhờn Rít La
@{list_so_luong_san_pham}                           1  2
@{list_don_gia_san_pham}                            100000  150000
@{list_gia_ban_san_pham}                            100000  150000
@{list_giam_gia_san_pham}                           0  0
@{list_thanh_tien}                                  100000  300000
${giam_gia}                                         1000

${ten_san_pham_KV}                                  inventoryCase1 vở học sinh
&{list_prs_num}                                     TPC001=3
@{list_shopee}                                      SHIPPED   TO_CONFIRM_RECEIVE     CANCELLED

${ten_san_pham_tren_san_oder_erorr}                 new product
@{list_ma_SKU_sna_pham_tren_san_case_oder_error}    SPT002
@{list_so_luong_san_pham_case_oder_erorr}           2
@{list_gia_san_pham_case_oder_erorr}                100000
${ten_san_pham_KV_case_invoice}                     Auto oder erorr case nước hoa

*** Test Cases ***
Tạo đơn đặt hàng cho hàng hóa thường
    [Tags]    SPE01     song_chet_dev
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_ten_san_pham_tren_san}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}   ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_ban_san_pham}    ${giam_gia}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Tìm kiếm đơn hàng theo mã phiếu đặt                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng trên Kiotviet
    [Teardown]    run keywords    Delete order frm Order code       ${ma_dh_kv}    AND    close all browsers

Tạo đơn đặt hàng cho hàng hóa thường
    [Tags]    SPE03
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_ten_san_pham_tren_san}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}   ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_ban_san_pham}    ${giam_gia}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Update order status cancelled Shopee thr API                    ${shopee_shop}   ${ma_dh}    CANCELLED  LOGISTICS_READY
    Chờ đến khi đơn hàng thay đổi trạng thái                        ${ma_dh_kv}      2
    Đi đến trang 'đặt hàng'
    Tìm kiếm đơn hàng theo mã phiếu đặt                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng trên Kiotviet                       Đã hủy
    [Teardown]    run keywords    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

Tạo hóa đơn cho hàng hóa thường
    [Tags]    SPE04
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_ten_san_pham_tren_san}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}   ${list_sku_san_pham}   ${list_so_luong_san_pham}    ${list_gia_ban_san_pham}    ${giam_gia}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}    READY_TO_SHIP  LOGISTICS_REQUEST_CREATED
    Chờ đến khi đơn hàng thay đổi trạng thái                        ${ma_dh_kv}      3
    Đi đến trang 'hoá đơn'
    Tìm kiếm hóa đơn theo mã hóa đơn                                ${ma_hd}
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý
    [Teardown]    run keywords    Delete order frm Order code       ${ma_dh_kv}    AND    close all browsers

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
    [Teardown]    run keywords    Xoá liên kết hàng hoá    ${ten_san_pham_tren_san_oder_erorr}    AND    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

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

Thay đổi trạng thái hóa đơn
    [Arguments]     ${shopee_shop}  ${input_ma_dh}  ${input_order_status}  ${logistics_status}
    Update order status cancelled Shopee thr API          ${shopee_shop}   ${input_ma_dh}    ${input_order_status}  ${logistics_status}

Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${list_san_pham_san}    ${list_san_pham_kv}
    ${length}     Get Length    ${list_san_pham_san}
    FOR    ${index}      IN RANGE    ${length}
        ${text}    Tìm kiếm hàng hoá trên sàn TMDT     Shopee     ${shopee_shop}    ${list_san_pham_san[${index}]}
        ${check}    run keyword and return status    should contain     ${text}    ${list_san_pham_kv[${index}]}
        run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${list_san_pham_san[${index}]}     ${list_san_pham_kv[${index}]}
        Đóng menu danh sách hàng liên kết
    END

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

Chờ đến khi đơn hàng thay đổi trạng thái
    [Arguments]    ${ma_dh_kv}     ${trang_thai}=4
    Wait Until Keyword Succeeds    10x    30s    Assert values by status    ${ma_dh_kv}     ${trang_thai}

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
    ${tong_so_luong}    evaluate    0
    ${tong_tien_hang}   evaluate    0
    ${length}   get length    ${list_so_luong_san_pham}
    FOR    ${index}    IN RANGE    ${length}
        ${tong_so_luong}    evaluate    ${tong_so_luong}+${list_so_luong_san_pham[${index}]}
        ${tong_tien_hang}   evaluate    ${tong_tien_hang}+${list_gia_ban_san_pham[${index}]}*${list_so_luong_san_pham[${index}]}
    END
    ${tong_cong}        evaluate    ${tong_tien_hang}-${giam_gia}
    Kiểm tra giá trị mã đặt hàng                    ${ma_dh_kv}
    Kiểm tra giá trị tên khách hàng                 ${ma_kh}
    Kiểm tra trạng thái đơn hàng                    ${trang_thai}
    Kiểm tra giá trị người nhận                     ${ten_kh}
    Kiểm tra giá trị điện thoại                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ                        ${dia_chi}
    Kiểm tra giá trị khu vực                        ${dia_chi}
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
    Kiểm tra giảm giá của đơn hàng                  ${giam_gia}
    Kiểm tra tổng giá của đơn hàng                  ${tong_cong}
    Kiểm tra số tiền khách đã trả của đơn hàng      0

Kiểm tra thông tin hóa đơn trên Kiotviet
    [Arguments]    ${trang_thai}=Phiếu tạm
    ${tong_so_luong}    evaluate    0
    ${tong_tien_hang}   evaluate    0
    ${length}   get length    ${list_so_luong_san_pham}
    FOR    ${index}    IN RANGE    ${length}
        ${tong_so_luong}    evaluate    ${tong_so_luong}+${list_so_luong_san_pham[${index}]}
        ${tong_tien_hang}   evaluate    ${tong_tien_hang}+${list_gia_ban_san_pham[${index}]}*${list_so_luong_san_pham[${index}]}
    END
    ${tong_cong}        evaluate    ${tong_tien_hang}-${giam_gia}
    Kiểm tra giá trị mã đặt hàng trên hóa đơn                    ${ma_dh_kv}
    Kiểm tra giá trị tên khách hàng trên hóa đơn                 ${ma_kh}
    Kiểm tra trạng thái đơn hàng trên hóa đơn                    ${trang_thai}
    Kiểm tra giá trị người nhận trên hóa đơn                     ${ten_kh}
    Kiểm tra giá trị điện thoại trên hóa đơn                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ trên hóa đơn                        ${dia_chi}
    Kiểm tra giá trị khu vực trên hóa đơn                        ${dia_chi}
    Kiểm tra giá trị phường xã trên hóa đơn                      ${phuong_xa}
    Kiểm tra danh sách hàng hóa trong đơn hàng trên hóa đơn
    ...     ${list_ma_hang_tren_kv}
    ...     ${list_ten_san_pham_tren_kv}
    ...     ${list_so_luong_san_pham}
    ...     ${list_don_gia_san_pham}
    ...     ${list_giam_gia_san_pham}
    ...     ${list_gia_ban_san_pham}
    ...     ${list_thanh_tien}
    Kiểm tra tổng số lượng của đơn hàng trên hóa đơn             ${tong_so_luong}
    Kiểm tra tổng tiền hàng của đơn hàng trên hóa đơn            ${tong_tien_hang}
    Kiểm tra giảm giá của đơn hàng trên hóa đơn                  ${giam_gia}
    Kiểm tra tổng giá của đơn hàng trên hóa đơn                  ${tong_cong}
    Kiểm tra số tiền khách đã trả của đơn hàng trên hóa đơn      0

Liên kết tay sản phẩm trên sàn với sản phẩm KV
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_kv}
    Wait Element And Click    ${textbox_chon_hang_lien_ket}
    wait element and input text    ${input_chon_hang_lien_ket}    ${ten_san_pham_kv}
    wait until page finish loading
    press keys    ${input_chon_hang_lien_ket}    ENTER
    wait until page finish loading

Tạo đơn đặt hàng trên sàn shopee
    [Arguments]    ${input_shop_shopee}     ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     ${giam_gia}
    ${info}    create order Shopee     ${input_shop_shopee}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}
    ${get_ma_dh_shopee}     get from dictionary    ${info}     ma_dh_shopee
    ${item_id}              get from dictionary    ${info}     item_id
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${ma_dh_kv}   catenate    DHSPE_${get_ma_dh_shopee}
    ${ma_kh}      catenate    KHSPE${get_ma_dh_shopee} - ${ten_kh}
    ${ma_hd}      catenate    HDSPE_${get_ma_dh_shopee}
    set test variable   ${ma_dh}        ${get_ma_dh_shopee}
    set test variable   ${ma_dh_kv}     ${ma_dh_kv}
    set test variable   ${ma_hd}        ${ma_hd}
    set test variable   ${get_item_id}  ${item_id}
    set test variable   ${ma_kh}        ${ma_kh}
    set test variable   ${ten_kh}       ${ten_kh}
    set test variable   ${dien_thoai}   ${dien_thoai}
    set test variable   ${dia_chi}      ${dia_chi}
    set test variable   ${phuong_xa}    ${phuong_xa}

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

