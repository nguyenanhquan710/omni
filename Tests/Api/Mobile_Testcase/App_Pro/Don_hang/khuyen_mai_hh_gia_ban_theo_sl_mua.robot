*** Settings ***
Resource          khuyen_mai_don_hang_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
${ma_hh_kv}                 hh_km_giam_gia_theo_sl_mua
${hh_lodate_km}             hh_lodate_km
${ten_lo}                           ABC
*** Test Cases ***
[Đặt hàng] Tạo đơn đặt hàng với gian hàng áp dụng gộp CTKM giảm giá VNĐ + giảm giá VNĐ
    [Tags]    KOL-18930     smoke   system    api-mobile    pro    live    dev     facebook
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua       giam_gia_theo_sl_mua    15      50000
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua       giamtientheoslmua    7      20000
    Kiểm tra hàng hóa KV đã được tạo                        hh_km_giam_gia_theo_sl_mua         hh test km giảm giá theo sl mua      gia_ban=100000
    Tạo đơn đặt hàng mobile áp dụng gộp 2 KM giảm tiền theo số lượng mua    ${page_id_facebook}      ${social_id}     ${ma_hh_kv}     15    giam_gia_theo_sl_mua    giamtientheoslmua

[Đặt hàng] Tạo đơn đặt hàng với hàng hóa thường thuộc CTKM - gian hàng không áp dụng gộp chương trình khuyến mãi - giá bán được giảm giá VNĐ
    [Tags]    KOL-18924        system    api-mobile    pro    live    dev     facebook
    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua       giamtientheoslmua    7      20000
    Kiểm tra hàng hóa KV đã được tạo                        hh_km_giam_gia_theo_sl_mua         hh test km giảm giá theo sl mua      gia_ban=100000
    Tạo đơn đặt hàng mobile áp dụng KM giảm tiền theo số lượng mua - không gộp CTKM     ${page_id_facebook}      ${social_id}     ${ma_hh_kv}     7   giamtientheoslmua

[Đặt hàng] Tạo đơn đặt hàng với hàng hóa có nhiều dòng thuộc nhóm hàng áp dụng CTKM - gian hàng không áp dụng gộp chương trình khuyến mãi - giá bán được giảm giá %
    [Tags]    KOL-18925        system    api-mobile    pro    live    dev     facebook
    Kiểm tra tồn tại CTKM giảm % giá bán theo số lượng mua  mua 7 giảm 15 phần trăm    7      15
    Kiểm tra hàng hóa KV đã được tạo                        hh_km_giam_gia_theo_sl_mua         hh test km giảm giá theo sl mua      gia_ban=100000
    Tạo đơn đặt hàng mobile áp dụng KM giảm % giá bán theo số lượng mua - không gộp CTKM    ${page_id_facebook}      ${social_id}     ${ma_hh_kv}     7   mua 7 giảm 15 phần trăm

[Đặt hàng] Tạo đơn đặt hàng với hàng hóa lô date thuộc CTKM - gian hàng không áp dụng gộp chương trình khuyến mãi - áp dụng giá KM
    [Tags]    KOL-18926        system    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km}          ${hh_lodate_km}     gia_ban=100000         ten_lo=${ten_lo}
    Kiểm tra tồn tại CTKM có giá bán khuyến mại theo giá lượng mua      mua 3 giảm còn 10k      mua_3_giam_con_10k     3    10000
    Tạo đơn đặt hàng mobile áp dụng giá bán khuyến mại theo số lượng mua - không gộp CTKM    ${page_id_facebook}      ${social_id}     ${ma_hh_kv}     3    mua 3 giảm còn 10k