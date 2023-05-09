*** Settings ***
Resource          khuyen_mai_hoa_don_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
*** Test Cases ***
[Hóa đơn] Tạo đơn hàng với gian hàng không áp dụng gộp chương trình khuyến mãi - được giảm giá VNĐ
    [Tags]    KOL-18985     system    api-mobile    pro    live    dev        facebook
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại    use_promotion=${true}    use_promotion_combine=${false}
                                                                     ...    use_promotion_for_order=${false}    use_auto_promotion_for_invoice=${false}
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18985001             hàng hóa test KOL18985001
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Tạo đơn hàng mua trên 100000 VNĐ giảm giá 5000 VNĐ                      ${page_id_facebook}      ${social_id}       KOL18985001         3           KOL18985001
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}     "PromotionName":"Chương trình KM Mobile KOL-18985 001"     "Discount":5000

[Hóa đơn] Tạo đơn hàng với hàng hóa có nhiều dòng - gian hàng không áp dụng gộp chương trình khuyến mãi - được giảm giá %
    [Tags]      KOL-18986     smoke    api-mobile    pro    live    dev        facebook
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18986DJDU             hàng hóa test KOL18986FT 222
    Kiểm tra chương trình khuyến mại giảm giá % đã được tạo                 Chương trình KM Mobile KOL-18986 0022       KOL18986002      130000         5
    Tạo đơn hàng 2 dòng giảm giá theo %                                     ${page_id_facebook}      ${social_id}       KOL18985001     KOL18986DJDU    2    KOL18986002
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}     "PromotionName":"Chương trình KM Mobile KOL-18986 0022"     "DiscountRatio":5

[Hóa đơn] Tạo đơn hàng với gian hàng áp dụng gộp CTKM - giảm theo % + giảm theo VNĐ
    [Tags]    KOL-18987    smoke    api-mobile    pro    live    dev        facebook
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại    use_promotion=${true}    use_promotion_combine=${true}
                                                                     ...    use_promotion_for_order=${true}    use_auto_promotion_for_invoice=${true}
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18985001             hàng hóa test KOL18985001
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Kiểm tra chương trình khuyến mại giảm giá % đã được tạo                 Chương trình KM Mobile KOL-18986 0022       KOL18986002      130000         5
    Tạo đơn với chương trình khuyến mại gộp % và VNĐ                        ${page_id_facebook}      ${social_id}       KOL18985001         3    KOL18985001     KOL18986002
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}     "PromotionName":"Chương trình KM Mobile KOL-18986 0022"     "PromotionName":"Chương trình KM Mobile KOL-18985 001"

[Hóa đơn] Tạo đơn hàng với gian hàng áp dụng gộp CTKM - giảm theo VNĐ + giảm theo VNĐ
    [Tags]     KOL-18988    system    api-mobile    pro    live    dev        facebook
    Kiểm tra hàng hóa KV đã được tạo                                        KOL189880001             hàng hóa test KOL18988 gộp KM VNĐ
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18988 0002 gộp KM vnđ       KOL18988002        800000      4000
    Tạo đơn với chương trình khuyến mại gộp VNĐ và VNĐ                      ${page_id_facebook}      ${social_id}       KOL189880001         3    KOL18985001     KOL18988002
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}     "PromotionName":"Chương trình KM Mobile KOL-18985 001"     "PromotionName":"Chương trình KM Mobile KOL-18988 0002 gộp KM vnđ"

[Hóa đơn] Tạo đơn đặt hàng với hàng hóa có nhiều dòng - gian hàng áp dụng gộp CTKM - giảm giá % + giảm giá %
    [Tags]    KOL-18989    system    api-mobile    pro    live    dev        facebook
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18989000ZZZ             hàng hóa test KOL18989 18989 18989
    Kiểm tra chương trình khuyến mại giảm giá % đã được tạo                 Chương trình KM Mobile KOL-18986 0022       KOL18986002      130000          5
    Kiểm tra chương trình khuyến mại giảm giá % đã được tạo                 Chương trình KM Mobile KOL-18989 0011       KOL189890011      150000         7
    Tạo đơn hàng 2 dòng và gộp 2 giảm giá hóa đơn theo %                    ${page_id_facebook}      ${social_id}       KOL18985001     KOL18989000ZZZ     2    KOL18986002     KOL189890011
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}     "PromotionName":"Chương trình KM Mobile KOL-18986 0022"     "PromotionName":"Chương trình KM Mobile KOL-18989 0011"

[Hóa đơn] Tạo đơn hàng thỏa mãn KM hàng hóa (giá bán theo số lượng mua) và KM hóa đơn (giảm giá hóa đơn) - áp dụng gộp KM
    [Tags]    KOL-18991    smoke    api-mobile    pro    live    dev        facebook
    Lấy thông tin cấu hình thiết lập quản lý giao dịch
    Bật/tắt khuyến mại và tùy chọn chi tiết sử dụng tính năng khuyến mại    use_promotion=${true}    use_promotion_combine=${true}
                                                                     ...    use_promotion_for_order=${true}    use_auto_promotion_for_invoice=${true}
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18991dtetyr             hàng hóa test KOL18991 mobile 18991
    Kiểm tra chương trình khuyến mại giảm giá hàng hóa VNĐ                  KM hàng Hóa 18991 mobile     18991A18991     90000      KOL18991dtetyr     5000
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Tạo hóa đơn gộp KM hàng hóa và KM hóa đơn 1 dòng                        ${page_id_facebook}      ${social_id}     KOL18991dtetyr       5    18991A18991    KOL18985001
    Kiểm tra chi tiết hóa đơn vừa tạo                                       ${ma_hoa_don}     "PromotionInfo":"KM hàng Hóa 18991 mobile"     "PromotionInfo":"Chương trình KM Mobile KOL-18985 001"