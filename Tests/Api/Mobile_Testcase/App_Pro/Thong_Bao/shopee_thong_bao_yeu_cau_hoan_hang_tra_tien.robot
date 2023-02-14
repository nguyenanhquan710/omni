*** Settings ***
Resource                        ../../../../../Tests/Api/Pos_Online/Shopee/tao_don_dat_hang_kw.robot

Suite Setup        Get BearerToken as suite variable    admin
*** Test Cases ***
[Shopee] Check thông báo hiển thị ở app
    [Tags]    KOL-17540     mobile-api    pro    dev    smoke     KOL-17551     KOL-17552     KOL-17545
    Tạo biến hàng hóa sàn và KV                                     SP9555559057
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Tạo đơn trả hàng hoàn tiền sàn shopee                           ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}
    Kiểm tra thông báo trả hàng hoàn tiền                           ${returnsn}      Bạn có 1 yêu cầu trả hàng hoàn tiền mới từ Shopee
    ...      Vui lòng phản hồi yêu cầu.*${returnsn}.*trước.*\\d{2}.\\d{2}.\\d{4}.*để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.
    Lấy ID thông báo                                                ${returnsn}
    Kiểm tra thông báo chưa đọc                                     ${id_thong_bao}      'Seen': False      'Readed': False
    Click đọc thông báo                                             ${id_thong_bao}
    Kiểm tra thông báo đã đọc                                       ${id_thong_bao}      'Seen': True       'Readed': True

[Shopee] Check Message khi có >2 yêu cầu
    [Tags]    KOL-175407    mobile-api    pro    dev    smoke
    Tạo biến hàng hóa sàn và KV                                     SP9555559057
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    #đơn 1
    Tạo đơn trả hàng hoàn tiền sàn shopee > 2                      3       ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}

    Kiểm tra thông báo trả hàng hoàn tiền                           ${returnsn_2}
    ...     Bạn có 3 yêu cầu trả hàng hoàn tiền mới từ Shopee
#    ...     Vui lòng phản hồi yêu cầu <strong>${returnsn_0}, ${returnsn_1} và 1 yêu cầu khác<.strong> trước <strong>\\d{2}.\\d{2}.\\d{4}<.strong> để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.
    log     Vui lòng phản hồi yêu cầu <strong>${returnsn_0}, ${returnsn_1} và 1 yêu cầu khác<.strong> trước <strong>\\d{2}.\\d{2}.\\d{4}<.strong> để tránh việc sàn tự động xác nhận và hoàn trả cho người mua.

[Shopee] Check thông báo chưa đọc
    [Tags]     KOL-17551    mobile-api    pro    dev    smoke
    Tạo biến hàng hóa sàn và KV                                     SP9555559057
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      1
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           100000
    Tạo đơn trả hàng hoàn tiền sàn shopee                           ${list_sku_san_pham}     ${list_so_luong_san_pham}   ${list_gia_san_pham}
    Kiểm tra thông báo trả hàng hoàn tiền                           ${returnsn}
    Lấy ID thông báo theo mã Return Id     994879924

jdskkd
    ${id}    Lấy ID thông báo theo mã Return Id    233643387
    log     ${id}

*** Keywords ***
