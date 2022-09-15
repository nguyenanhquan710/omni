*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/Pos_Online/api_shopee.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/api_shopee.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin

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
*** Test Cases ***
[Shopee] Tạo đơn hàng Chưa xử lý đồng bộ về tab đã giao
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái " READY_TO_SHIP "  (ko tracking_no )  đơn hàng về chưa xử lý Chuyển trạng thái "SHIPPED" -> Chuyển trạng thái sang COMPLETE ->
     ...      EXPECT: Đơn hàng về đúng trạng thái
    [Tags]      KOL-3875     dev    pos-api    smoke    system    shopee
    Tạo biến hàng hóa sàn và KV                                     shopee10004l1
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Tạo đơn đặt hàng sàn shopee trên KV pos                         ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}    READY_TO_SHIP
    Lấy thông tin đơn hàng                                          ${order_sn}         ${shopee_api_shop_id}
    Kiểm tra đơn hàng trong DS chưa xử lý                           ${order_sn}
    Cập nhật trạng thái đơn hàng                                    ${order_sn}         PROCESSED
    Post Webhook trạng thái đơn                                     ${shopee_shop}      ${order_sn}          READY_TO_SHIP
    Kiểm tra đơn hàng trong DS đã xử lý                             ${order_sn}
    Cập nhật trạng thái đơn hàng                                    ${order_sn}         SHIPPED
    Post Webhook trạng thái đơn                                     ${shopee_shop}      ${order_sn}          READY_TO_SHIP
    Kiểm tra đơn hàng trong DS Đang giao                            ${order_sn}
    Cập nhật trạng thái đơn hàng                                    ${order_sn}         COMPLETED
    Tạo thông tin giao hàng shopee logistics                        ${order_sn}         LOGISTICS_NOT_START
    Cập nhật trạng thái logistic                                    ${order_sn}         LOGISTICS_DELIVERY_DONE
    Post Webhook trạng thái đơn                                     ${shopee_shop}      ${order_sn}          COMPLETED
    Kiểm tra đơn hàng trong DS Đã giao                              ${order_sn}

[Shopee] Tạo đơn hàng Đã xử lý đồng bộ về tab đã giao
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái " READY_TO_SHIP "  (có tracking_no ) đơn hàng về đã xử lý  Chuyển trạng thái "SHIPPED" -> Chuyển trạng thái sang COMPLETE ->
     ...      EXPECT: Đơn hàng về đúng trạng thái
    [Tags]    KOL-3861       dev    pos-api    system     shopee
    Tạo biến hàng hóa sàn và KV                                     shopee10004l1
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos           ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}    READY_TO_SHIP
    Lấy thông tin đơn hàng                                          ${order_sn}         ${shopee_api_shop_id}
    Kiểm tra đơn hàng trong DS đã xử lý                             ${order_sn}
    Cập nhật trạng thái đơn hàng                                    ${order_sn}         SHIPPED
    Post Webhook trạng thái đơn                                     ${shopee_shop}      ${order_sn}          READY_TO_SHIP
    Kiểm tra đơn hàng trong DS Đang giao                            ${order_sn}
    Cập nhật trạng thái đơn hàng                                    ${order_sn}         COMPLETED
    Tạo thông tin giao hàng shopee logistics                        ${order_sn}         LOGISTICS_NOT_START
    Cập nhật trạng thái logistic                                    ${order_sn}         LOGISTICS_DELIVERY_DONE
    Post Webhook trạng thái đơn                                     ${shopee_shop}      ${order_sn}          COMPLETED
    Kiểm tra đơn hàng trong DS Đã giao                              ${order_sn}

