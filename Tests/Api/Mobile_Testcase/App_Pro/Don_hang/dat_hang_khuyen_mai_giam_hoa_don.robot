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
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_hoa_don}     "PromotionName":"Chương trình KM Mobile KOL-18985 001"     "PromotionName":"Chương trình KM Mobile KOL-18986 0022"
    ...     "TotalPayment":308500     "Discount":21500

[Đặt hàng] Tạo đơn đặt hàng thỏa mãn KM hàng hóa (giá bán theo số lượng mua) và KM hóa đơn (giảm giá hóa đơn) - áp dụng gộp KM
    [Tags]     KOL-18981     smoke    api-mobile    pro    live    dev     facebook
    Tạo chương trình khuyến mại giá bán theo số lượng mua      KOL-18981 gg theo sl mua     50000      10000      KOL189810001