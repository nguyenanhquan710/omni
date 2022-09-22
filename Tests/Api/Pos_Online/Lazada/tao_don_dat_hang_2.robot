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
Resource           tao_don_dat_hang_kw.robot

Suite Setup        Get BearerToken as suite variable    admin

*** Test Cases ***
[Lazada] Tạo đơn trả hàng hoàn tiền reverse_status": "REQUEST_INITIATE và Check tính năng action chỉ hoàn tiền
    [Tags]      KOL-6673    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       repacked
    Tạo đơn hàng trả hàng hoàn tiền                             ${lazada_api_shop_id}       ${order_id}     REQUEST_INITIATE
    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền            ${reverse_order_id}
    Click 'chỉ hoàn tiền' đơn hàng lazada                       ${reverse_order_id}
    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - type đã xử lý                        ${reverse_order_id}

[Lazada] Check tính năng action Từ chối ở trạng thái Bắt đầu đổi trả
    [Tags]      KOL-6676    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       repacked
    Tạo đơn hàng trả hàng hoàn tiền                             ${lazada_api_shop_id}       ${order_id}     REQUEST_INITIATE
    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền            ${reverse_order_id}
    Click 'Từ chối' đổi trả đơn hàng lazada ở trạng thái bắt đầu đổi trả                    ${reverse_order_id}
    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - type đã xử lý                        ${reverse_order_id}

[Lazada] Tạo đơn trả hàng hoàn tiền đang thực hiện đổi trả "reverse_status": "BUYER_RETURN_ITEM" Check action Xác nhận đã nhận hàng
    [Tags]      KOL-6677    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                     ${lazada_api_shop_id}       repacked
    Tạo đơn hàng trả hàng hoàn tiền                             ${lazada_api_shop_id}       ${order_id}     BUYER_RETURN_ITEM
    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền            ${reverse_order_id}
    Click xác nhận đã nhận hàng trong DS Trả hàng hoàn tiền     ${reverse_order_id}
    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền - type chưa xử lý                      ${reverse_order_id}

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
    Từ chối yêu cầu đổi trả đơn hàng lazada                     ${reverse_order_id}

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
    Kiểm tra đơn hàng trong DS Đã in phiếu giao                                             ${order_id}

[Lazada] In phiếu giao hàng hàng loạt đơn lazada
    [Tags]      KOL-11473    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos                                                 ${lazada_api_shop_id}       packed
    Đặt tên đơn hàng mã đơn hàng                                                            ${order_id}                 don_hang_1
    Tạo đơn đặt hàng sàn lazada trên KV pos                                                 ${lazada_api_shop_id}       packed
    Đặt tên đơn hàng mã đơn hàng                                                            ${order_id}                 don_hang_2
    Kiểm tra đơn hàng có trong DS Đã xử lý                                                  ${don_hang_1}
    Kiểm tra đơn hàng có trong DS Đã xử lý                                                  ${don_hang_2}
    In phiếu giao hàng loạt cho đơn hàng lazada                                             ${don_hang_1}               ${don_hang_2}
    Kiểm tra đơn hàng trong DS Đã in phiếu giao                                             ${don_hang_1}
    Kiểm tra đơn hàng trong DS Đã in phiếu giao                                             ${don_hang_2}

[Lazada] Tách gói đơn hàng bằng thao tác xác nhận đơn Lazada
    [Tags]      KOL-11469    dev    pos-api    system   lazada
    Tạo đơn đặt hàng sàn lazada trên KV pos với 2 sản phẩm khác nhau    ${lazada_api_shop_id}       pending
    Kiểm tra đơn hàng trong DS Chưa xử lý                               ${order_id}
    Xác nhận đơn lazada qua api với sản phẩm đầu tiên trong đơn hàng    ${order_id}                 ${lazada_api_shop_id}       ${list_order_item_id}
    Kiểm tra đơn hàng trong DS Chưa xử lý                               ${order_id}
    Kiểm tra đơn hàng có trong DS Đã xử lý                              ${order_id}