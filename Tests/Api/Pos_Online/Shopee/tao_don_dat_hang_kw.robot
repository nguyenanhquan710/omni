*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/Pos_Online/api_shopee.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/Pos_Online/api_thong_bao.robot
Resource           ../../../../Api/api_lich_su_thao_tac.robot
Library            DateTime

*** Variables ***
${ten_sp_tren_san_c1}           SP test don POS OL chua xu ly
@{SKU_sp_tren_san_c1}           shopee10004l1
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
*** Keywords ***
Kiểm tra Lịch sử đồng bộ
    [Arguments]      @{noi_dung}
    ${res}     Lấy nội dung Lịch sử thao tác trang 1 qua API     2
    should contains    ${res.text}    @{noi_dung}

Kiểm tra nội dung đồng bộ trên lịch sử thao tác
    [Arguments]    @{noi_dung}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra Lịch sử đồng bộ      @{noi_dung}

Tạo đơn đặt hàng Hỏa tốc
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn hàng Hỏa tốc sàn Shopee Pos Online     ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${order_sn}     get from dictionary                 ${info}     ma_dh_shopee
    set test variable                                   ${order_sn}         ${order_sn}
    log to console      ${order_sn}

Kiểm tra số lượng thông báo trước và sau
    [Arguments]     ${list_msg_before}    ${list_msg_affter}
    ${lg}    get length    ${list_msg_before}
    FOR    ${i}    IN RANGE    ${lg}
        ${check}     evaluate      ${list_msg_affter}[${i}]-${list_msg_before}[${i}]
        should be equal as strings    ${check}     1
    END

Lấy số lượng thông báo
    [Arguments]      ${list_msg_name}
    ${list1}     create list
    set test variable    ${${list_msg_name}}      ${list1}
    ${resp}    Lấy danh sách thông báo     limit=10
    ${total}     get regexp matches     ${resp.text}      total..(\\d+)     1
    ${unseen}     get regexp matches    ${resp.text}     unseen..(\\d+)     1
    ${unread}     get regexp matches    ${resp.text}     unread..(\\d+)     1
    append to list       ${${list_msg_name}}     ${total}[0]     ${unseen}[0]    ${unread}[0]
    log    ${${list_msg_name}}

Lấy ID thông báo
    [Arguments]    ${return_id}
    ${id_thong_bao}    Lấy ID thông báo theo mã Return ID    ${return_id}
    set test variable    ${id_thong_bao}     ${id_thong_bao}

Kiểm tra thông báo trả hàng hoàn tiền
    [Arguments]    ${return_id}     @{check_msg}
    ${retry_1}    evaluate     ${retry}-1
    FOR    ${i}    IN RANGE     ${retry}
        ${resp}    Lấy danh sách thông báo     limit=25
        ${check}    run keyword and return status     should contain     ${resp.text}     "ReturnId":${return_id}
        exit for loop if     ${check}
        run keyword if    '${check}'=='False'     sleep     ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL    không có thông báo trả hàng hoàn tiền cho đơn ${return_id}
    END
    should contain regexp matches in string     ${resp.text}    @{check_msg}

Kiểm tra đơn hàng không trong DS chưa in phiếu giao
    [Arguments]    ${order_sn}    # order_print_status=2 là tab chưa in phiếu giao
    ${check}    run keyword and return status    Tìm đơn đặt hàng theo tab    ${order_sn}    processed    order_print_status=1
    should be equal as strings     ${check}    False

Kiểm tra trạng thái đơn trả hàng hoàn tiền
    [Arguments]     ${returnsn}     ${expect_status}     #ACCEPTED
    ${res}    Lấy danh sách đơn hàng hoàn trả
    ${returns_stt}    get value from json     ${res.json()}     $..returns[?(@.returnsn==${returnsn})].status
    should be equal as strings     ${returns_stt}[0]       ${expect_status}

