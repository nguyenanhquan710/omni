*** Settings ***
Resource          khuyen_mai_hoa_don_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
*** Test Cases ***
######### Bộ TC KM hàng hóa giá bán theo số lượng mua
[Hóa đơn] Tạo đơn hàng với hàng hóa lô date thuộc CTKM - gian hàng không áp dụng gộp chương trình khuyến mãi - áp dụng giá KM
    [Documentation]    Tạo đơn hàng với 1 hàng hóa lodate, áp dụng KM mua 3 hàng hóa này thì được giảm giá 2000/ 1 sản phẩm
    [Tags]    KOL-18934    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua                       KMHH KOL-18963 giảm vnđ theo sl mua       3      2000
    Kiểm tra hàng hóa lodate KV đã được tạo                                 KOL1893418934      lodate test 18934       gia_ban=80000
    Tạo đơn lodate áp dụng CTKM mua hàng giảm giá VNĐ theo số lượng mua       ${page_id_facebook}      ${social_id}     KOL1893418934        2        KMHH KOL-18963 giảm vnđ theo sl mua
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}     "PromotionInfo":"KMHH KOL-18963 giảm vnđ theo sl mua      "Total":390000

[Hóa đơn] Tạo đơn hàng với hàng hóa có nhiều dòng thuộc nhóm hàng áp dụng CTKM - gian hàng không áp dụng gộp chương trình khuyến mãi - giá bán được giảm giá %
    [Documentation]    Tạo đơn hàng với 1 hh lodate, áp dụng ctkm mua 3 hàng này thì được giảm giá 5% hàng hóa khác
    [Tags]     KOL-18933    system    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua theo %                KOL-18933 mua x hàng gg y phần trăm 18933      3       4
    Kiểm tra hàng hóa lodate KV đã được tạo                                 KOL1893418934          lodate test 18934       gia_ban=80000
    Tạo hóa đơn lodate giảm giá % theo số lượng mua                         ${page_id_facebook}      ${social_id}          KOL1893418934     3         KOL-18933 mua x hàng gg y phần trăm 18933
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}     "PromotionInfo":"KOL-18933 mua x hàng gg y phần trăm 18933       "Total":230400

[Hóa đơn] Tạo đơn hàng với hàng hóa thường thuộc CTKM - gian hàng không áp dụng gộp chương trình khuyến mãi - giá bán được giảm giá VNĐ
    [Tags]    KOL-18932    system    api-mobile    pro    live    dev     facebook
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua                           KMHH KOL-18963 giảm vnđ theo sl mua       3      2000
    Kiểm tra hàng hóa KV đã được tạo                                            KOL18932KOL18932    KOL-18932 test gg sl mua      gia_ban=50000
    Tạo đơn hh thường áp dụng CTKM mua hàng giảm giá VNĐ theo số lượng mua      ${page_id_facebook}      ${social_id}     KOL18932KOL18932     5         KMHH KOL-18963 giảm vnđ theo sl mua
    Kiểm tra chi tiết hóa đơn vừa tạo                                           ${ma_hoa_don}     "PromotionInfo":"KMHH KOL-18963 giảm vnđ theo sl mua      "Total":240000

############ Bộ TC KM Hàng hóa mua hàng giảm giá hàng
[Hóa đơn] Tạo hóa đơn với gian hàng áp dụng gộp CTKM giảm giá VNĐ + giảm giá VNĐ
    [Documentation]    Mua 6 sản phẩm KOL18932KOL18932 chọn CTKM số 1 giảm giá hh KOL193720001 3000, và chọ thêm ctkm số 2 giảm giá hh KOL193720002 10000
    [Tags]    KOL-19372    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM mua hàng hóa giảm giá hàng thuộc nhóm hàng hóa theo vnđ           KOL-19347 giảm giá hàng hóa theo số lương mua nhóm auto test     KOL193470000019347     auto_test     3000
    Kiểm tra CTKM mua hàng hóa giảm giá hàng thuộc nhóm hàng hóa theo vnđ           KOL-19372 giảm giá hàng hóa mua hàng giảm hàng     KOL19372CTKM19372     auto_test     10000
    Kiểm tra hàng hóa KV đã được tạo                                                KOL18932KOL18932     KOL-18932 test gg sl mua      gia_ban=50000
    Kiểm tra hàng hóa KV đã được tạo                                                KOL193720001          hh gg 001       gia_ban=60000
    Kiểm tra hàng hóa KV đã được tạo                                                KOL193720002          hh gg 002       gia_ban=82000
    Tạo hóa đơn áp dụng gộp 2 KM hàng hóa thường mua hàng giảm giá hàng khác theo VNĐ
    ...     ${page_id_facebook}      ${social_id}     KOL18932KOL18932    6     KOL193720001    2
    ...     KOL193720002    3     KOL193470000019347     KOL19372CTKM19372
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}            "Total":63000

[Hóa đơn] Tạo hóa đơn với gian hàng áp dụng gộp CTKM giảm giá % + giảm giá VNĐ
    [Documentation]    Mua 4 sản phẩm KOL18932KOL18932 chọn CTKM số 1 giảm giá hh KOL193720001 3000, và chọ thêm ctkm số 2 giảm giá hh KOL193720002 9%
    [Tags]     KOL-19369    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM mua hàng hóa giảm giá hàng thuộc nhóm hàng hóa theo vnđ           KOL-19347 giảm giá hàng hóa theo số lương mua nhóm auto test     KOL193470000019347     auto_test     3000
    Kiểm tra CTKM mua hàng hóa giảm giá hàng thuộc nhóm hàng hóa theo %             KOL-19369 mua hàng giảm giá hàng theo phần trăm     KOL19369CTKM19369     auto_test     9
    Kiểm tra hàng hóa KV đã được tạo                                                KOL18932KOL18932     KOL-18932 test gg sl mua      gia_ban=50000
    Kiểm tra hàng hóa KV đã được tạo                                                KOL193720001          hh gg 001       gia_ban=60000
    Kiểm tra hàng hóa KV đã được tạo                                                KOL193720002          hh gg 002       gia_ban=82000
    Tạo hóa đơn áp dụng gộp 2 KM hàng hóa thường mua hàng giảm giá hàng theo VNĐ + %
    ...     ${page_id_facebook}      ${social_id}     KOL18932KOL18932    6     KOL193720001    2
    ...     KOL193720002    3     KOL193470000019347     KOL19369CTKM19369
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}            "Total":637860

[Hóa đơn] Hàng giảm giá không nhân theo SL mua - Số lượng chọn < số lượng được KM - giảm theo %
    [Tags]    KOL-19363    system    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM mua hàng hóa giảm giá hàng thuộc nhóm hàng hóa theo %             KOL-19369 mua hàng giảm giá hàng theo phần trăm     KOL19369CTKM19369     auto_test     9
    Kiểm tra hàng hóa KV đã được tạo                                                KOL18932KOL18932     KOL-18932 test gg sl mua      gia_ban=50000
    Kiểm tra hàng hóa KV đã được tạo                                                KOL193720001          hh gg 001       gia_ban=60000
    Tạo hóa đơn áp dụng KM hàng hóa thường mua hàng giảm giá theo %
    ...     ${page_id_facebook}      ${social_id}     KOL18932KOL18932    6     KOL193720001    2     KOL19369CTKM19369
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}            "Total":409200