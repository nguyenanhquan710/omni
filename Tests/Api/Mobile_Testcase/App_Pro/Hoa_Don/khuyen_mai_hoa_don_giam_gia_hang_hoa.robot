*** Settings ***
Resource          khuyen_mai_hoa_don_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                6119009664854672

*** Test Cases ***
############ Test Repository for project KiotOnline -> Hóa đơn -> Tạo hóa đơn - KM Hóa đơn -> giảm giá hàng
[Hóa đơn] Tạo đơn hàng với hàng hóa có nhiều dòng - gian hàng không áp dụng gộp chương trình khuyến mãi
    [Documentation]     Tạo hóa đơn với ctkm mua hóa đơn trên 250k -> giảm giá 1 hàng hóa B 6%
    [Tags]     KOL-19587     smoke      api-mobile     pro     live     dev     facebook
    Kiểm tra CTKM hóa đơn giảm giá hàng theo % khi tổng tiền hàng thỏa mãn điều kiện    CTKM19587 Hóa đơn - giảm giá hàng     CTKM19587     250000    6
    Kiểm tra hàng hóa KV đã được tạo                                                    code195870001               KOL-19587 HH test KM giảm giá hàng     gia_ban=140000
    Kiểm tra hàng hóa KV đã được tạo                                                    code1958700022               KOL-19587 hàng km số 1       gia_ban=20000
    Tạo hóa đơn có KM hóa đơn với hh thường giảm giá hàng theo % khi tiền hàng lớn hơn điều kiện
    ...                                                                                 ${page_id_facebook}      ${social_id}     code195870001     2      code1958700022     2     CTKM19587
    Kiểm tra chi tiết hóa đơn vừa tạo                                                   ${ma_hoa_don}     "PromotionInfo":"CTKM19587 Hóa đơn - giảm giá hàng      "Total":317600

[Hóa đơn] Tạo đơn hàng với gian hàng áp dụng gộp CTKM - hàng hóa khuyến mại đồng thời giảm theo % + giảm theo VNĐ
    [Documentation]    tạo hóa đơn có tổng tiền hàng > 2 CTKM được chọn, chọn CTKM 1 giảm giá hàng theo vnđ cho hh 1, và CTKM 2 giảm giá hàng hóa theo % cho hàng hóa 2
    [Tags]     KOL-19588     smoke      api-mobile     pro     live     dev     facebook
    Kiểm tra CTKM hóa đơn giảm giá hàng theo VNĐ khi tổng tiền hàng thỏa mãn điều kiện    CTKM-19588 giảm giá hàng vnđ     CTKM19588     230000    4000
    Kiểm tra CTKM hóa đơn giảm giá hàng theo % khi tổng tiền hàng thỏa mãn điều kiện      CTKM19587 Hóa đơn - giảm giá hàng     CTKM19587     250000    6
    Kiểm tra hàng hóa KV đã được tạo                                                      code195870001               KOL-19587 HH test KM giảm giá hàng     gia_ban=140000
    Kiểm tra hàng hóa KV đã được tạo                                                      code195880011               KOL-19588 hàng km số 2       gia_ban=15000
    Kiểm tra hàng hóa KV đã được tạo                                                      code1958700022               KOL-19587 hàng km số 1       gia_ban=20000
    Tạo hóa đơn gộp CTKM hóa đơn giảm giá hàng theo VNĐ + %                             ${page_id_facebook}      ${social_id}     code195870001     2      code195880011
    ...     1      code1958700022     2       CTKM19588     CTKM19587
    Kiểm tra chi tiết hóa đơn vừa tạo                                                   ${ma_hoa_don}     "TotalPayment":328600

[Hóa đơn] Tạo đơn hàng thỏa mãn KM hàng hóa (giá bán theo số lượng mua) và KM hóa đơn (giảm giá hàng) - áp dụng gộp KM
    [Documentation]
    [Tags]     KOL-19591    smoke      api-mobile     pro     live     dev     facebook
    Kiểm tra CTKM hóa đơn giảm giá hàng theo VNĐ khi tổng tiền hàng thỏa mãn điều kiện    CTKM-19588 giảm giá hàng vnđ     CTKM19588     230000    4000
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua                           KMHH KOL-18963 giảm vnđ theo sl mua       3      2000


kfkoroe
#    ${i}    get product id     code1958700022
#    log to console    ${i}
    ${i}    get retailerid
    log to console    ${i}