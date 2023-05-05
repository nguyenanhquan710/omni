*** Settings ***
Resource          khuyen_mai_don_hang_kw.robot
Resource          ../../../../../Api/Mobile_Pro/khuyen_mai_hoa_don.robot

Suite Setup        Login qua API
*** Variables ***
${page_id_facebook}         101837475110575
${social_id}                8968027713271419
${ma_hh_kv}                 hh_km_giam_gia_theo_sl_mua
${hh_lodate_km}             hh_lodate_km
${ten_lo}                   ABC
${product_code_fbpos}       AutoFBPosProductLodate
*** Test Cases ***
Đặt hàng có nhiều lodate của 1 hàng hóa
    [Tags]    KOL-19042        system    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km}          ${hh_lodate_km}     gia_ban=100000         ten_lo=${ten_lo}
    Tạo đơn hàng lodate trên mobile với nhiều lô   ${page_id_facebook}      ${social_id}        ${hh_lodate_km}            1                1

Đặt hàng có nhiều hàng lodate
    [Tags]    KOL-19043        system    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km}          ${hh_lodate_km}     gia_ban=100000         ten_lo=${ten_lo}
    Kiểm tra hàng hóa lodate KV đã được tạo        ${product_code_fbpos}    ${product_code_fbpos}
    Tạo đơn hàng trên mobile với nhiều hàng lodate  ${page_id_facebook}      ${social_id}   ${hh_lodate_km}     ${product_code_fbpos}       1    1

Hóa đơn có nhiều lodate của 1 hàng hóa
    [Tags]    KOL-19058        system    api-mobile    pro    live    dev     facebook
    Kiểm tra hàng hóa lodate KV đã được tạo        ${hh_lodate_km}          ${hh_lodate_km}     gia_ban=100000         ten_lo=${ten_lo}
    Lấy tồn kho của lô hàng hóa trong hàng hóa lodate       ${hh_lodate_km}     ABC
    Tạo biến thứ tự cho tồn kho của lô             ${ton_kho}       1
    Lấy tồn kho của lô hàng hóa trong hàng hóa lodate       ${hh_lodate_km}     DEF
    Tạo biến thứ tự cho tồn kho của lô             ${ton_kho}       2
    Tạo hóa đơn lodate trên mobile với nhiều lô    ${page_id_facebook}      ${social_id}     ${hh_lodate_km}     5      5
    Kiểm tra đã trừ tồn kho cho lô đã chọn trong hàng hóa   ${hh_lodate_km}     ABC     ${ton_kho_1}     5
    Kiểm tra đã trừ tồn kho cho lô đã chọn trong hàng hóa   ${hh_lodate_km}     DEF     ${ton_kho_2}     5

*** Keywords ***
Lấy tồn kho hàng hóa KV
    [Arguments]     ${ma_hh_kv}
    ${ton_kho}    Lấy thông tin tồn kho hh KV qua API    ${ma_hh_kv}
    set test variable     ${ton_kho}    ${ton_kho}

Lấy tồn kho của lô hàng hóa trong hàng hóa lodate
    [Arguments]    ${ma_hh_lodate}     ${ten_lo}
    ${ton_kho}    Lấy thông tin tồn kho của lô hàng hóa trong hàng hóa lodate     ${ma_hh_lodate}     ${ten_lo}
    set test variable    ${ton_kho}     ${ton_kho}

Tạo biến thứ tự cho tồn kho của lô
    [Arguments]    ${ton_kho}       ${number}
    set test variable    ${ton_kho_${number}}      ${ton_kho}

Kiểm tra đã trừ tồn kho cho lô đã chọn trong hàng hóa
    [Arguments]    ${ma_hh_lodate}     ${ten_lo}     ${ton_ban_dau}     ${so_luong_mua}
    ${ton_hien_tai}    Lấy thông tin tồn kho của lô hàng hóa trong hàng hóa lodate     ${ma_hh_lodate}     ${ten_lo}
    ${check}    evaluate    ${ton_ban_dau}-${so_luong_mua}
    should be equal    ${ton_hien_tai}      ${check}

