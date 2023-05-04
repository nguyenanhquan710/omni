*** Settings ***
Resource          khuyen_mai_hoa_don_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
*** Test Cases ***
[Hóa đơn] Tạo đơn hàng với hàng hóa lô date thuộc CTKM - gian hàng không áp dụng gộp chương trình khuyến mãi - áp dụng giá KM
    [Documentation]    Tạo đơn hàng với 1 hàng hóa lodate, áp dụng KM mua 3 hàng hóa này thì được giảm giá 2000/ 1 sản phẩm
    [Tags]    KOL-18934    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua                           KMHH KOL-18963 giảm vnđ theo sl mua      3      2000
    Kiểm tra hàng hóa lodate KV đã được tạo                      KOL1893418934    lodate test 18934    gia_ban=80000
    Tạo đơn lodate áp dụng CTKM mua hàng giảm giá VNĐ theo số lượng mua
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}     "PromotionInfo":"KMHH KOL-18963 giảm vnđ theo sl mua      "Total":390000

[Hóa đơn] Tạo đơn hàng với hàng hóa có nhiều dòng thuộc nhóm hàng áp dụng CTKM - gian hàng không áp dụng gộp chương trình khuyến mãi - giá bán được giảm giá %
    [Documentation]    Tạo đơn hàng với 1 hh lodate, áp dụng ctkm mua 3 hàng này thì được giảm giá 5% hàng hóa khác
    [Arguments]     KOL-18933    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua thuộc nhóm hàng hóa theo %                    KOL-19348 giảm giá hàng hóa theo số lương mua nhóm auto test theo phần trăm   KOL193480000019348     auto_test     8
    Kiểm tra hàng hóa lodate KV đã được tạo                      KOL1893418934    lodate test 18934    gia_ban=80000