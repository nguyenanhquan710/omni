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
    Tạo đơn lodate áp dụng CTKM mua hàng giảm giá VNĐ theo số lượng mua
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
    [Documentation]
    [Tags]    KOL-19372    system    api-mobile    pro    live    dev     facebook
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua                       KMHH KOL-18963 giảm vnđ theo sl mua       3      2000
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua                       CTKM 19352 GG Theo sl mua     5      20000
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18932KOL18932    KOL-18932 test gg sl mua      gia_ban=50000
    Tạo hóa đơn áp dụng gộp 2 KM hàng hóa thường giảm giá VNĐ