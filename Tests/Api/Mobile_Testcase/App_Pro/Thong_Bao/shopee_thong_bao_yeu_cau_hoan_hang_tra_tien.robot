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
#    ...      Vui lòng phản hồi yêu cầu <strong>${returnsn} <.strong> trước <strong>\\d{2}.\\d{2}.\\d{4}<.strong> để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.

[Shopee] Check Message khi có >2 yêu cầu
    [Tags]    KOL-175407    mobile-api    pro    dev    smoke
    Tạo biến hàng hóa sàn và KV                                     shopee10004l1
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    #đơn 1
    Tạo đơn trả hàng hoàn tiền sàn shopee > 2                      3       ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}

    Kiểm tra thông báo trả hàng hoàn tiền                           ${returnsn_2}
    ...     Bạn có 3 yêu cầu trả hàng hoàn tiền mới từ Shopee
#    ...     Vui lòng phản hồi yêu cầu <strong>${returnsn_0}, ${returnsn_1} và 1 yêu cầu khác<.strong> trước <strong>\\d{2}.\\d{2}.\\d{4}<.strong> để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.
    log     Vui lòng phản hồi yêu cầu <strong>${returnsn_0}, ${returnsn_1} và 1 yêu cầu khác<.strong> trước <strong>\\d{2}.\\d{2}.\\d{4}<.strong> để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.

hsjsjksks
    Kiểm tra thông báo trả hàng hoàn tiền                           491999211
    ...     Bạn có 3 yêu cầu trả hàng hoàn tiền mới từ Shopee
    ...    Vui lòng phản hồi yêu cầu.*309845772, 450681821 và 1 yêu cầu khác.* trước .*\d{2}.\d{2}\d{4}


*** Keywords ***
