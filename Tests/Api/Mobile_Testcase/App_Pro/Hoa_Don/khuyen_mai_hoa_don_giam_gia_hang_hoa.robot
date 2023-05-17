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
    [Tags]     KOL-19587     smoke      api-mobile     pro     live     dev     facebook     system
    Kiểm tra CTKM hóa đơn giảm giá hàng theo % khi tổng tiền hàng thỏa mãn điều kiện    CTKM19587 Hóa đơn - giảm giá hàng     CTKM19587     250000    6
    Kiểm tra hàng hóa KV đã được tạo                                                    code195870001               KOL-19587 HH test KM giảm giá hàng     gia_ban=140000
    Kiểm tra hàng hóa KV đã được tạo                                                    code1958700022               KOL-19587 hàng km số 1       gia_ban=20000
    Tạo hóa đơn có KM hóa đơn với hh thường giảm giá hàng theo % khi tiền hàng lớn hơn điều kiện
    ...                                                                                 ${page_id_facebook}      ${social_id}     code195870001     2      code1958700022     2     CTKM19587
    Kiểm tra chi tiết hóa đơn vừa tạo                                                   ${ma_hoa_don}     "PromotionInfo":"CTKM19587 Hóa đơn - giảm giá hàng      "Total":317600

[Hóa đơn] Tạo đơn hàng với gian hàng áp dụng gộp CTKM - hàng hóa khuyến mại đồng thời giảm theo % + giảm theo VNĐ
    [Documentation]    tạo hóa đơn có tổng tiền hàng > 2 CTKM được chọn, chọn CTKM 1 giảm giá hàng theo vnđ cho hh 1, và CTKM 2 giảm giá hàng hóa theo % cho hàng hóa 2
    [Tags]     KOL-19588     smoke      api-mobile     pro     live     dev     facebook     system
    Kiểm tra CTKM hóa đơn giảm giá hàng theo VNĐ khi tổng tiền hàng thỏa mãn điều kiện    CTKM-19588 giảm giá hàng vnđ     CTKM19588     230000    4000
    Kiểm tra CTKM hóa đơn giảm giá hàng theo % khi tổng tiền hàng thỏa mãn điều kiện      CTKM19587 Hóa đơn - giảm giá hàng     CTKM19587     250000    6
    Kiểm tra hàng hóa KV đã được tạo                                                      code195870001               KOL-19587 HH test KM giảm giá hàng     gia_ban=140000
    Kiểm tra hàng hóa KV đã được tạo                                                      code195880011               KOL-19588 hàng km số 2       gia_ban=15000
    Kiểm tra hàng hóa KV đã được tạo                                                      code1958700022               KOL-19587 hàng km số 1       gia_ban=20000
    Tạo hóa đơn gộp CTKM hóa đơn giảm giá hàng theo VNĐ + %                             ${page_id_facebook}      ${social_id}     code195870001     2      code195880011
    ...     1      code1958700022     2       CTKM19588     CTKM19587
    Kiểm tra chi tiết hóa đơn vừa tạo                                                   ${ma_hoa_don}     "TotalPayment":328600

[Hóa đơn] Tạo đơn hàng thỏa mãn KM hàng hóa (giá bán theo số lượng mua) và KM hóa đơn (giảm giá hàng) - áp dụng gộp KM
    [Documentation]    mua 3 hàng hóa A + áp dụng KM giảm giá 2000đ cho hh A
    ...    Tổng tiền hàng của hóa đơn khi mua 3 hh A > 230000đ Aps dụng KM 2 -> giảm giá 4000đ cho hàng hóa B
    [Tags]     KOL-19591    smoke      api-mobile     pro     live     dev     facebook     system
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua                                       KMHH KOL-18963 giảm vnđ theo sl mua       3      2000
    Kiểm tra CTKM hóa đơn giảm giá hàng theo VNĐ khi tổng tiền hàng thỏa mãn điều kiện      CTKM-19588 giảm giá hàng vnđ     CTKM19588     230000    4000
    Kiểm tra hàng hóa KV đã được tạo                                                        code195870001               KOL-19587 HH test KM giảm giá hàng     gia_ban=140000
    Kiểm tra hàng hóa KV đã được tạo                                                        code195880011               KOL-19588 hàng km số 2       gia_ban=15000
    Tạo hóa đơn gộp CTKM hàng hóa VNĐ + KM hóa đơn giảm giá hàng VNĐ                        ${page_id_facebook}      ${social_id}     code195870001     3
          ...     code195880011     2     KMHH KOL-18963 giảm vnđ theo sl mua       CTKM-19588 giảm giá hàng vnđ
    Kiểm tra chi tiết hóa đơn vừa tạo                                                   ${ma_hoa_don}     "TotalPayment":436000

