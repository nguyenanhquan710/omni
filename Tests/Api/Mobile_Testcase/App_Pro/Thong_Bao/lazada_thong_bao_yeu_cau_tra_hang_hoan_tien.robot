*** Settings ***
Resource                        ../../../../../Tests/Api/Pos_Online/Lazada/tao_don_dat_hang_kw.robot

Suite Setup        Get BearerToken as suite variable    admin
*** Test Cases ***
[Lazada] Check thông báo hiển thị ở app
    [Tags]    KOL-18262     mobile-api    pro    dev    smoke
    Tạo đơn đặt hàng sàn lazada trên KV pos                         ${lazada_api_shop_id}       repacked
    Lấy số lượng thông báo                                          list_msg_1
    Tạo đơn hàng trả hàng hoàn tiền                                 ${lazada_api_shop_id}       ${order_id}     REQUEST_INITIATE
    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền                ${reverse_order_id}
    Kiểm tra thông báo trả hàng hoàn tiền                           ${reverse_order_id}      Bạn có 1 yêu cầu trả hàng hoàn tiền mới từ Lazada
    ...      Vui lòng phản hồi yêu cầu.*${reverse_order_id}.*trước.*\\d{2}.\\d{2}.\\d{4}.*để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.
    Lấy ID thông báo                                                ${reverse_order_id}
    Lấy số lượng thông báo                                          list_msg_2
    Kiểm tra số lượng thông báo trước và sau khi tạo đơn            ${list_msg_1}     ${list_msg_2}
    Kiểm tra thông báo chưa đọc                                     ${id_thong_bao}      'Seen': False      'Readed': False
    Click đọc thông báo                                             ${id_thong_bao}
    Kiểm tra thông báo đã đọc                                       ${id_thong_bao}      'Seen': True       'Readed': True
    Lấy số lượng thông báo                                          list_msg_3
    Kiểm tra số lượng thông báo trước và sau khi đọc thông báo      ${list_msg_2}     ${list_msg_3}

[Lazada] Tạo đơn trả hàng hoàn tiền Check Message khi có >2 yêu cầu
    [Tags]    KOL-18265     mobile-api    pro    dev    smoke
    Tạo đơn trả hàng hoàn tiền > 2      3
    Kiểm tra đơn hàng có trong DS Trả hàng hoàn tiền                ${reverse_order_id_2}
    Kiểm tra thông báo trả hàng hoàn tiền                           ${reverse_order_id_2}
    ...     Bạn có 3 yêu cầu trả hàng hoàn tiền mới từ Lazada
    ...     Vui lòng phản hồi yêu cầu <strong>(\\d{9}), (\\d{9}) và 1 yêu cầu khác<.strong> trước <strong>\\d{2}.\\d{2}.\\d{4}<.strong> để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.
    Lấy ID thông báo                                                ${reverse_order_id}
    Lấy chi tiết thông báo                                          ${id_thong_bao}