[Shopee] Chuẩn bị hàng hàng loạt theo phương thức hãng vận chuyển đến lấy hàng
    [Documentation]     Tạo 2 đơn hàng A,B trên sàn có trang thái " READY_TO_SHIP" chưa có tracking_no đồng bộ về tab chưa xử lý
              ...       Check chọn 2 đơn hàng >> click button [Nhận đơn] >>Chọn "gửi hàng tại bưu cục" >> click xác nhận
              ...       EXCEPT     Chuyển các đơn đã xác nhận đơn thành công sang danh sách đơn đã xử lý
              ...      Tại màn hình tổng quan việc cần làm số liệu đơn chưa xử lý - 2, số liệu đơn đã xử lý +2
              ...      Tại màn hình tổng quan thành quả hôm nay đơn đã giải quyết + 2

    [Tags]      KOL-8110     dev    pos-api    system     shopee
    Tạo biến hàng hóa sàn và KV                                     shopee10004l1
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Tạo đơn đặt hàng sàn shopee trên KV pos                         ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}    READY_TO_SHIP
    Đặt tên đơn hàng mã đơn hàng                                    ${order_sn}         don_hang_1
    Tạo đơn đặt hàng sàn shopee trên KV pos                         ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}    READY_TO_SHIP
    Đặt tên đơn hàng mã đơn hàng                                    ${order_sn}         don_hang_2
    Kiểm tra đơn hàng trong DS chưa xử lý                           ${don_hang_1}
    Kiểm tra đơn hàng trong DS chưa xử lý                           ${don_hang_2}
    Lấy thông tin đơn tại màn hình Tổng quan
    Click Xác nhận đơn hàng loạt bằng API                           0        ${don_hang_1}       ${don_hang_2}       #${phuong_thuc_giao} != 0 <=> Tự mang hàng đến bưu cục
    Kiểm tra đơn hàng trong DS đã xử lý                             ${don_hang_1}
    Kiểm tra đơn hàng trong DS đã xử lý                             ${don_hang_2}
    Kiểm tra số lượng đơn chưa xử lý và đã xử lý                    ${don_chua_xu_ly}    ${don_da_xu_ly}     2

[Shopee] Chuẩn bị hàng hàng loạt theo phương thức gửi hàng tại bưu cục
    [Documentation]     Tạo 2 đơn hàng A,B trên sàn có trang thái " READY_TO_SHIP" chưa có tracking_no đồng bộ về tab chưa xử lý
              ...       Check chọn 2 đơn hàng >> click button [Nhận đơn] >>Chọn "gửi hàng tại bưu cục" >> click xác nhận
              ...       EXCEPT     Chuyển các đơn đã xác nhận đơn thành công sang danh sách đơn đã xử lý
              ...      Tại màn hình tổng quan việc cần làm số liệu đơn chưa xử lý - 2, số liệu đơn đã xử lý +2
              ...      Tại màn hình tổng quan thành quả hôm nay đơn đã giải quyết + 2

    [Tags]      KOL-8108     dev    pos-api    system     shopee
    Tạo biến hàng hóa sàn và KV                                     shopee10004l1
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Tạo đơn đặt hàng sàn shopee trên KV pos                         ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}    READY_TO_SHIP
    Đặt tên đơn hàng mã đơn hàng                                    ${order_sn}         don_hang_1
    Tạo đơn đặt hàng sàn shopee trên KV pos                         ${shopee_shop}      ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}    READY_TO_SHIP
    Đặt tên đơn hàng mã đơn hàng                                    ${order_sn}         don_hang_2
    Kiểm tra đơn hàng trong DS chưa xử lý                           ${don_hang_1}
    Kiểm tra đơn hàng trong DS chưa xử lý                           ${don_hang_2}
    Lấy thông tin đơn tại màn hình Tổng quan
    Click Xác nhận đơn hàng loạt bằng API                           1        ${don_hang_1}       ${don_hang_2}       #${phuong_thuc_giao} != 0 <=> Tự mang hàng đến bưu cục
    Kiểm tra đơn hàng trong DS đã xử lý                             ${don_hang_1}
    Kiểm tra đơn hàng trong DS đã xử lý                             ${don_hang_2}
    Kiểm tra số lượng đơn chưa xử lý và đã xử lý                    ${don_chua_xu_ly}    ${don_da_xu_ly}     2

