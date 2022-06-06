*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/da_xu_ly.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/dang_giao.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/don_huy.robot
Resource           ../../../../Api/Pos_Online/api_tiki.robot
Resource           ../../../../Api/Pos_Online/api_shopee.robot
Resource           ../../../../Api/api_tiki.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/quan_ly_nguoi_dung.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
@{ten_sp_tren_san_tiki}             SP test don POS OL TIKI chua xu ly
@{SKU_sp_tren_san_tiki}             TIKI001
@{so_luong_sp_tiki}                 1
@{gia_san_pham}                     50000
@{list_ten_sp_tren_san_tiki}        Balo cho bé     Muối sấy Ngọc Yến           Nắp cốc silicon
@{List_SKU_sp_tren_san_tiki}        TIKI001     TIKI002      TIKI003
@{list_so_luong_sp_tiki}            1           2            3
@{list_gia_san_pham}                50000       30000        20000

*** Test Cases ***
[Tiki] Kiểm tra thông tin chi tiết đơn hàng
    [Documentation]    Tạo Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing "
    ...                EXPECT: Kiểm tra cột tổng đơn hàng : Hiển thị sô tiền = 100k (= grand_total truyền vào) , phương thức thanh toán = Thanh toán tiền mặt khi nhận hàng
    ...                số lương hàng hóa trong đơn = x1, ngày đặt hàng hiển thị đúng với thời gian đặt hàng trên sàn.
    [Tags]             KOL-6848      dev      pos-api    smoke     tiki
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}   ${gia_san_pham}   ${so_luong_sp_tiki}   dropship   queueing
    Lấy thông tin đơn hàng pos online tiki              ${order_sn}
    Kiểm tra trạng thái đơn hàng                        queueing

[Tiki] Tạo đơn hàng Tiki trạng thái picking đồng bộ về tab đã xử lý
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = picking "
    ...                EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý " và trạng thái đơn chưa sẵn sàng giao
    [Tags]             KOL-7014       dev      pos-api    smoke      tiki
    Tạo đơn hàng tiki trên posonline                        ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}     ${so_luong_sp_tiki}      dropship       picking
    Lấy thông tin đơn hàng pos online tiki                  ${order_sn}
    Kiểm tra trạng thái đơn hàng                            picking
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý    ${order_sn}

[Tiki] Tạo đơn hàng Tiki trạng thái ready_to_ship đồng bộ về tab đã xử lý
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = ready_to_ship "
    ...                EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý " và trạng thái đơn đã sẵn sàng giao
    [Tags]             KOL-7073     dev      pos-api    smoke     tiki
    Tạo đơn hàng tiki trên posonline                        ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      dropship       ready_to_ship
    Lấy thông tin đơn hàng pos online tiki                  ${order_sn}
    Kiểm tra trạng thái đơn hàng                            ready_to_ship
    Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý    ${order_sn}

[Tiki] Tạo đơn hàng trạng thái delivered đồng bộ về tab đã giao Tiki
    [Documentation]   Tạo Đơn hàng mô hình seller_delivery trên sàn TIKI có trạng thái "Statuses = delivered  "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " Đã giao
    [Tags]            KOL-7143    dev    pos-api    smoke   tiki
    Tạo đơn hàng tiki trên posonline              ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      seller_delivery       delivered
    Lấy thông tin đơn hàng pos online tiki        ${order_sn}
    Kiểm tra trạng thái đơn hàng                  delivered
    Kiểm tra đơn hàng trong DS Đã giao            ${order_sn}

*** Keywords ***
Tạo đơn hàng tiki trên posonline
    [Arguments]    ${input_shop_tiki}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_dat_hang}      ${fulfillment_type}       ${order_Status}
    ${info}     Tạo đơn hàng Tiki qua API POS OL         ${input_shop_tiki}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}     ${gia_san_pham}
    ...    ${so_luong_dat_hang}       ${fulfillment_type}       ${order_Status}
    ${order_sn}      get from dictionary                 ${info}       ma_dh_tiki
    set test variable                                    ${order_sn}         ${order_sn}
    log to console      ${order_sn}

Tạo đơn hàng tiki và lấy danh sách mã đơn hàng
     [Arguments]     ${input_shop_tiki}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_dat_hang}      ${fulfillment_type}       ${order_Status}
     @{danh_sach_order_sn}      Create list
     FOR    ${i}    IN RANGE    2
     ${info}     Tạo đơn hàng Tiki qua API POS OL         ${input_shop_tiki}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}     ${gia_san_pham}
     ...    ${so_luong_dat_hang}       ${fulfillment_type}       ${order_Status}
     ${order_sn}      get from dictionary                 ${info}       ma_dh_tiki
     append to list     ${danh_sach_order_sn}       ${order_sn}
     END
     log to console      ${danh_sach_order_sn}
     [Return]            ${danh_sach_order_sn}

Lấy thông tin đơn hàng pos online tiki
    [Arguments]    ${order_sn}
    ${response}    Get thông tin đơn hàng Posonline Tiki qua API    ${tiki_shop}     ${order_sn}
    set test variable    ${response}    ${response}

Kiểm tra trạng thái đơn hàng
    [Arguments]    ${status}
    should be equal as strings    ${response.json()['status']}    ${status}

Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy đơn hàng chưa sẵn sàng giao trong DS Đã xử lý
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng sẵn sàng giao trong DS Đã xử lý
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng trong DS Đã giao
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Đã giao - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Đã giao - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đã giao
    should contain    ${response.text}      ${order_sn}