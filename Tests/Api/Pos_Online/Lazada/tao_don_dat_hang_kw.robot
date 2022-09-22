*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/da_xu_ly.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/dang_giao.robot
Resource           ../../../../Web/Pos_Online/Ban_hang_online/ban_hang_online.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/quan_ly_nguoi_dung.robot
Resource           ../../../../Api/Pos_Online/api_lazada.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/api_access.robot
Library            DateTime

*** Keywords ***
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

Kiểm tra sản phẩm được xác nhận đơn nằm trong tab đã xử lý
    [Arguments]

Tạo đơn hàng lazada và chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${shop_id}       ${order_status}
    ${check}    run keyword and return status    wait until keyword succeeds    ${retry}x       ${retry_interval}       Tạo đơn đặt hàng sàn lazada trên KV pos     ${shop_id}      ${order_status}
    run keyword if    '${check}'=='Fasle'       Fail    Không tạo đơn hàng thành công

Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}    Lấy tất cả đơn hàng sẵn sàng giao trong DS Đã xử lý
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng trong DS Chưa xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Chưa xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Chưa xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}      Lấy tất cả đơn hàng trong DS Chưa xử lý
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng không ở trong DS Chưa xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không ở trong DS Chưa xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng không ở trong DS Chưa xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}      Lấy tất cả đơn hàng trong DS Chưa xử lý
    should not contain    ${response.text}      ${order_sn}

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