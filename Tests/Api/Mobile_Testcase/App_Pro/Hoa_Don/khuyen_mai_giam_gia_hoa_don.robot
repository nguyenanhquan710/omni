*** Settings ***
Resource          khuyen_mai_hoa_don_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
*** Test Cases ***
[Hóa đơn] Tạo đơn hàng với gian hàng không áp dụng gộp chương trình khuyến mãi - được giảm giá VNĐ
    [Tags]    KOL-18985
    Kiểm tra hàng hóa KV đã được tạo                        KOL18985001             hàng hóa test KOL18985001
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo            Chương trình KM Mobile KOL-18985 001       KOL18985001      100000      5000
    Tạo đơn hàng mua trên 100000 VNĐ giảm giá 5000 VNĐ          ${page_id_facebook}      ${social_id}     KOL18985001     3    KOL18985001
    Kiểm tra chi tiết hóa đơn vừa tạo       ${ma_hoa_don}

[Hóa đơn] Tạo đơn hàng với hàng hóa có nhiều dòng - gian hàng không áp dụng gộp chương trình khuyến mãi - được giảm giá %
    [Tags]      KOL-18986
    Kiểm tra hàng hóa KV đã được tạo                        KOL18986DJDU             hàng hóa test KOL18986FT 222
#    Kiểm tra chương trình khuyến mại giảm giá % đã được tạo           Chương trình KM Mobile KOL-18986 0022       KOL18986002      130000      5

JDJDKDK
    ${resp3}    Lấy thông tin chương trình khuyến mại    KOL18986002