*** Settings ***
Resource          khuyen_mai_hoa_don_kw.robot

Suite Setup        Login qua API
*** Variables ***
*** Test Cases ***
[Hóa đơn] Tạo đơn hàng với gian hàng không áp dụng gộp chương trình khuyến mãi - được giảm giá VNĐ
    [Tags]    KOL-18985
    Kiểm tra chương trình khuyến mại đã được tạo            Chương trình KM Mobile KOL-18985 001       KOL18985001      100000      5000
