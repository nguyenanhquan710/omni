*** Settings ***
Resource                        ../../../../../Tests/Api/Pos_Online/Shopee/tao_don_dat_hang_kw.robot

Suite Setup        Get BearerToken as suite variable    admin
*** Test Cases ***
[Shopee] Check thông báo hiển thị ở app
    [Tags]    KOL-17540     mobile-api    pro    dev    smoke
    Tạo biến hàng hóa sàn và KV                                     shopee10004l1
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Tạo đơn trả hàng hoàn tiền sàn shopee                           ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}
    Kiểm tra thông báo trả hàng hoàn tiền                           ${returnsn}      Bạn có 1 yêu cầu trả hàng hoàn tiền mới từ Shopee
    ...      Vui lòng phản hồi yêu cầu.*${returnsn}.*trước.*\\d{2}.\\d{2}.\\d{4}.*để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.

[Shopee] Check Message khi có >2 yêu cầu
    [Tags]    KOL-175407    mobile-api    pro    dev    smoke
    Tạo biến hàng hóa sàn và KV                                     shopee10004l1
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    #đơn 1
    Tạo đơn trả hàng hoàn tiền sàn shopee                           ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}
#    Đặt tên đơn hàng mã đơn hàng                                    ${returnsn}              id_don_tra_hang_1
#    #đơn 2
#    Tạo đơn trả hàng hoàn tiền sàn shopee                           ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}
#    Đặt tên đơn hàng mã đơn hàng                                    ${returnsn}              id_don_tra_hang_2
#    #đơn 3
#    Tạo đơn trả hàng hoàn tiền sàn shopee                           ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}
#    Đặt tên đơn hàng mã đơn hàng                                    ${returnsn}              id_don_tra_hang_3
#    Kiểm tra thông báo trả hàng hoàn tiền                           ${id_don_tra_hang_3}
#    ...     Bạn có 3 yêu cầu trả hàng hoàn tiền mới từ Shopee
#    ...     Vui lòng phản hồi yêu cầu.*${id_don_tra_hang_1}, ${id_don_tra_hang_2}, ${id_don_tra_hang_3}.*trước.*\\d{2}.\\d{2}.\\d{4}.*để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.

hsjsjksks
    get retailerid
*** Keywords ***
