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
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionName":"Chương trình KM Mobile KOL-18985 001     "PromotionName":"Chương trình KM Mobile KOL-18986 0022"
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

[Đặt hàng] Tạo đơn đặt hàng với hàng hóa có nhiều dòng - gian hàng không áp dụng gộp chương trình khuyến mãi
    [Tags]     KOL-19569     smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18977             hàng hóa test KOL18977
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18981             hàng hóa test KOL18981     gia_ban=40000
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Tạo đơn đặt hàng với hàng hóa có nhiều dòng áp dụng khuyến mại hóa đơn VNĐ
    ...     ${page_id_facebook}      ${social_id}     KOL18977     3    KOL18981     4     KOL18985001
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionInfo":"Chương trình KM Mobile KOL-18985 001     "Total":353000     "Discount":5000

[Đặt hàng] [Đặt hàng] Tạo đơn đặt hàng với gian hàng áp dụng gộp CTKM - hàng hóa khuyến mại đồng thời giảm theo % + giảm theo VNĐ
    [Tags]    KOL-19570     smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua thuộc nhóm hàng hóa theo %                    KOL-19348 giảm giá hàng hóa theo số lương mua nhóm auto test theo phần trăm   KOL193480000019348     auto_test     8
    Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua thuộc nhóm hàng hóa theo vnđ                  KOL-19347 giảm giá hàng hóa theo số lương mua nhóm auto test     KOL193470000019347     auto_test     3000
    Kiểm tra hàng hóa KV đã được tạo                    mobile19342order0011                        19342 mobile hàng hóa tặng 00033
    Kiểm tra hàng hóa KV đã được tạo                    mobile19349                                 19349 mobile hH tặng 0001 ABC      gia_ban=20000
    Kiểm tra hàng hóa KV đã được tạo                    0002mobile19349                             19349 00222 CDF                    gia_ban=9000
    Tạo đơn đặt hàng với gian hàng áp dụng gộp khuyến mại giảm giá % + giảm giá VNĐ
    ...    ${page_id_facebook}      ${social_id}        mobile19342order0011    3    mobile19349    1      0002mobile19349     2     KOL193470000019347     KOL193480000019348
    Kiểm tra chi tiết đơn hàng vừa tạo                   ${ma_don_hang}     "Total":220560       "PromotionInfo":"KOL-19348 giảm giá hàng hóa theo số lương mua nhóm auto test theo phần trăm
    ...    "PromotionInfo":"KOL-19347 giảm giá hàng hóa theo số lương mua nhóm auto test

[Đặt hàng] Tạo đơn đặt hàng thỏa mãn KM hàng hóa (giá bán theo số lượng mua) và KM hóa đơn (giảm giá hàng) - áp dụng gộp KM
    [Tags]     KOL-19573    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM giảm giá theo số lượng mua đã được tạo                    KOL-18981 gg theo sl 18981 001    KOL1898118981      KOL18981      5      2    10     5
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18981             hàng hóa test KOL18981     gia_ban=40000
    Tạo đơn hàng giảm giá theo số lượng mua + giảm giá hóa đơn theo VNĐ     ${page_id_facebook}      ${social_id}     KOL18981     7         KOL18985001     KOL1898118981
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionInfo":"Chương trình KM Mobile KOL-18985 001     "PromotionInfo":"KOL-18981 gg theo sl 18981 001
    ...     TotalPayment":269400     "Discount":800     "Discount":5000

[Đặt hàng] Tạo đơn đặt hàng với gian hàng không áp dụng gộp chương trình khuyến mãi - hàng hóa khuyến mại là hàng hóa thường - được giảm giá %
    [Tags]    KOL-19568    system    api-mobile    pro    live    dev     facebook
    Kiểm tra chương trình khuyến mại giảm giá % đã được tạo                 Chương trình KM Mobile KOL-18986 0022       KOL18986002      130000         5
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18981             hàng hóa test KOL18981     gia_ban=40000
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18976             hh test KOL18976     gia_ban=20000
    Tạo đơn đặt hàng với hàng hóa có nhiều dòng giảm giá hóa đơn %          ${page_id_facebook}      ${social_id}     KOL18981     3    KOL18976     5    KOL18986002
    Kiểm tra chi tiết đơn hàng vừa tạo                                      ${ma_don_hang}     "PromotionInfo":"Chương trình KM Mobile KOL-18986 0022     "Discount":11000     "Total":209000