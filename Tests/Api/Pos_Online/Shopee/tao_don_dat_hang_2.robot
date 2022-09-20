*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           tao_don_dat_hang_kw.robot

Suite Setup        Get BearerToken as suite variable    admin
*** Test Cases ***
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