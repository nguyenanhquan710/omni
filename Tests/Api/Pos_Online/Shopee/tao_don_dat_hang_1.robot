*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           tao_don_dat_hang_kw.robot

Suite Setup        Get BearerToken as suite variable    admin
*** Test Cases ***
[Shopee] Hủy đơn hàng trong tab chưa xử lý
    [Documentation]    Hủy đơn hàng -> đơn hàng ra khỏi DS 'chưa xử lý'-> hiển thị trong tab 'đã hủy' trên sàn shopee
    [Tags]       KOL-3862      dev    pos-api    system     shopee
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Kiểm tra đơn hàng trong DS chưa xử lý       ${order_sn}
    Huỷ đơn hàng sàn shopee qua API             ${ordersn}     ${SKU_sp_tren_san_c1}[0]   ${shopee_shop}
    Kiểm tra đơn hàng trong DS Đã hủy           ${order_sn}

[Shopee] Test đơn hàng có trạng thái TO_CONFIRM
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "TO_CONFIRM" -> Đơn hàng vào tab Đang giao
    [Tags]    KOL-3890      dev    pos-api    system    shopee
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    TO_CONFIRM_RECEIVE
    Kiểm tra đơn hàng trong DS Đang giao                      ${order_sn}

[Shopee] Check "Sẵn sàng giao" hàng loạt với đơn chưa sẵn sàng giao
    [Tags]      KOL-3131      dev    pos-api    system    shopee
    [Documentation]     Tạo đơn đặt hàng READY_TO_SHIP + có trackingno -> click sẵn sàng giao hàng loạt với đơn chưa sẵn sàng giao
    ...     expect đơn hàng chuyển sang trạng thái Đã sẵn sàng giao
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos           ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đặt tên đơn hàng mã đơn hàng                                    ${order_sn}         don_hang_1
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos           ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đặt tên đơn hàng mã đơn hàng                                    ${order_sn}         don_hang_2
    Kiểm tra đơn hàng trong DS đã xử lý                             ${don_hang_1}
    Kiểm tra đơn hàng trong DS đã xử lý                             ${don_hang_2}
    Click sẵn sàng giao hàng loạt với đơn chưa sẵn sàng giao        ${don_hang_1}     ${don_hang_2}
    Tìm đơn đặt hàng theo tab                                       ${don_hang_1}     processed           order_process=2
    Tìm đơn đặt hàng theo tab                                       ${don_hang_2}     processed           order_process=2

[Shopee] "In phiếu giao" hàng loạt của các đơn cùng hãng vận chuyển
    [Tags]      KOL-3145      dev    pos-api    system    shopee
    [Documentation]    1. Chọn in các đơn hàng shop V2 cùng hãng vận chuyển     2. Tại thao tác Click btn "In phiếu giao"
    ...     In phiếu giao hàng thành công hiển thị dưới dạng file theo khổ A6    lọc theo trạng thái  chưa in phiếu giao không hiển thị đơn hàng vừa in
    ...     Lọc theo trạng thái đã in phiếu giao hiển thị đơn hàng vừa in
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos           ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đặt tên đơn hàng mã đơn hàng                                    ${order_sn}         don_hang_1
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos           ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đặt tên đơn hàng mã đơn hàng                                    ${order_sn}         don_hang_2
    Kiểm tra đơn hàng trong DS đã xử lý                             ${don_hang_1}
    Kiểm tra đơn hàng trong DS đã xử lý                             ${don_hang_2}
    In phiếu giao hàng loạt cho đơn hàng shopee                     ${don_hang_1}       ${don_hang_2}
    Kiểm tra đơn hàng trong DS Đã in phiếu giao                     ${don_hang_1}
    Kiểm tra đơn hàng trong DS Đã in phiếu giao                     ${don_hang_2}

[Shopee] Check thao tác sẵn sàng giao
    [Tags]      KOL-11476      dev    pos-api    system    shopee
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos           ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Kiểm tra đơn hàng trong DS đã xử lý                             ${order_sn}
    Click sẵn sàng giao với một đơn shopee                          ${order_sn}
    Tìm đơn đặt hàng theo tab                                       ${order_sn}     processed           order_process=2    #đơn hàng chuyển sang trạng thái Đã sẵn sàng giao

