*** Settings ***
Resource          khuyen_mai_don_hang_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
*** Test Cases ***
[Đặt hàng] Tạo đơn đặt hàng với gian hàng áp dụng gộp CTKM - giảm theo % + giảm theo VNĐ
    [Tags]     KOL-18977     smoke    api-mobile    pro    live    dev     facebook
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại    use_promotion=${true}    use_promotion_combine=${true}
                                                                     ...    use_promotion_for_order=${true}    use_auto_promotion_for_invoice=${true}
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18977             hàng hóa test KOL18977
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Kiểm tra chương trình khuyến mại giảm giá % đã được tạo                 Chương trình KM Mobile KOL-18986 0022       KOL18986002      130000         5
    Tạo đơn đặt hàng áp dụng KM hóa đơn VNĐ và %                            ${page_id_facebook}      ${social_id}     KOL18977     5         KOL18985001     KOL18986002
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionName":"Chương trình KM Mobile KOL-18985 001"     "PromotionName":"Chương trình KM Mobile KOL-18986 0022"
    ...     "TotalPayment":308500     "Discount":21500

[Đặt hàng] Tạo đơn đặt hàng thỏa mãn KM hàng hóa (giá bán theo số lượng mua) và KM hóa đơn (giảm giá hóa đơn) - áp dụng gộp KM
    [Tags]     KOL-18981     smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM giảm giá theo số lượng mua đã được tạo                    KOL-18981 gg theo sl 18981 001    KOL1898118981      KOL18981      5      2    10     5
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18981             hàng hóa test KOL18981     gia_ban=40000
    Tạo đơn hàng giảm giá theo số lượng mua + giảm giá hóa đơn theo VNĐ     ${page_id_facebook}      ${social_id}     KOL18981     7         KOL18985001     KOL1898118981
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionInfo":"Chương trình KM Mobile KOL-18985 001     "PromotionInfo":"KOL-18981 gg theo sl 18981 001
    ...     TotalPayment":269400     "Discount":800     "Discount":5000

[Đặt hàng] Tạo đơn đặt hàng với gian hàng không áp dụng gộp chương trình khuyến mãi - được giảm giá VNĐ
    [Tags]     KOL-18975     system    api-mobile    pro    live    dev     facebook
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18981             hàng hóa test KOL18981     gia_ban=40000
    Tạo đơn hàng có giảm giá đơn hàng VNĐ 1 dòng                            ${page_id_facebook}       ${social_id}     KOL18981     4     KOL18985001
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionInfo":"Chương trình KM Mobile KOL-18985 001     "Discount":5000     "Total":155000

[Đặt hàng] Tạo đơn đặt hàng với hàng hóa có nhiều dòng - gian hàng không áp dụng gộp chương trình khuyến mãi - được giảm giá %
    [Tags]     KOL-18976     system    api-mobile    pro    live    dev     facebook
    Kiểm tra chương trình khuyến mại giảm giá % đã được tạo                 Chương trình KM Mobile KOL-18986 0022       KOL18986002      130000         5
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18981             hàng hóa test KOL18981     gia_ban=40000
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18976             hh test KOL18976     gia_ban=20000
    Tạo đơn đặt hàng với hàng hóa có nhiều dòng giảm giá hóa đơn %          ${page_id_facebook}      ${social_id}     KOL18981     3    KOL18976     5    KOL18986002
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionInfo":"Chương trình KM Mobile KOL-18986 0022     "Discount":11000     "Total":209000