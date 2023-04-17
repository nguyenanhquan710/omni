*** Settings ***
Resource          khuyen_mai_don_hang_kw.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
*** Test Cases ***
[Đặt hàng] Tạo đơn đặt hàng với gian hàng áp dụng gộp CTKM giảm giá % + giảm giá %
    [Tags]    KOL-18915     smoke    api-mobile    pro    live    dev     facebook
    Kiểm tra tồn tại CTKM giảm % giá bán theo số lượng mua      giam%_theo_sl_mua       20    15