[Hóa đơn] Tạo hóa đơn thỏa mãn KM hàng hóa (Mua hàng tặng hàng) và KM hóa đơn (giảm giá hàng) - áp dụng gộp KM
    [Documentation]     TC: mua 4 hàng hóa KOL1934200001 được tặng 1 HH mobile19342order0011 và giảm giá 4000 khi mua hàng hóa code195880011
    [Tags]     KOL-19593    smoke      api-mobile     pro     live     dev     facebook     system
    Kiểm tra chương trình khuyến mại mua hàng tặng hàng theo nhóm hh      CTKM 19342 MOBILE tặng hh theo nhóm      KOL1934200001
    Kiểm tra CTKM hóa đơn giảm giá hàng theo VNĐ khi tổng tiền hàng thỏa mãn điều kiện      CTKM-19588 giảm giá hàng vnđ     CTKM19588     230000    4000
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19342order0011         19342 mobile hàng hóa tặng 00033     #hàng hóa mua
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order002         19313 mobile hàng hóa tặng 0001     # hàng hóa tặng 0 đ
    Kiểm tra hàng hóa KV đã được tạo                                                        code195880011               KOL-19588 hàng km số 2       gia_ban=15000     ##hàng hóa KM giảm giá
    Tạo hóa đơn gộp KM hàng hóa mua hàng tặng hàng + KM hóa đơn giảm giá hàng     ${page_id_facebook}      ${social_id}     mobile19342order0011     4      mobile19313order002     1
    ...     code195880011     1        CTKM 19342 MOBILE tặng hh theo nhóm     CTKM-19588 giảm giá hàng vnđ
    Kiểm tra chi tiết hóa đơn vừa tạo                                                   ${ma_hoa_don}     "TotalPayment":275000

[Hóa đơn] Tạo đơn hàng thỏa mãn KM hóa đơn (Giảm giá hóa đơn) và KM hóa đơn (giảm giá hàng) - áp dụng gộp KM
    [Documentation]    Tạo hóa đơn với hàng hóa A (tổng tiền hàng > 230k) giảm giá hóa đơn 5000
    ...    chọn KM hóa đơn (giảm giá hàng) hàng hóa để chọn mua hàng giảm hàng với hh B (giảm giá 4000) -> Hoàn thành đơn
    [Tags]    KOL-19594    smoke      api-mobile     pro     live     dev     facebook     system
    Kiểm tra CTKM hóa đơn giảm giá hàng theo VNĐ khi tổng tiền hàng thỏa mãn điều kiện      CTKM-19588 giảm giá hàng vnđ     CTKM19588     230000    4000
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18985001             hàng hóa test KOL18985001     #hàng hóa mua để được giảm giá hóa đơn
    Kiểm tra hàng hóa KV đã được tạo                                        code195880011               KOL-19588 hàng km số 2       gia_ban=15000    # hàng hóa mua để được giảm giá hh
    Tạo hóa đơn gộp KM hóa đơn giảm giá hóa đơn + giảm giá hàng theo VNĐ     ${page_id_facebook}      ${social_id}     KOL18985001     4
    ...    code195880011    1     KOL18985001     CTKM19588
    Kiểm tra chi tiết hóa đơn vừa tạo                                                   ${ma_hoa_don}     "TotalPayment":270000

