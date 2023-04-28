*** Settings ***
Resource          khuyen_mai_hoa_don_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
*** Test Cases ***
[Hóa đơn] Tạo đơn đặt hàng với gian hàng áp dụng gộp CTKM giảm giá VNĐ + giảm giá %
    [Tags]    KOL-18963    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM giảm giá % theo số lượng mua đã được tạo                      KOL-18981 gg theo sl 18981 001    KOL1898118981      KOL18981      5      2    10     5
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo                   Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Kiểm tra hàng hóa KV đã được tạo                                            KOL18981      hàng hóa test KOL18981     gia_ban=40000


    Tạo đơn hàng giảm giá theo số lượng mua + giảm giá hóa đơn theo VNĐ     ${page_id_facebook}      ${social_id}     KOL18981     7         KOL18985001     KOL1898118981
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionInfo":"Chương trình KM Mobile KOL-18985 001     "PromotionInfo":"KOL-18981 gg theo sl 18981 001
    ...     TotalPayment":269400     "Discount":800     "Discount":5000
