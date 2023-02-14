*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/da_xu_ly.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/dang_giao.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/ban_hang_online.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/quan_ly_nguoi_dung.robot
Resource           ../../../../Api/Pos_Online/api_lazada.robot
Resource           ../../../../Api/Pos_Online/api_thong_bao.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/api_access.robot
Library            DateTime

*** Keywords ***
Tạo đơn trả hàng hoàn tiền > 2
    [Arguments]    ${so_luong_don}
    FOR    ${i}    IN RANGE    ${so_luong_don}
        Tạo đơn đặt hàng sàn lazada trên KV pos                         ${lazada_api_shop_id}       repacked
        ${reverse_order_id}      Tạo đơn hàng trả hàng hoàn tiền                                 ${lazada_api_shop_id}       ${order_id}     REQUEST_INITIATE
        set test variable      ${reverse_order_id_${i}}      ${reverse_order_id}
    END

Kiểm tra số lượng thông báo trước và sau khi đọc thông báo
    [Arguments]     ${list_msg_before}    ${list_msg_affter}
    ${lg}    get length    ${list_msg_before}
    FOR    ${i}    IN RANGE    1    ${lg}
        ${check}     evaluate     ${list_msg_before}[${i}]-${list_msg_affter}[${i}]
        should be equal as strings    ${check}     1
    END

Kiểm tra số lượng thông báo trước và sau khi tạo đơn
    [Arguments]     ${list_msg_before}    ${list_msg_affter}
    ${lg}    get length    ${list_msg_before}
    FOR    ${i}    IN RANGE    ${lg}
        ${check}     evaluate     ${list_msg_affter}[${i}]-${list_msg_before}[${i}]
        should not be equal as strings    ${check}     0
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

Tạo đơn đặt hàng sàn lazada trên KV pos
    [Arguments]    ${shop_id}      ${order_status}
    ${info}     ${resp}     Tạo đơn hàng sàn Lazada Pos Online      ${shop_id}      ${order_status}
    ${order_id}     get from dictionary    ${info}     ma_dh_lazada
    ${order_item_id_1}     get value from json    ${resp.json()}      $..order_items[0].order_item_id
    ${order_item_id_2}     get value from json    ${resp.json()}      $..order_items[1].order_item_id
    set test variable    ${order_id}       ${order_id}
    @{list_order_item_id}       create list       ${order_item_id_1}[0]       ${order_item_id_2}[0]
    set test variable    @{list_order_item_id}    @{list_order_item_id}
    log to console       ${order_id}

Tạo đơn đặt hàng sàn lazada trên KV pos với 2 sản phẩm khác nhau
    [Arguments]    ${shop_id}      ${order_status}
    ${info}     ${resp}     Tạo đơn hàng sàn Lazada Pos Online với 2 sản phẩm khác nhau      ${shop_id}      ${order_status}
    ${order_id}     get from dictionary    ${info}     ma_dh_lazada
    ${order_item_id_1}     get value from json    ${resp.json()}      $..order_items[0].order_item_id
    ${order_item_id_2}     get value from json    ${resp.json()}      $..order_items[1].order_item_id
    set test variable    ${order_id}       ${order_id}
    @{list_order_item_id}       create list       ${order_item_id_1}[0]       ${order_item_id_2}[0]
    set test variable    @{list_order_item_id}    @{list_order_item_id}
    log to console       ${order_id}

Tạo đơn đặt hàng yêu cầu hủy sàn lazada trên KV pos
    [Arguments]    ${shop_id}      ${order_status}      ${cancel_status}
    ${info}     ${resp}     Tạo đơn hàng yêu cầu hủy sàn Lazada Pos Online      ${shop_id}      ${order_status}     ${cancel_status}
    ${order_id}     get from dictionary    ${info}     ma_dh_lazada
    ${order_item_id_1}     get value from json    ${resp.json()}      $..order_items[0].order_item_id
    ${order_item_id_2}     get value from json    ${resp.json()}      $..order_items[1].order_item_id
    set test variable    ${order_id}       ${order_id}
    @{list_order_item_id}       create list       ${order_item_id_1}[0]       ${order_item_id_2}[0]
    set test variable    @{list_order_item_id}    @{list_order_item_id}
    log to console       ${order_id}

Tạo đơn hàng lazada và chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${shop_id}       ${order_status}
    ${check}    run keyword and return status    wait until keyword succeeds    ${retry}x       ${retry_interval}       Tạo đơn đặt hàng sàn lazada trên KV pos     ${shop_id}      ${order_status}
    run keyword if    '${check}'=='Fasle'       Fail    Không tạo đơn hàng thành công

Tạo thông tin vận chuyển và kiểm tra nội dung thông tin vận chuyển đơn lazada
    [Arguments]    ${shop_id}       ${order_id}        ${detail_type}       ${trang_thai}
    ${resp1}    Tạo thông tin vận chuyển qua API       ${lazada_api_shop_id}       ${order_id}        ${detail_type}
    ${title}    get value from json    ${resp1.json()}        $..title
    should contain         ${title}[0]        ${trang_thai}

Kiểm tra trạng thái đơn hàng trong DS Đơn hủy
    [Arguments]    ${order_id}      ${status}
    Get trạng thái đơn hàng theo mã đơn hàng trong DS Đơn hủy       ${order_id}
    should contain        ${cancel_Status}      ${status}

Đặt tên đơn hàng mã đơn hàng
    [Arguments]    ${order_sn}    ${ten_dh}=order_sn
    set test variable   ${${ten_dh}}      ${order_sn}