*** Settings ***
Resource          khuyen_mai_don_hang_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
*** Test Cases ***
[Đặt hàng] Tạo đơn đặt hàng với hàng hóa thường thuộc CTKM - gian hàng không áp dụng gộp chương trình khuyến mãi
    [Tags]      KOL-19313     smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order     19313 mobile tạo đơn đặt hàng có KM ĐH
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Tạo đơn hàng có giảm giá đơn hàng VNĐ 1 dòng                            ${page_id_facebook}       ${social_id}     mobile19313order     4     KOL18985001
    # lỗi kiểm tra đơn hàng => chờ việt check lại màn hình đặt hàng
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}       "PromotionInfo":"19313 mobile tạo đơn đặt hàng có KM ĐH"

[Đặt hàng] Tạo đơn đặt hàng với hàng hóa có nhiều dòng thuộc CTKM - gian hàng không áp dụng gộp chương trình khuyến mãi - mua nhiều hàng tặng nhiều hàng
    [Tags]     KOL-19316    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order001            19313 mobile tạo đơn đặt hàng có KM ĐH
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order002         19313 mobile hàng hóa tặng 0001
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Kiểm tra chương trình khuyến mại mua hàng tặng hàng đã được tạo         KM mobile mua 1 tặng 1 với hh KOL-19316     KOL1931600019316
    ...                                                                     mobile19313order001     2      mobile19313order002     1
    Tạo đơn hàng có CTKM mua hàng tặng hàng                                 ${page_id_facebook}      ${social_id}     mobile19313order001     5
    ...                                                                     mobile19313order002      KOL1931600019316     KOL18985001
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}           "PromotionInfo":"Chương trình KM Mobile KOL-18985 001"

[Đặt hàng] Hàng giảm giá không nhân theo SL mua - Số lượng chọn = số lượng được KM - giảm theo VNĐ
    [Tags]     KOL-19342    system    api-mobile    pro    live    dev     facebook
    Kiểm tra chương trình khuyến mại mua hàng tặng hàng theo nhóm hh        CTKM 19342 MOBILE tặng hh theo nhóm      KOL1934200001
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19342order0011         19342 mobile hàng hóa tặng 00033
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order002         19313 mobile hàng hóa tặng 0001
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order001            19313 mobile tạo đơn đặt hàng có KM ĐH
    Tạo đơn hàng có CTKM mua hàng tặng hàng theo nhóm hàng hóa              ${page_id_facebook}      ${social_id}     mobile19342order0011     6    mobile19313order001    mobile19313order002      KOL1934200001
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}
    ...    "PromotionInfo":"CTKM 19342 MOBILE tặng hh theo nhóm: Mua 3 19342 mobile hàng hóa tặng 00033 tặng 1 19313 mobile tạo đơn đặt hàng có KM ĐH, 2 19313 mobile hàng hóa tặng 0001"

[Đặt hàng] Hàng giảm giá không nhân theo SL mua - Số lượng chọn < số lượng được KM - giảm theo %
    [Tags]      KOL-19343    system    api-mobile    pro    live    dev     facebook
    Kiểm tra chương trình khuyến mại mua hàng tặng hàng theo nhóm hh        CTKM 19342 MOBILE tặng hh theo nhóm      KOL1934200001
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19342order0011         19342 mobile hàng hóa tặng 00033
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order002         19313 mobile hàng hóa tặng 0001
    Tạo đơn hàng có CTKM mua hàng tặng hàng theo nhóm hàng hóa với số lượng hàng tặng nhỏ hơn yêu cầu              ${page_id_facebook}      ${social_id}     mobile19342order0011     6    mobile19313order002     1     KOL1934200001
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionInfo":"CTKM 19342 MOBILE tặng hh theo nhóm

[Đặt hàng] Sử dụng tính năng thêm dòng - hàng giảm giá ko nhân theo SL mua
    [Tags]      KOL-19344    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra chương trình khuyến mại mua hàng tặng hàng theo nhóm hh        CTKM 19342 MOBILE tặng hh theo nhóm      KOL1934200001
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19342order0011         19342 mobile hàng hóa tặng 00033
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order002         19313 mobile hàng hóa tặng 0001
    Tạo đơn hàng có CTKM mua hàng tặng hàng theo nhóm hàng hóa với số lượng hàng tặng nhỏ hơn yêu cầu              ${page_id_facebook}      ${social_id}     mobile19342order0011     6    mobile19313order002     1     KOL1934200001
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionInfo":"CTKM 19342 MOBILE tặng hh theo nhóm

[Đặt hàng] Hàng giảm giá nhân theo SL mua - Số lượng chọn = số lượng được KM - giảm theo VNĐ
    [Tags]    KOL-19347    system    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua thuộc nhóm hàng hóa theo vnđ                 KOL-19347 giảm giá hàng hóa theo số lương mua nhóm auto test     KOL193470000019347     auto_test     3000
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19342order0011         19342 mobile hàng hóa tặng 00033
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order002         19313 mobile hàng hóa tặng 0001
    Tạo đơn đặt hàng mua hàng giảm giá hàng theo nhóm hàng hóa nhân đôi theo số lượng mua VNĐ
    ...                                                                     ${page_id_facebook}      ${social_id}     mobile19342order0011    2    mobile19313order002           KOL193470000019347
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionInfo":"KOL-19347 giảm giá hàng hóa theo số lương mua nhóm auto test
    ...    "SubTotal":126000     "Discount":3000     "TotalPayment":258000