Tạo đơn trả hàng hoàn tiền sàn shopee
    [Arguments]     ${SKU_sp_tren_san}     ${list_so_luong_sp}   ${list_gia_san_pham}    ${return_stt}=REQUESTED
    ${order_sn}    Tạo đơn hàng return sàn Shopee Pos Online    ${shopee_shop}       ${SKU_sp_tren_san}     ${list_so_luong_sp}   ${list_gia_san_pham}    REQUESTED
    ${res}    Lấy danh sách đơn hàng hoàn trả
    should contain      ${res.text}    ${order_sn}
    set test variable      ${returnsn}     ${res.json()['returns'][0]['returnsn']}
    log to console    Đơn trả hàng ${returnsn}
    set test variable      ${order_sn}     ${order_sn}

Tạo đơn trả hàng hoàn tiền sàn shopee > 2
    [Arguments]     ${so_luong_don}    ${SKU_sp_tren_san}     ${list_so_luong_sp}   ${list_gia_san_pham}    #${return_stt}=REQUESTED
    ${list_order_sn}       Tạo > 2 đơn trả hàng hoàn tiền      ${so_luong_don}    ${shopee_shop}       ${SKU_sp_tren_san}     ${list_so_luong_sp}   ${list_gia_san_pham}    REQUESTED    tracking_No=532
    ${res}    Lấy danh sách đơn hàng hoàn trả
    FOR    ${i}    IN RANGE     ${so_luong_don}
        should contain      ${res.text}    ${list_order_sn}[${i}]
        ${returnsn}    get value from json      ${res.json()}       $..returns[?(@.ordersn=='${list_order_sn}[${i}]')].returnsn
        set test variable      ${returnsn_${i}}     ${returnsn}[0]
        log to console    Đơn trả hàng ${returnsn}
        set test variable      ${order_sn_${i}}     ${list_order_sn}[${i}]
    END

Kiểm tra số lượng đơn chưa xử lý và đã xử lý
    [Arguments]     ${don_chua_xu_ly}    ${don_da_xu_ly}    ${so_luong}
    ${don_chua_xu_ly}    evaluate     ${don_chua_xu_ly}-${so_luong}
    ${don_da_xu_ly}    evaluate     ${don_da_xu_ly}+${so_luong}
    ${resp}    Lấy thông tin todo-work tại màn hình Tổng quan
    should contains     ${resp.text}     "resolved":"${don_da_xu_ly}"    "unresolved":"${don_chua_xu_ly}"

Lấy thông tin đơn tại màn hình Tổng quan
    ${resp}    Lấy thông tin todo-work tại màn hình Tổng quan
    ${da_xu_ly}    get value from json    ${resp.json()}    $..data.resolved
    ${chua_xu_ly}    get value from json    ${resp.json()}    $..data.unresolved       # đơn hủy    $..data.cancellation     #    $..data.returnRequests = trả hàng hoàn tiền
    set test variable     ${don_da_xu_ly}       ${da_xu_ly}[0]
    set test variable     ${don_chua_xu_ly}     ${chua_xu_ly}[0]

Đặt tên đơn hàng mã đơn hàng
    [Arguments]    ${order_sn}    ${ten_dh}=order_sn
    set test variable   ${${ten_dh}}      ${order_sn}

Kiểm tra thông tin đặt hàng
    [Arguments]     ${order_sn}    ${tab_name}      @{check_msg}
    ${resp}    Tìm đơn đặt hàng theo tab           ${order_sn}    ${tab_name}
    should contains        ${resp.text}     @{check_msg}
#    log     ${resp.json()['orders'][0]['BuyerUsername']}
    should be equal as strings     ${resp.json()['orders'][0]['BuyerUsername']}                 ${ten_kh}
    should be equal as strings     ${resp.json()['orders'][0]['BuyerPhoneNumber']}              ${dien_thoai}
    should be equal as strings     ${resp.json()['orders'][0]['Items'][0]['item_sku']}          ${list_sku_san_pham}[0]
    should be equal as strings     ${resp.json()['orders'][0]['Items'][0]['item_name']}         ${ten_hh_san}
    should be equal as strings     ${resp.json()['orders'][0]['Items'][0]['variation_original_price']}         ${list_gia_san_pham}[0]

Kiểm tra đơn hàng trong DS đã xử lý
    [Arguments]     ${order_sn}
    wait until keyword succeeds     ${retry}x    ${retry_interval}   Tìm đơn đặt hàng theo tab       ${order_sn}        processed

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