[Hóa đơn] Tạo đơn hàng thỏa mãn KM hóa đơn (Tặng hàng) và KM hóa đơn (giảm giá hàng) - áp dụng gộp KM
    [Documentation]     example: Tạo hóa đơn với hàng hóa A (tổng tiền hàng > 230k)  tặng 1 hh B giá 15k và giảm giá hàng hóa C 4000
    [Tags]     KOL-19595    smoke      api-mobile     pro     live     dev     facebook     system
    Kiểm tra chương trình khuyến mại hóa đơn tặng hàng đã được tạo                          CTKM19595 KM hóa đơn tặng hàng     CTKM19595      200000
    Kiểm tra CTKM hóa đơn giảm giá hàng theo VNĐ khi tổng tiền hàng thỏa mãn điều kiện      CTKM-19588 giảm giá hàng vnđ     CTKM19588     230000    4000
    Kiểm tra hàng hóa KV đã được tạo                                                        KOL19595hh19595     hh test gộp KM 19595     gia_ban=110000      #hàng hóa mua
    Kiểm tra hàng hóa KV đã được tạo                                                        KOL19595hh00002    hh tặng cho 19595     gia_ban=6000      #hàng hóa giảm giá hàng
    Kiểm tra hàng hóa KV đã được tạo                                                        code195880011               KOL-19588 hàng km số 2       gia_ban=15000    # hàng hóa đc tặng
    Tạo hóa đơn gộp KM hóa đơn tặng hàng + KM hóa đơn giảm giá hàng                         ${page_id_facebook}      ${social_id}    KOL19595hh19595     3
    ...     KOL19595hh00002     1     code195880011     1      CTKM19595      CTKM19588
    Kiểm tra chi tiết hóa đơn vừa tạo                                                   ${ma_hoa_don}     "TotalPayment":341000

[Hóa đơn] Tạo đơn hàng thỏa mãn KM hàng hóa (Mua hàng giảm giá hàng) và KM hóa đơn (giảm giá hàng) - áp dụng gộp KM
    [Documentation]    Exaple: Tạo hóa đơn với hàng hóa A (tổng tiền hàng thỏa mãn đk khuyến mại) áp dụng KM hàng hóa (Mua hàng giảm giá hàng theo vnđ) cho hàng B
    ...     và KM hóa đơn (giảm giá hàng theo %) cho hàng C
    [Tags]    KOL-19592    smoke      api-mobile     pro     live     dev     facebook     system
    Kiểm tra CTKM mua hàng hóa giảm giá hàng thuộc nhóm hàng hóa theo vnđ                   KOL-19347 giảm giá hàng hóa theo số lương mua nhóm auto test     KOL193470000019347     auto_test     3000
    Kiểm tra CTKM hóa đơn giảm giá hàng theo % khi tổng tiền hàng thỏa mãn điều kiện        CTKM19587 Hóa đơn - giảm giá hàng     CTKM19587     250000    6
    Kiểm tra hàng hóa KV đã được tạo                                                        KOL19595hh19595     hh test gộp KM 19595     gia_ban=110000      #hàng hóa mua
    Kiểm tra hàng hóa KV đã được tạo                                                        KOL19595hh00002    hh tặng cho 19595     gia_ban=6000      #hàng hóa KM hàng hóa
    Kiểm tra hàng hóa KV đã được tạo                                                        code195880011               KOL-19588 hàng km số 2       gia_ban=15000    # hàng hóa KM hóa đơn
    Tạo hóa đơn gộp KM hàng hóa Mua hàng giảm giá hàng và KM hóa đơn giảm giá hàng       ${page_id_facebook}      ${social_id}    KOL19595hh19595     3
    ...     KOL19595hh00002     1     code195880011     1      KOL193470000019347      CTKM19587
    Kiểm tra chi tiết hóa đơn vừa tạo                                                       ${ma_hoa_don}     "TotalPayment":347100

############# Tạo hóa đơn - KMHĐ - tặng hàng ##########

[Hóa đơn] Tạo hóa đơn với hàng hóa có nhiều dòng có tổng tiền hàng thỏa mãn CTKM
    [Tags]    KOL-19623    smoke      api-mobile     pro     live     dev     facebook     system
    Kiểm tra chương trình khuyến mại hóa đơn tặng hàng đã được tạo                          CTKM19623 KM hóa đơn tặng nhiều hàng     CTKM19623      200000     so_luong_hang_tang=2
    Kiểm tra hàng hóa KV đã được tạo                                                        KOL19623hh19623     hh test KM tặng hàng 111     gia_ban=240000
    Kiểm tra hàng hóa KV đã được tạo                                                        KOL19595hh00002    hh tặng cho 19595     gia_ban=6000      #hàng hóa tặng 1
    Kiểm tra hàng hóa KV đã được tạo                                                        code195880011               KOL-19588 hàng km số 2       gia_ban=15000    # hàng hóa tặng số 2
    Tạo hóa đơn áp dụng KM hóa đơn tặng nhiều hàng                                          ${page_id_facebook}      ${social_id}     KOL19623hh19623    2
    ...     KOL19595hh00002     1     code195880011     1     CTKM19623
    Kiểm tra chi tiết hóa đơn vừa tạo                                                       ${ma_hoa_don}     "TotalPayment":480000
