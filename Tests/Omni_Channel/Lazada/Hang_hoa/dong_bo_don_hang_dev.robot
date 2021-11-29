*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Api/api_hanghoa.robot
Resource           ../../../../Api/api_lazada.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Api/api_access.robot
Resource           ../../../../Api/api_mhbh_dathang.robot
Resource           ../../../../Common/Lib/common_keywords.robot
Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
*** Variables ***
&{dict_sp}     GHDT004=20000   GHDU002=10000    #GHDT004=auto LZD create oder Kẹo hương bạc hà nhân sô cô la    GHDDV002=auto LZD Create oder Bánh Milano Vị Bạc Hà Pepperidge Farm
#
@{list_lzd1}     ready_to_ship
@{list_lzd2}     ready_to_ship   shipped
@{list_lzd3}     ready_to_ship   shipped     delivered

*** Test Cases ***
Tạo đơn đặt hàng trên sàn Shopee
    [Tags]    lazada_Synch_Case1     lzd_create_oders
    [Documentation]
    ${list_product}    ${list_price}    Tính tổng tiền và số lượng đặt hàng     ${dict_sp}
    Tính công nợ khách hàng    True    0987456921
    Tạo đơn đặt hàng

*** Keywords ***
Tính tổng tiền và số lượng đặt hàng
    [Arguments]      ${list_product_price}
    ${list_product}   Get Dictionary Keys     ${list_product_price}
    ${list_price}   Get Dictionary Values     ${list_product_price}
    ${result_tongtienhang}      Sum values in list      ${list_price}
    ${list_order_summary}    Get list order summary frm product API    ${list_product}
    ${list_result_order_summary}    Create List
    FOR    ${item_order_summary}   IN ZIP      ${list_order_summary}
         ${result_tongso_dh}    Sum and round 2    ${item_order_summary}    1
         Append To List    ${list_result_order_summary}    ${result_tongso_dh}
    END
    Log    ${list_result_order_summary}
    [Return]    ${list_product}    ${list_price}

Tính công nợ khách hàng
    [Arguments]     ${gen_kh}    ${dien_thoai}
    Log    ${gen_kh}=True : Xóa kh cũ
    ${get_id_kh}   ${get_ma_kh}    Get customer id and code by number phone thr API   ${dien_thoai}
    Run Keyword If    ${get_id_kh}!=0 and '${gen_kh}'=='True'    Delete customer   ${get_id_kh}
    ${get_no_bf_execute}    ${get_tongban_bf_execute}    ${get_tongban_tru_trahang_bf_execute}    Run Keyword If    ${get_id_kh}!=0 and

Tạo đơn đặt hàng
    [Arguments]    ${list_product}    ${list_price}    ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}
    ${list_sku}    Change price sku in lazada client thr API     ${lazada_shop}     ${list_product}     ${list_price}
    ${order_number}     Create order Lazada     ${list_sku}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}
    ${get_oder_id}    Get order id by order number thr API    ${order_number}
    ${ma_dh_kv}   Set Variable    DHLZD_${get_oder_id}
    #${ma_kh}      Set Variable    KHLZD${get_oder_id}
    Wait Until Keyword Succeeds    4x    20s    Assert order exist succeed    ${ma_dh_kv}
    ${ma_kh}   Get customer code by ma dh frm API    ${ma_dh_kv}
#    ${result_ma_kh}   Set Variable If    '${gen_kh}'!='True' and ${get_id_kh}!=0   ${get_ma_kh}    ${ma_kh}

tạo list gồm SKU sản phẩm và số lượng đặt hàng
    [Arguments]     ${ma_sku}    ${so_luong_dat_hang}
    ${list_prs_num}     create dictionary    ${ma_sku}=${so_luong_dat_hang}
    [Return]    ${list_prs_num}