[Đặt hàng] Hàng giảm giá nhân theo SL mua - Số lượng chọn < số lượng được KM - giảm theo %
    [Tags]     KOL-19348    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua thuộc nhóm hàng hóa theo %                 KOL-19348 giảm giá hàng hóa theo số lương mua nhóm auto test theo phần trăm   KOL193480000019348     auto_test     8
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19342order0011         19342 mobile hàng hóa tặng 00033
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order002         19313 mobile hàng hóa tặng 0001
    Tạo đơn đặt hàng giảm giá hàng theo nhóm hàng hóa có nhân đôi theo số lượng mua %
    ...    ${page_id_facebook}      ${social_id}     mobile19342order0011    3    mobile19313order002    2      KOL193480000019348
    Kiểm tra chi tiết đơn hàng vừa tạo                                       ${ma_don_hang}     "PromotionInfo":"KOL-19348 giảm giá hàng hóa theo số lương mua nhóm auto test theo phần trăm
    ...    "SubTotal":319440     "Discount":5280     TotalPayment":319440

[Đặt hàng] Tạo đơn đặt hàng với gian hàng áp dụng gộp CTKM giảm giá % + giảm giá VNĐ
    [Tags]     KOL-19349    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua thuộc nhóm hàng hóa theo %                    KOL-19348 giảm giá hàng hóa theo số lương mua nhóm auto test theo phần trăm   KOL193480000019348     auto_test     8
    Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua thuộc nhóm hàng hóa theo vnđ                  KOL-19347 giảm giá hàng hóa theo số lương mua nhóm auto test     KOL193470000019347     auto_test     3000
    Kiểm tra hàng hóa KV đã được tạo                    mobile19342order0011                        19342 mobile hàng hóa tặng 00033
    Kiểm tra hàng hóa KV đã được tạo                    mobile19349                                 19349 mobile hH tặng 0001 ABC      gia_ban=20000
    Kiểm tra hàng hóa KV đã được tạo                    0002mobile19349                             19349 00222 CDF                    gia_ban=9000
    Tạo đơn đặt hàng với gian hàng áp dụng gộp khuyến mại giảm giá % + giảm giá VNĐ
    ...    ${page_id_facebook}      ${social_id}        mobile19342order0011    3    mobile19349    1      0002mobile19349     2     KOL193470000019347     KOL193480000019348
    Kiểm tra chi tiết đơn hàng vừa tạo                   ${ma_don_hang}     "Total":220560       "PromotionInfo":"KOL-19348 giảm giá hàng hóa theo số lương mua nhóm auto test theo phần trăm
    ...    "PromotionInfo":"KOL-19347 giảm giá hàng hóa theo số lương mua nhóm auto test

[Đặt hàng] Tạo đơn đặt hàng với gian hàng áp dụng gộp CTKM giảm giá % + giảm giá %
    [Tags]     KOL-19350    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra CTKM giảm giá theo số lượng mua đã được tạo                    KOL-18981 gg theo sl 18981 001    KOL1898118981      KOL18981      5      2    10     5
    Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua thuộc nhóm hàng hóa theo %
    ...                                                                     KOL-19348 giảm giá hàng hóa theo số lương mua nhóm auto test theo phần trăm   KOL193480000019348     auto_test     8
    Kiểm tra hàng hóa KV đã được tạo                                        KOL18981         hàng hóa test KOL18981     gia_ban=40000
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19342order0011         19342 mobile hàng hóa tặng 00033
    Tạo đơn đặt hàng giảm giá hàng hóa % và KM mua hàng giảm giá hàng %     ${page_id_facebook}      ${social_id}     KOL18981     4     mobile19342order0011     2     KOL193480000019348     KOL1898118981
    Kiểm tra chi tiết đơn hàng vừa tạo                   ${ma_don_hang}     "Total":273440       "PromotionInfo":"KOL-19348 giảm giá hàng hóa theo số lương mua nhóm auto test theo phần trăm
    ...    "PromotionInfo":"KOL-18981 gg theo sl 18981 001

[Đặt hàng] Tạo đơn đặt hàng với gian hàng áp dụng gộp CTKM giảm giá VNĐ + giảm giá VNĐ
    [Tags]    KOL-19352    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua                       CTKM 19352 GG Theo sl mua     5      20000
    Kiểm tra CTKM giảm giá hàng hóa theo số lượng mua thuộc nhóm hàng hóa theo vnđ           KOL-19347 giảm giá hàng hóa theo số lương mua nhóm auto test     KOL193470000019347     auto_test     3000
    Kiểm tra hàng hóa KV đã được tạo                                        KOL19352         hàng hóa test 19352 111           gia_ban=70000
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19349      9349 mobile hH tặng 0001 ABC      gia_ban=20000
    Tạo đơn đặt hàng áp dụng gộp CTKM giảm giá VNĐ + giảm giá VNĐ
    ...    ${page_id_facebook}      ${social_id}     KOL19352     12    mobile19349     2     CTKM 19352 GG Theo sl mua     KOL193470000019347
    Kiểm tra chi tiết đơn hàng vừa tạo                                      ${ma_don_hang}    "Total":612000       "PromotionInfo":"KOL-19347 giảm giá hàng hóa theo số lương mua nhóm auto test
    ...    "PromotionInfo":"CTKM 19352 GG Theo sl mua     "Discount":3000     "Discount":20000