[shopee] Check tính năng Đồng ý yêu cầu trả hàng hoàn tiền
    [Documentation]     "1. click xác nhận...                 2. click [Hủy bỏ] trong popup "...                 Đóng pop-up, không xử lý gì thêm
    [Tags]      KOL-3892     dev    pos-api    system     shopee
    Tạo biến hàng hóa sàn và KV                                     shopee10004l1
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Tạo đơn trả hàng hoàn tiền sàn shopee                           ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}
    Click xác nhận đơn trả hàng hoàn tiền                           ${returnsn}
    Kiểm tra trạng thái đơn trả hàng hoàn tiền                      ${returnsn}     ACCEPTED      #"status": "ACCEPTED"    = đơn trả hàng hoàn tiền đã xử lý

[Shopee] Kiểm tra đơn hàng có trạng thái CANCELED + LOGISTIC DELIVERY FAILD
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "SHIPPED" -> Chuyển trạng thái sang CANCELED -> Đơn hàng ra khỏi tab Đang giao
    [Tags]    KOL-3876      dev    pos-api    system     shopee
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                              ${order_sn}    SHIPPED
    Cập nhật trạng thái đơn hàng                              ${order_sn}    IN_CANCEL
    Tạo thông tin giao hàng shopee logistics                  ${order_sn}    LOGISTICS_DELIVERY_FAILED
    Kiểm tra đơn hàng trong DS Đơn hủy                        ${order_sn}

[Shopee] Hủy đơn hàng trong tab chưa xử lý
    [Documentation]    Hủy đơn hàng -> đơn hàng ra khỏi DS 'chưa xử lý'-> hiển thị trong tab 'đã hủy' trên sàn shopee
    [Tags]       KOL-3862      dev    pos-api    system     shopee
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Kiểm tra đơn hàng trong DS chưa xử lý       ${order_sn}
    Huỷ đơn hàng sàn shopee qua API             ${ordersn}     ${SKU_sp_tren_san_c1}[0]   ${shopee_shop}
    Kiểm tra đơn hàng trong DS Đơn hủy          ${order_sn}

[Shopee] Test đơn hàng có trạng thái TO_CONFIRM
    [Documentation]    Tạo 1 đơn hàng trạng thái READY_TO_SHIP -> Chuyển trạng thái "TO_CONFIRM" -> Đơn hàng vào tab Đang giao
    [Tags]    KOL-3890      dev    pos-api    smoke    shopee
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
    [Tags]     KOL-3879   dev    pos-api    system    shopee
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos                         ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}      ${list_gia_san_pham}    READY_TO_SHIP
    Cập nhật trạng thái đơn hàng                                ${order_sn}    IN_CANCEL
    Post webhook trạng thái đơn                                 ${shopee_shop}     ${order_sn}    IN_CANCEL
    Kiểm tra đơn hàng trong DS Đơn hủy                          ${order_sn}
    Tìm đơn đặt hàng theo tab                                   ${order_sn}    to-cancel
    Click đồng ý Hủy đơn trên tab Đơn hủy                       ${order_sn}
    Tìm đơn đặt hàng theo tab                                   ${order_sn}    to-cancel
*** Keywords ***
Kiểm tra đơn hàng không trong DS chưa in phiếu giao
    [Arguments]    ${order_sn}    # order_print_status=2 là tab chưa in phiếu giao
    ${check}    run keyword and return status    Tìm đơn đặt hàng theo tab    ${order_sn}    processed    order_print_status=1
    should be equal as strings     ${check}    False

Kiểm tra đơn hàng trong DS Đã in phiếu giao
    [Arguments]    ${order_sn}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đơn hàng trong DS Đã in phiếu giao - wait success    ${order_sn}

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
    set test variable      ${order_sn}     ${order_sn}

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

Kiểm tra đơn hàng trong DS chưa xử lý
    [Arguments]     ${order_sn}
    wait until keyword succeeds     ${retry}x    ${retry_interval}     Tìm đơn đặt hàng theo tab   ${order_sn}    unprocessed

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