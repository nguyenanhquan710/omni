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

Suite Setup        Get BearerToken as suite variable    admin

*** Test Cases ***
[Lazada] Tạo đơn hàng trạng thái repacked về màn hình Chưa xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái "pending"/"repacked"     EXPECT: Đơn hàng đồng bộ về trong DS " chưa xử lý "
    [Tags]    KOL-3843      dev    pos-api    smoke
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       repacked
    Kiểm tra đơn hàng trong DS Chưa xử lý                       ${order_id}

[Lazada] Tạo đơn hàng Đã xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái packed/ready_to_ship     EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý "
    [Tags]      KOL-3846    dev    pos-api    smoke
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       ready_to_ship
    Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý        ${order_id}

*** Keywords ***
Tạo đơn đặt hàng sàn lazada trên KV pos
    [Arguments]    ${shop_id}      ${order_status}
    ${info}     Tạo đơn hàng sàn Lazada Pos Online      ${shop_id}      ${order_status}
    ${order_id}     get from dictionary    ${info}     ma_dh_lazada
    set test variable    ${order_id}       ${order_id}
    log to console       ${order_id}

Tạo đơn hàng lazada và chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${shop_id}       ${order_status}
    ${check}    run keyword and return status    wait until keyword succeeds    ${retry}x       ${retry_interval}       Tạo đơn đặt hàng sàn lazada trên KV pos     ${shop_id}      ${order_status}
    run keyword if    '${check}'=='Fasle'       Fail    Không tạo đơn hàng thành công

Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}     Lấy tất cả đơn hàng sẵn sàng giao trong DS Đã xử lý
    should contain    ${response.text}      ${order_sn}

Kiểm tra đơn hàng trong DS Chưa xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Chưa xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng trong DS Chưa xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}      Lấy tất cả đơn hàng trong DS Chưa xử lý
    should contain    ${response.text}      ${order_sn}
