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
