*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/ban_hang_online.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/da_xu_ly.robot
Resource           ../../../../Api/Pos_Online/api_shopee.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/api_shopee.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
${ten_sp_tren_san_c1}           SP test don POS OL chua xu ly
@{SKU_sp_tren_san_c1}           POL014sg3gj23
@{list_so_luong_sp_c1}          1
@{list_gia_san_pham}            50000
@{list_ten_sp_tren_san}         Balo cho bé     Muối sấy Ngọc Yến           Nắp cốc silicon
@{list_SKU_sp_tren_san}         BALO            MSNY1                       SP003035
@{list_so_luong_sp_tren_san}    2               3                           4
@{list_gia_sp_tren_san}         10000           100000                      150000
${shopee_shop_chi_nhanh_A}      Platform SANDBOX 3218 156a2bd931afe97f20ba
${ten_sp_chi_nhanh_A}           Áo Phông TK
@{SKU_sp_chi_nhanh_A}           SP000044
#############               shopee10004l1
*** Test Cases ***
[Shopee] Tạo đơn hàng Chưa xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái " READY_TO_SHIP "  (Chưa có tracking_no )   Chuyển trạng thái "SHIPPED" -> Chuyển trạng thái sang COMPLETE ->
     ...      EXPECT: Đơn hàng về đúng trạng thái
    [Tags]      KOL-3857     dev    pos-api    smoke
    Tạo biến hàng hóa sàn và KV                                     shopee10004l1
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos                   ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}    READY_TO_SHIP
    Lấy thông tin đơn hàng                                    ${order_sn}         ${shopee_api_shop_id}
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'                     ${order_sn}
    Kiểm tra thông tin đặt hàng                                 ${order_sn}
#    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
#    Cập nhật trạng thái đơn hàng                              ${order_sn}    COMPLETED
#    Tạo thông tin giao hàng shopee logistics                  ${order_sn}    LOGISTICS_DELIVERY_DONE
#    Post Webhook trạng thái đơn                               ${shopee_shop}     ${order_sn}     COMPLETED
#    Post Webhook trạng thái đơn                               ${shopee_shop}     ${order_sn}     COMPLETED

[Shopee] Tạo đơn hàng Đã xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái " READ_TO_SHIP "  + có tracking_no     EXPECT: Đơn hàng  0001MH  đồmh bộ về trong DS " đã xử lý "
    [Tags]      KOL-3863        dev    pos-api    smoke
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Lấy thông tin đơn hàng                                    ${order_sn}         ${shopee_api_shop_id}
    Kiểm tra thông tin đơn hàng đã xử lý

[Shopee] Test đơn hàng có trạng thái SHIPPED
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "SHIPPED" -> Đơn hàng vào tab Đang giao
    [Tags]    KOL-3874      dev    pos-api    smoke
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}         SHIPPED
    Lấy thông tin đơn hàng                                    ${order_sn}         ${shopee_api_shop_id}
    Kiểm tra trạng thái đơn hàng                              SHIPPED

[Shopee] Kiểm tra đơn hàng có trạng thái COMPLETE + LOGISTIC DELIVERY DONE
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "SHIPPED" -> Chuyển trạng thái sang COMPLETE -> Đơn hàng ra khỏi tab Đang giao
    [Tags]    KOL-3875      dev    pos-api    smoke
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Cập nhật trạng thái đơn hàng                              ${order_sn}    COMPLETED
    Tạo thông tin giao hàng shopee logistics                  ${order_sn}    LOGISTICS_DELIVERY_DONE
    Post Webhook trạng thái đơn                               ${shopee_shop}     ${order_sn}     COMPLETED
    Kiểm tra đơn hàng trong DS Đã giao                        ${order_sn}

[Shopee] Kiểm tra đơn hàng có trạng thái CANCELED + LOGISTIC DELIVERY FAILD
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "SHIPPED" -> Chuyển trạng thái sang CANCELED -> Đơn hàng ra khỏi tab Đang giao
    [Tags]    KOL-3876      dev    pos-api    smoke
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Cập nhật trạng thái đơn hàng                              ${order_sn}    IN_CANCEL
    Tạo thông tin giao hàng shopee logistics                  ${order_sn}    LOGISTICS_DELIVERY_FAILED
    Kiểm tra đơn hàng trong DS Đơn hủy                        ${order_sn}

[Shopee] Test đơn hàng có trạng thái TO_CONFIRM
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "TO_CONFIRM" -> Đơn hàng vào tab Đang giao
    [Tags]    KOL-3890      dev    pos-api    smoke
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    TO_CONFIRM_RECEIVE
    Kiểm tra đơn hàng trong DS Đang giao                      ${order_sn}