[Shopee] Tạo đơn hàng đã xử lý Lọc đơn hàng theo trạng thái chưa in phiếu giao và Check "in phiếu giao"
    [Documentation]    1.Tạo dơn đặt hàng  A status = PROCESSED đồng bộ về tab đã xử lý     2.Tìm kiếm mã đơn hàng A     3.Click btn "in phiếu giao" của đơn hàng A
    ...     EXPECT:     Mở link In phiếu giao hàng thành công hiển thị dưới dạng file theo khổ A6
    ...     Lọc theo trạng thái chưa in phiếu giao không hiển thi đơn hàng A       Lọc theo trạng thái đã in phiếu giao hiển thi đơn hàng A
    [Tags]     KOL-9175    dev    pos-api    system    shopee
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos           ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}      ${list_gia_san_pham}    PROCESSED
    Kiểm tra đơn hàng trong DS đã xử lý                             ${order_sn}
    In phiếu giao cho đơn hàng shopee                               ${order_sn}
    Kiểm tra đơn hàng trong DS Đã in phiếu giao                     ${order_sn}
    Kiểm tra đơn hàng không trong DS chưa in phiếu giao             ${order_sn}

[Shopee] Tạo đơn hàng đồng bộ về tab đơn hủy và Test thao tác " Đồng ý " hủy đơn hàng trên POS Online
    [Documentation]    1.Tạo đơn đặt hàng READY_TO_SHIP + có trackingno -> Hủy đơn hàng trên sàn -> Đồng ý hủy
    ...    EXPECT: Kiểm tra đơn hàng ở trạng thái đã Hủy
    [Tags]     KOL-3879   dev    pos-api    system    shopee
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos                         ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}      ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                                ${order_sn}    IN_CANCEL
    Post webhook trạng thái đơn                                 ${shopee_shop}     ${order_sn}    IN_CANCEL
    Kiểm tra đơn hàng trong DS Đã hủy                           ${order_sn}
    Tìm đơn đặt hàng theo tab                                   ${order_sn}    to-cancel     canceled_tab_filter=to-cancel
    Click Hủy đơn trên tab Đơn hủy                              ${order_sn}     ACCEPT
    Tìm đơn đặt hàng theo tab                                   ${order_sn}    to-cancel     canceled_tab_filter=canceled

[Shopee] Kiểm tra đơn hàng có trạng thái CANCELED + LOGISTIC DELIVERY FAILD
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "SHIPPED" -> Chuyển trạng thái sang CANCELED -> Đơn hàng ra khỏi tab Đang giao
    [Tags]    KOL-3876      dev    pos-api    system     shopee
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Cập nhật trạng thái đơn hàng                              ${order_sn}    IN_CANCEL
    Tạo thông tin giao hàng shopee logistics                  ${order_sn}    LOGISTICS_DELIVERY_FAILED
    Kiểm tra đơn hàng trong DS Đã hủy                         ${order_sn}

[Shopee] Test thao tác không đồng ý hủy đơn hàng trên POS Online
    [Documentation]    Tạo đơn đặt hàng READY_TO_SHIP + có trackingno -> Hủy đơn hàng trên sàn -> không đồng ý hủy
    ...    EXPECT: Kiểm tra đơn hàng trong DS đã xử lý
    [Tags]      KOL-3880    dev    pos-api       system    shopee
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos                         ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}      ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                                ${order_sn}    IN_CANCEL
    Post webhook trạng thái đơn                                 ${shopee_shop}     ${order_sn}    IN_CANCEL
    Kiểm tra đơn hàng trong DS Đã hủy                           ${order_sn}
    Tìm đơn đặt hàng theo tab                                   ${order_sn}    to-cancel     canceled_tab_filter=to-cancel
    Click Hủy đơn trên tab Đơn hủy                              ${order_sn}      REJECT
    Kiểm tra đơn hàng trong DS đã xử lý                         ${order_sn}