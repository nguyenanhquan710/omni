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
    [Tags]      KOL-3842    dev    pos-api    system    lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos             ${lazada_api_shop_id}       pending
    Kiểm tra đơn hàng trong DS Chưa xử lý               ${order_id}

[Lazada] Tạo đơn hàng trạng thái repacked về màn hình Chưa xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái "pending"/"repacked"     EXPECT: Đơn hàng đồng bộ về trong DS " chưa xử lý "
    [Tags]    KOL-3843      dev    pos-api    system    lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       repacked
    Kiểm tra đơn hàng trong DS Chưa xử lý                       ${order_id}

[Lazada] Thay đổi trạng thái đơn hàng bằng cách đổi trạng thái đơn hàng trên sàn
    [Documentation]    Đơn hàng trong DS 'chưa xử lý' -> chuẩn bị hàng trên sàn (đổi trạng thái đơn hàng) -> đơn hàng ra khỏi DS 'chưa xử lý'
    [Tags]    KOL-3844      dev    pos-api     system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos          ${lazada_api_shop_id}       repacked
    Kiểm tra đơn hàng trong DS Chưa xử lý            ${order_id}
    Cập nhật trạng thái đơn hàng lazada              ${lazada_api_shop_id}     ${order_id}      packed
    Kiểm tra đơn hàng không ở trong DS Chưa xử lý    ${order_id}

[Lazada] Kiểm tra nút 'Chuẩn bị hàng'
    [Documentation]    Chuẩn bị hàng -> đơn hàng chuyển từ tab 'chưa xử lý' sang tab 'đã xử lý'
    [Tags]    KOL-3845      dev    pos-api      system     smoke    lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       repacked
    Kiểm tra đơn hàng trong DS Chưa xử lý                       ${order_id}
    Xác nhận đơn lazada qua api                                 ${order_id}                 ${lazada_api_shop_id}       ${list_order_item_id}
    Kiểm tra đơn hàng có trong DS Đã xử lý                      ${order_id}

[Lazada] Tạo đơn hàng Đã xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái packed/ready_to_ship     EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý "
    [Tags]      KOL-3846    dev    pos-api    system     smoke  lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       ready_to_ship
    Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý        ${order_id}

[Lazada] Tạo đơn LZD đã hủy đồng bộ về tab đơn hủy
    [Tags]      KOL-5234    dev    pos-api    system     smoke  lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       canceled
    Kiểm tra đơn hàng trong DS Đã hủy                           ${order_id}
    Kiểm tra đơn hàng không nằm trong DS 'Chờ xử lý hủy' tab Đơn hủy                        ${order_id}

[Lazada] Tạo đơn hàng yêu cầu hủy đồng bộ về tab đơn hủy
    [Tags]      KOL-5235    dev    pos-api    system     lazada
    Tạo đơn đặt hàng yêu cầu hủy sàn lazada trên KV pos         ${lazada_api_shop_id}       repacked        buyer-cancel
    Kiểm tra đơn hàng trong DS Đã hủy                           ${order_id}
    Kiểm tra đơn hàng nằm trong DS 'Chờ xử lý hủy' tab Đơn hủy  ${order_id}
    Kiểm tra trạng thái đơn hàng trong DS Đơn hủy               ${order_id}                 Yêu cầu hủy đơn hàng

[Lazada] Tạo đơn hàng LAZADA đồng bộ về tab đã giao
    [Tags]      KOL-8136    dev    pos-api    smoke    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       delivered
    Kiểm tra đơn hàng trong DS Đã giao                          ${order_id}

[Lazada] Tạo đơn hàng đang giao và Xem thông tin vận chuyển đơn LZD
    [Tags]      KOL-8143    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                                                 ${lazada_api_shop_id}       shipped
    Tạo thông tin vận chuyển và kiểm tra nội dung thông tin vận chuyển đơn lazada           ${lazada_api_shop_id}       ${order_id}     ready_to   Hoàn tất đóng gói
    Tạo thông tin vận chuyển và kiểm tra nội dung thông tin vận chuyển đơn lazada           ${lazada_api_shop_id}       ${order_id}     ship_info   Đã đến trạm giao hàng
    Tạo thông tin vận chuyển và kiểm tra nội dung thông tin vận chuyển đơn lazada           ${lazada_api_shop_id}       ${order_id}     delivered   Giao hàng thành công

[Lazada] Hủy đơn hàng do hết hàng Lazada
    [Tags]      KOL-8128    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       repacked
    Kiểm tra đơn hàng trong DS Chưa xử lý                       ${order_id}
    Hủy đơn hàng theo mã đơn hàng với lý do hết hàng            ${lazada_api_shop_id}       ${order_id}
    Kiểm tra đơn hàng trong DS Đã hủy                           ${order_id}

[Lazada] Check tính năng action Tiến hành hoàn tiền
    [Tags]      KOL-6678    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       repacked
    Tạo đơn hàng trả hàng hoàn tiền                             ${lazada_api_shop_id}       ${order_id}     BUYER_RETURN_ITEM
    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền            ${reverse_order_id}
    Click xác nhận đã nhận hàng trong DS Trả hàng hoàn tiền     ${reverse_order_id}
    Click tiến hành hoàn tiền trong DS Trả hàng hoàn tiền       ${reverse_order_id}

[Lazada] Check tính năng từ chối yêu cầu đổi trả ở trạng thái Đang thực hiện đổi trả
    [Tags]      KOL-6680    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       repacked
    Tạo đơn hàng trả hàng hoàn tiền                             ${lazada_api_shop_id}       ${order_id}     BUYER_RETURN_ITEM
    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền            ${reverse_order_id}
    Click xác nhận đã nhận hàng trong DS Trả hàng hoàn tiền     ${reverse_order_id}

[Lazada] Tạo đơn hàng đồng bộ về tab đã xử lý và kiểm tra thao tác sẵn sàng giao
    [Tags]      KOL-11470    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                                                 ${lazada_api_shop_id}       packed
    Kiểm tra đơn hàng có trong DS Đã xử lý                                                  ${order_id}
    'Sẵn sàng giao' đơn hàng lazada trong tab Đã xử lý qua API                              ${lazada_api_shop_id}       ${order_id}     ${list_order_item_id}
    Kiểm tra đơn hàng không nằm trong DS Đã xử lý lọc theo chưa sẵn sàng giao               ${order_id}
    Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý                                    ${order_id}

[Lazada] In phiếu giao hàng đơn Lazada
    [Tags]      KOL-11472    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                                                 ${lazada_api_shop_id}       packed
    Kiểm tra đơn hàng có trong DS Đã xử lý                                                  ${order_id}
    In phiếu giao lazada                                                                    ${lazada_api_shop_id}       ${order_id}


[Lazada] Tách gói đơn hàng bằng thao tác xác nhận đơn Lazada
    [Tags]      KOL-11469    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos với 2 sản phẩm khác nhau    ${lazada_api_shop_id}       pending
    Kiểm tra đơn hàng trong DS Chưa xử lý                               ${order_id}
    Xác nhận đơn lazada qua api với sản phẩm đầu tiên trong đơn hàng    ${order_id}                 ${lazada_api_shop_id}       ${list_order_item_id}
    Kiểm tra đơn hàng trong DS Chưa xử lý                               ${order_id}
    Kiểm tra đơn hàng có trong DS Đã xử lý                              ${order_id}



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
