*** Settings ***
Resource          khuyen_mai_don_hang_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
${ma_hh_kv}                 hh_km_giam_gia_theo_sl_mua
*** Test Cases ***
[Đặt hàng] Tạo đơn đặt hàng với gian hàng áp dụng gộp CTKM giảm giá VNĐ + giảm giá VNĐ
    [Tags]    KOL-18930     smoke    api-mobile    pro    live    dev     facebook
#    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua       giam_gia_theo_sl_mua    15      50000
#    Kiểm tra tồn tại CTKM giảm tiền theo số lượng mua       giamtientheoslmua    7      20000
#    Kiểm tra hàng hóa KV đã được tạo                        hh_km_giam_gia_theo_sl_mua         hh test km giảm giá theo sl mua      gia_ban=100000
    Tạo đơn đặt hàng mobile áp dụng gộp 2 KM giảm tiền theo số lượng mua    ${page_id_facebook}      ${social_id}     ${ma_hh_kv}     15    giam_gia_theo_sl_mua