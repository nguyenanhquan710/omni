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

[Đặt hàng] Tạo đơn đặt hàng với hàng hóa có nhiều dòng thuộc CTKM - gian hàng không áp dụng gộp chương trình khuyến mãi - mua nhiều hàng tặng nhiều hàng
    [Tags]     KOL-19316    smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order001            19313 mobile tạo đơn đặt hàng có KM ĐH
    Kiểm tra hàng hóa KV đã được tạo                                        mobile19313order002         19313 mobile hàng hóa tặng 0001
    Kiểm tra chương trình khuyến mại giảm giá VNĐ đã được tạo               Chương trình KM Mobile KOL-18985 001        KOL18985001         100000      5000
    Kiểm tra chương trình khuyến mại mua hàng tặng hàng đã được tạo         KM mobile mua 1 tặng 1 với hh KOL-19316     KOL1931600019316
    ...    mobile19313order001     2      mobile19313order002     1