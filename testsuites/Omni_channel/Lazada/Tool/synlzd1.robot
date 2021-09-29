*** Settings ***
Suite Setup       Init Test Environment    ${env}    ${remote}    ${account}    ${headless_browser}
Library           Selenium2Library
Resource          ../../../../core/Thiet_lap/thiet_lap_nav.robot
Resource          ../../../../core/Thiet_lap/thiet_lap_cuahang_list_action.robot
Resource          ../../../../core/API/api_thietlap.robot
Resource          ../../../../core/API/api_lazada.robot
Resource          ../../../../core/API/api_mhbh_dathang.robot
Resource          ../../../../core/API/api_hoadon_banhang.robot
Resource          ../../../../core/API/api_dathang.robot
Resource          ../../../../core/API/api_hanghoa.robot
Resource          ../../../../core/API/api_trahang.robot
Resource          ../../../../share/constants.robot
Resource          ../../../../prepare/Hang_hoa/Sources/hanghoa.robot
Resource          ../../../../core/hang_hoa/hang_hoa_add_action.robot
Resource          ../../../../core/hang_hoa/hang_hoa_add_page.robot
Resource          ../../../../core/hang_hoa/danh_muc_list_action.robot

*** Variables ***
#&{dict_sp}     GHDCB002=75000     GHDDV002=110000     GHDT004=50000   GHDU003=65000
&{dict_sp}     GHDCB002=75000       GHDU003=65000
@{list_lzd1}     ready_to_ship   shipped   shipped_back_success

*** Test Cases ***      Tên shop lazada      SP - GB         Tên KH      SDT          Địa chỉ        Khu vực         Phường xã        Trạng thái
Update cancel           [Tags]           LZDO   LZDO3
                        [Template]    synlzd3
                        [Timeout]     15 minutes
                       QUẦN ÁO BABY             ${dict_sp}         Lan      098721    Hà Nội        Đống Đa       Yết Kiêu

Update return           [Tags]           LZDO   LZDO4
                        [Template]    synlzd4
                        [Timeout]     10 minutes
                       QUẦN ÁO BABY             ${dict_sp}         Lan      0986447896    Hà Nội        Đống Đa       Trầm Bình Trọng     ${list_lzd1}


*** Keywords ***
synlzd3
    [Arguments]    ${input_shop_lzd}     ${list_product_price}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}
    Log    xóa kh cũ
    Delete customer by phone number thr API      ${dien_thoai}
    #
    Log    tính tổng tiền hàng
    ${list_product}   Get Dictionary Keys     ${list_product_price}
    ${list_price}   Get Dictionary Values     ${list_product_price}
    ${result_tongtienhang}      Sum values in list      ${list_price}
    #
    Log    tạo đơn đặt hàng và chuyển trạng thái canceled
    ${list_sku}    Change price sku in lazada client thr API     ${input_shop_lzd}     ${list_product}     ${list_price}
    ${order_number}     Create order Lazada     ${list_sku}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}
    Update status order Lazada    ${order_number}    ${list_sku}    ${list_price}     ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}    canceled
    ${get_oder_id}    Get order id by order number thr API    ${order_number}
    ${ma_dh_kv}   Set Variable    DHLZD_${get_oder_id}
    Wait Until Keyword Succeeds    10x    30s    Assert order exist succeed    ${ma_dh_kv}
    ${ma_kh}   Get customer code by ma dh frm API    ${ma_dh_kv}
    #
    Log    validate af ex
    Assert values by order code until succeed    ${ma_dh_kv}    ${ma_kh}    4    ${result_tongtienhang}    0    0
    Assert Cong no khach hang until succeed    ${ma_kh}    0     0     0
    #
    Delete customer by Customer Code    ${ma_kh}

synlzd4
    [Arguments]    ${input_shop_lzd}     ${list_product_price}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}   ${list_trangthai_lzd}
    Log    xóa kh cũ
    Delete customer by phone number thr API      ${dien_thoai}
    #
    Log    tính tổng tiền hàng
    ${list_product}   Get Dictionary Keys     ${list_product_price}
    ${list_price}   Get Dictionary Values     ${list_product_price}
    ${result_tongtienhang}      Sum values in list      ${list_price}
    ${list_order_summary}    Get list order summary frm product API    ${list_product}
    #
    Log    tinh ton kho af ex
    ${list_onhand_af_ex}    Get list of Onhand by Product Code     ${list_product}
    ${get_list_product_type}    ${get_list_imei_status}      Get list product type and imei status frm API   ${list_product}
    ${list_result_onhand_af_ex}     Create List
    FOR    ${item_pr_type}     ${item_imei_status}     ${item_ohand}     IN ZIP       ${get_list_product_type}   ${get_list_imei_status}    ${list_onhand_af_ex}
           Run Keyword If    ${item_pr_type}==1 or ${item_pr_type}==3     Append To List    ${list_result_onhand_af_ex}    0       ELSE    Append To List   ${list_result_onhand_af_ex}    ${item_ohand}
    END
    Log     ${list_result_onhand_af_ex}
    #
    Log    tạo đơn Lazada và chuyển trạng thái
    ${list_sku}    Change price sku in lazada client thr API     ${input_shop_lzd}     ${list_product}     ${list_price}
    ${order_number}     Create order Lazada     ${list_sku}   ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}
    #Update status order Lazada    ${order_number}    ${list_sku}    ${list_price}     ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}    ready_to_ship
    ${get_oder_id}    Get order id by order number thr API    ${order_number}
    ${ma_dh_kv}   Set Variable    DHLZD_${get_oder_id}
    ${ma_hd_kv}   Set Variable    HDLZD_${get_oder_id}.1
    ${ma_th_kv}   Set Variable    CHHDLZD_${get_oder_id}.1
    Wait Until Keyword Succeeds    10x    30s    Assert order exist succeed    ${ma_dh_kv}  
    FOR      ${item_trangthai_lzd}   IN ZIP     ${list_trangthai_lzd}
         Update status order Lazada    ${order_number}    ${list_sku}    ${list_price}     ${ten_kh}   ${dien_thoai}    ${dia_chi}   ${khu_vuc}    ${phuong_xa}    ${item_trangthai_lzd}
    END
    Wait Until Keyword Succeeds    10x    30s    Assert invoice exist succeed    ${ma_hd_kv}
    ${ma_kh}   Get customer code by ma dh frm API    ${ma_dh_kv}
    Wait Until Keyword Succeeds    10x    30s    Assert return exist succeed    ${ma_th_kv}
    #
    Log    validate af ex
    Assert values by order code until succeed    ${ma_dh_kv}    ${ma_kh}    3    ${result_tongtienhang}    0    0
    Assert values by invoice code until succeed    ${ma_hd_kv}    ${result_tongtienhang}    ${result_tongtienhang}    ${ma_kh}    0    0    Hoàn thành
    Assert delivery info by invoice code until succeed    ${ma_hd_kv}    LAZADA    ${ten_kh}${SPACE}    0    ${dia_chi}    ${khu_vuc}    ${phuong_xa}    5    1
    Assert values by return code until succeed    ${ma_th_kv}    ${result_tongtienhang}    0    0    ${result_tongtienhang}    0
    Assert Cong no khach hang until succeed    ${ma_kh}    0     ${result_tongtienhang}     0
    Assert list of Onhand after execute      ${list_product}    ${list_result_onhand_af_ex}
    #
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
    ${get_id_kh}   ${get_ma_kh}    Get customer id and code by number phone thr API   ${dien_thoai}
    Run Keyword If    ${get_id_kh}!=0     Delete customer   ${get_id_kh}
