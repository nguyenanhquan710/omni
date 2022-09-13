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
[Lazada] Tạo đơn hàng trạng thái pending về màn hình Chưa xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái "pending"/"repacked"     EXPECT: Đơn hàng đồng bộ về trong DS " chưa xử lý "
    [Tags]      KOL-3842    dev    pos-api    system
    Tạo đơn đặt hàng sàn lazada trên KV pos             ${lazada_api_shop_id}       pending
    Kiểm tra đơn hàng trong DS Chưa xử lý               ${order_id}

[Lazada] Tạo đơn hàng trạng thái repacked về màn hình Chưa xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái "pending"/"repacked"     EXPECT: Đơn hàng đồng bộ về trong DS " chưa xử lý "
    [Tags]    KOL-3843      dev    pos-api    system
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       repacked
    Kiểm tra đơn hàng trong DS Chưa xử lý                       ${order_id}

[Lazada] Thay đổi trạng thái đơn hàng bằng cách đổi trạng thái đơn hàng trên sàn
    [Documentation]    Đơn hàng trong DS 'chưa xử lý' -> chuẩn bị hàng trên sàn (đổi trạng thái đơn hàng) -> đơn hàng ra khỏi DS 'chưa xử lý'
    [Tags]    KOL-3844      dev    pos-api     system
    Tạo đơn đặt hàng sàn lazada trên KV pos          ${lazada_api_shop_id}       repacked
    Kiểm tra đơn hàng trong DS Chưa xử lý            ${order_id}
    Cập nhật trạng thái đơn hàng lazada              ${lazada_api_shop_id}     ${order_id}      packed
    Kiểm tra đơn hàng không ở trong DS Chưa xử lý    ${order_id}

[Lazada] Kiểm tra nút 'Chuẩn bị hàng'
    [Documentation]    Chuẩn bị hàng -> đơn hàng chuyển từ tab 'chưa xử lý' sang tab 'đã xử lý'
    [Tags]    KOL-3845      dev    pos-api      system     smoke
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       repacked
    Kiểm tra đơn hàng trong DS Chưa xử lý                       ${order_id}
    Xác nhận đơn lazada qua api                                 ${order_id}                 ${lazada_api_shop_id}
    Kiểm tra đơn hàng có trong DS Đã xử lý                      ${order_id}

[Lazada] Tạo đơn hàng Đã xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái packed/ready_to_ship     EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý "
    [Tags]      KOL-3846    dev    pos-api    system     smoke
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       ready_to_ship
    Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý        ${order_id}

#[Lazada]Tạo đơn hàng đang giao và Xem thông tin vận chuyển đơn LZD
#    [Tags]      KOL-8143    dev    pos-api    system
#    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       shipped
##    Kiểm tra đơn hàng trong DS Đang giao                        ${order_id}
#    Tạo thông tin vận chuyển qua API                            ${lazada_api_shop_id}       ${order_id}        ready_to


*** Keywords ***
Tạo đơn đặt hàng sàn lazada trên KV pos
    [Arguments]    ${shop_id}      ${order_status}
    ${info}     ${resp}     Tạo đơn hàng sàn Lazada Pos Online      ${shop_id}      ${order_status}
    ${order_id}     get from dictionary    ${info}     ma_dh_lazada
    ${order_item_id_1}     get value from json    ${resp.json()}      $..order_items[0].order_item_id
    ${order_item_id_2}     get value from json    ${resp.json()}      $..order_items[1].order_item_id
    set test variable    ${order_id}       ${order_id}
    set test variable    ${order_item_id_1}     ${order_item_id_1}[0]
    set test variable    ${order_item_id_2}     ${order_item_id_2}[0]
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

Kiểm tra đơn hàng không ở trong DS Chưa xử lý
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng không ở trong DS Chưa xử lý - wait success    ${order_sn}

Kiểm tra đơn hàng không ở trong DS Chưa xử lý - wait success
    [Arguments]    ${order_sn}
    ${response}      Lấy tất cả đơn hàng trong DS Chưa xử lý
    should not contain    ${response.text}      ${order_sn}

Xác nhận đơn lazada qua api
    [Arguments]    ${order_id}      ${shop_id}
    ${headers}    Create Dictionary     Authorization=${bearertoken}    Content-Type=application/json
    ${data}       catenate          {"orders":[{"ShopId":${shop_id},"OrderId":"${order_id}","Items":[{"order_item_id":${order_item_id_1}},{"order_item_id":${order_item_id_2}}]}]}
    Create Session    api    ${endpoint_kvpos_oders}  verify=True    timeout=${timeout}   max_retries=${max_retries}
    ${resp}=    Post Request    api    orders/pack-orders   data=${data}    headers=${headers}
    Log    ${resp.request.body}
    Log    ${resp.json()}
    log    ${resp.status_code}
    Should Be Equal As Strings    ${resp.status_code}    200