hdhdjkffk
    Kiểm tra thông tin đặt hàng    KOL1662708011395
#      ${i}    get retailerid


*** Keywords ***
Kiểm tra thông tin đặt hàng
    [Arguments]     ${order_sn}    @{check_msg}
    ${resp}    Tìm đơn đặt hàng tại tab đã xử lý    ${order_sn}
    should contains        ${resp.text}     @{check_msg}
#    log     ${resp.json()['orders'][0]['BuyerUsername']}
    should be equal as strings     ${resp.json()['orders'][0]['BuyerUsername']}      ${ten_kh}
    should be equal as strings     ${resp.json()['orders'][0]['BuyerUsername']}      ${ten_kh}

Kiểm tra đơn hàng trong DS đã xử lý
    [Arguments]     ${order_sn}
    wait until keyword succeeds     3x   2s   Tìm đơn đặt hàng tại tab đã xử lý    ${order_sn}

Tạo list biến đầu vào cho đơn hàng
    [Documentation]     Key này sẽ tạo cho ta 1 list gồm các giá trị truyền vào: ví dụ list1 = {1, 4, 8, d, f} để tạo biến cho toàn TC
    [Arguments]     ${ten_list}    @{gia_tri}
    ${list1}     create list     @{gia_tri}
    set test variable    ${${ten_list}}     ${list1}

Tạo biến hàng hóa sàn và KV
    [Arguments]     ${sku_hh_san}       ${ten_bien_sku}=sku_hh_san    ${ten_sp_san}=ten_hh_san
    set test variable     ${${ten_bien_sku}}    ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${sku_hh_san}
    ${ten_hh_san}    get value from json     ${resp.json()}     $.Data..ItemName
    set test variable     ${${ten_sp_san}}     ${ten_hh_san}[0]

Tạo đơn đặt hàng sàn shopee trên KV pos
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online      ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    tracking_No=${EMPTY}
    ${order_sn}     get from dictionary                 ${info}     ma_dh_shopee
    set test variable                                   ${order_sn}         ${order_sn}
    log to console      ${order_sn}

Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online      ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    123456
    ${order_sn}     get from dictionary                 ${info}     ma_dh_shopee
    set test variable                                   ${order_sn}         ${order_sn}
    ${get_ma_dh_shopee}     get from dictionary    ${info}     ma_dh_shopee
    ${item_id}              get from dictionary    ${info}     item_id
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    set test variable   ${get_item_id}  ${item_id}
    set test variable   ${ten_kh}       ${ten_kh}
    set test variable   ${dien_thoai}   ${dien_thoai}
    set test variable   ${dia_chi}      ${dia_chi}
    set test variable   ${phuong_xa}    ${phuong_xa}
    log to console     Check mã đơn hàng ${order_sn}

Thay đổi trạng thái đơn hàng trên sàn shopee
    [Arguments]    ${order_sn}      ${order_Status}     ${shopee_shop}
    Cập nhật trạng thái đơn hàng    ${order_sn}    ${order_Status}
    Post Webhook trạng thái đơn     ${shopee_shop}     ${order_sn}     ${order_Status}

Kiểm tra đơn hàng đã được hủy trên sàn
    [Arguments]    ${order_sn}
    Lấy chi tiết thông tin trạng thái đơn hàng      ${order_sn}
    should be equal                                 ${get_order_status}          CANCELLED

Lấy thông tin đơn hàng
    [Arguments]    ${order_sn}    ${shop_id}=${shopee_api_shop_id}
    ${response}     Lấy chi tiết thông tin trạng thái đơn hàng          ${order_sn}         ${shop_id}
    set test variable    ${response}    ${response}

Kiểm tra thông tin đơn hàng chưa xử lý
    should be equal as strings    ${response.json()['orders'][0]['order_status']}     READY_TO_SHIP
    should be empty    ${response.json()['orders'][0]['tracking_no']}

Kiểm tra thông tin đơn hàng đã xử lý
    should be equal as strings    ${response.json()['orders'][0]['order_status']}     READY_TO_SHIP
    should not be empty    ${response.json()['orders'][0]['tracking_no']}

Kiểm tra trạng thái đơn hàng
    [Arguments]    ${status}
    should be equal as strings    ${response.json()['orders'][0]['order_status']}     SHIPPED

Kiểm tra đơn hàng trong DS Đã giao
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Đã giao - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Đã giao - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đã giao
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng trong DS Đang giao
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Đang giao - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Đang giao - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đang giao
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng trong DS Đơn hủy
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Đơn hủy - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Đơn hủy - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng trong DS Đơn hủy
    should contain    ${response.text}      ${order_sn}