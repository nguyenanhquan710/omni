*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/Pos_Online/api_tiki.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
@{ten_sp_tren_san_tiki}             SP test don POS OL TIKI chua xu ly
@{SKU_sp_tren_san_tiki}             TIKI001
@{so_luong_sp_tiki}                 1
@{gia_san_pham}                     50000
@{list_ten_sp_tren_san_tiki}        Balo cho bé     Muối sấy Ngọc Yến           Nắp cốc silicon
@{List_SKU_sp_tren_san_tiki}        TIKI001     AUTOinventoryCaseTiki      TIKI003
@{list_so_luong_sp_tiki}            1           2            3
@{list_gia_san_pham}                50000       30000        20000

#Phương thức vận chuyển
${SUITE_DOCUMENTATION}              seller_delivery = Nhà bán vận hành
...                                 dropship = Giao từ nhà bán
...                                 tiki_delivery = Tiki giao hàng
...                                 cross_border = Giao từ nước ngoài
...                                 instant_delivery = Dịch vụ

*** Test Cases ***
[Tiki] Tạo đơn hàng dropship trên sàn tiki đồng bộ về tab Chưa xử lý
    [Documentation]     Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = queueing "
    ...                 EXPECT: Đơn hàng  đồng bộ về trong DS " chưa xử lý " và phương thức vận chuyển = Giao từ nhà bán
    [Tags]            	KOL-6812     dev    pos-api     tiki    system
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}     dropship      queueing
    Lấy thông tin đơn hàng pos online tiki              ${order_sn}
    Kiểm tra trạng thái đơn hàng                        queueing
    Kiểm tra phương thức vận chuyển                     dropship

[Tiki] Tạo đơn hàng seller_delivery trên sàn tiki đồng bộ về tab Chưa xử lý
    [Documentation]     Tạo Đơn hàng mô hình seller_delivery trên sàn TIKI có trạng thái "Statuses = queueing "
    ...                 EXPECT: Đơn hàng  đồng bộ về trong DS " chưa xử lý " và phương thức vận chuyển = Nhà bán vận hành
    [Tags]            	KOL-6844     dev    pos-api     tiki    system
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      seller_delivery      queueing
    Lấy thông tin đơn hàng pos online tiki              ${order_sn}
    Kiểm tra trạng thái đơn hàng                        queueing
    Kiểm tra phương thức vận chuyển                     seller_delivery

[Tiki] Tạo đơn hàng mô hình cross_border trên sàn tiki đồng bộ về tab Chưa xử lý
    [Documentation]     Tạo Đơn hàng mô hình cross_border trên sàn TIKI có trạng thái "Statuses = queueing "
    ...                 EXPECT: Đơn hàng  đồng bộ về trong DS " chưa xử lý "
    [Tags]            	KOL-6847    dev    pos-api     tiki    system
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}     ${so_luong_sp_tiki}     cross_border      queueing
    Lấy thông tin đơn hàng pos online tiki              ${order_sn}
    Kiểm tra trạng thái đơn hàng                        queueing
    Kiểm tra phương thức vận chuyển                     cross_border

[Tiki] Kiểm tra thông tin chi tiết đơn hàng
    [Documentation]    Tạo Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing "
    ...                EXPECT: Kiểm tra cột tổng đơn hàng : Hiển thị sô tiền = 100k (= grand_total truyền vào) , phương thức thanh toán = Thanh toán tiền mặt khi nhận hàng
    ...                số lương hàng hóa trong đơn = x1, ngày đặt hàng hiển thị đúng với thời gian đặt hàng trên sàn.
    [Tags]             KOL-6848    dev    pos-api    smoke    system  tiki
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}   ${gia_san_pham}   ${so_luong_sp_tiki}   dropship   queueing
    Lấy thông tin đơn hàng pos online tiki              ${order_sn}
    Kiểm tra trạng thái đơn hàng                        queueing
    Kiểm tra phương thức thanh toán                     cod
    Kiểm tra thông tin đơn hàng

[Tiki] Xác nhận còn hàng đơn dropship Tiki
    [Documentation]     Tạo Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing ". click "Xác nhận đơn" chọn còn hàng
    ...                 EXPECT: Xác nhận còn hàng thành công đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã xử lý"
    [Tags]           KOL-6875   dev   pos-api   tiki    system
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}   ${gia_san_pham}   ${so_luong_sp_tiki}   dropship   queueing


[Tiki] Tạo đơn hàng Tiki trạng thái picking đồng bộ về tab đã xử lý
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = picking "
    ...                EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý " và trạng thái đơn chưa sẵn sàng giao
    [Tags]             KOL-7014    dev      pos-api    smoke    system   tiki
    Tạo đơn hàng tiki trên posonline                         ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}     ${so_luong_sp_tiki}      dropship       picking
    Lấy thông tin đơn hàng pos online tiki                   ${order_sn}
    Kiểm tra trạng thái đơn hàng                             picking
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý   ${order_sn}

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
    set test variable                                    ${info}             ${info}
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

Kiểm tra phương thức vận chuyển
    [Arguments]    ${fulfillment_type}
    should be equal as strings    ${response.json()['fulfillment_type']}    ${fulfillment_type}

Kiểm tra phương thức thanh toán
    [Arguments]    ${payment_method}
    should be equal as strings    ${response.json()['payment']['method']}    ${payment_method}

Kiểm tra thông tin đơn hàng
    ${tong_gia_dh}      get from dictionary      ${info}       tong_gia_dh
    ${so_luong_item}    get from dictionary      ${info}       so_luong_item
    ${current_date}     get current date
    ${date}     Convert Date      ${current_date}         result_format=%Y-%m-%d
    should be equal as strings    ${response.json()['invoice']['grand_total']}    ${tong_gia_dh}
    should be equal as strings    ${response.json()['invoice']['grand_total']}    ${tong_gia_dh}
    should be equal               ${response.json()['invoice']['items_count']}    ${so_luong_item}
    should contain                ${response.json()['created_at']}                ${date}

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