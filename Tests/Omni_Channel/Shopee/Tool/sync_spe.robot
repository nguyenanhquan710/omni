*** Settings ***
Resource    ../../../../Api/import.robot
Suite Setup     Get BearerToken as suite variable    admin

*** Variables ***
&{list_prs_num}        TPC001=3
&{list_prs_num1}        TPC002=2
&{list_prs_num2}        KLDV004=2
&{list_prs_num3}        KLCB004=2
&{list_prs_num4}        KLQD004=2
@{list_shopee}     SHIPPED   TO_CONFIRM_RECEIVE     CANCELLED
@{list_shopee1}    SHIPPED   TO_CONFIRM_RECEIVE     COMPLETED
@{list_shopee2}    SHIPPED   TO_CONFIRM_RECEIVE

*** Test Cases ***
Tạo hóa đơn
    [Tags]     SPEO   SPEO2
    [Setup]    Nhập test data       Platform SANDBOX 3218 240f8e7da4611a92a8f6     ${list_prs_num}       95000          2000         test              Quận Hoàn Kiếm             Nguyễn Du                  0832698745        ${list_shopee}
    Xóa dữ liệu khách hàng cũ
    Kiểm tra trạng thái đơn hàng, vận đơn
    Tính tổng tiền hàng, tồn kho
    Tạo đơn shopee và chuyển trạng thái
    Kiểm tra dữ liệu đơn hàng
    [Teardown]    Xóa đơn hàng và hóa đơn
#    sync_shopee3    Platform SANDBOX 3218 240f8e7da4611a92a8f6     ${list_prs_num}       95000          2000         test              Quận Hoàn Kiếm             Nguyễn Du                  0832698745        ${list_shopee}

*** Keywords ***
Nhập test data
    [Arguments]    ${input_shop_shopee}     ${list_product_num}       ${input_price}    ${giam_gia_dh}    ${ten_kh}     ${dia_chi}   ${phuong_xa}   ${dien_thoai}     ${list_trangthai_shopee}
    set test variable    ${input_shop_shopee}         ${input_shop_shopee}
    set test variable    ${list_product_num}          ${list_product_num}
    set test variable    ${input_price}               ${input_price}
    set test variable    ${giam_gia_dh}               ${giam_gia_dh}
    set test variable    ${ten_kh}                    ${ten_kh}
    set test variable    ${dia_chi}                   ${dia_chi}
    set test variable    ${phuong_xa}                 ${phuong_xa}
    set test variable    ${dien_thoai}                ${dien_thoai}
    set test variable    ${list_trangthai_shopee}     ${list_trangthai_shopee}

Xóa dữ liệu khách hàng cũ
     ${get_id_kh}   ${get_ma_kh}    Get customer id and code by number phone thr API   ${dien_thoai}
    Run Keyword If    ${get_id_kh}!=0     Delete customer   ${get_id_kh}

Kiểm tra trạng thái đơn hàng, vận đơn
    ${result_trangthai_hoadon}       ${result_trangthai_vandon}      ${result_status_vandon}    Check status order and status delivery Shopee    ${list_trangthai_shopee}
    set test variable    ${result_trangthai_hoadon}        ${result_trangthai_hoadon}
    set test variable    ${result_status_vandon}           ${result_status_vandon}
    set test variable    ${result_trangthai_vandon}        ${result_trangthai_vandon}

Tính tổng tiền hàng, tồn kho
    ${list_product}   Get Dictionary Keys     ${list_product_num}
    ${list_nums}   Get Dictionary Values     ${list_product_num}
    ${result_tongtienhang}    Multiplication and round    ${input_price}     ${list_nums[0]}
    ${result_khachcantra}      Minus   ${result_tongtienhang}      ${giam_gia_dh}
    ${get_list_product_type}    ${get_list_imei_status}      Get list product type and imei status frm API   ${list_product}
    ${result_onhand}   Get onhand frm API       ${list_product[0]}
    ${result_onhand}      Minus    ${result_onhand}    ${list_nums[0]}
    ${result_onhand_af_ex}      Run Keyword If    ${get_list_product_type[0]}==1 or ${get_list_product_type[0]}==3     Set Variable      0     ELSE    Set Variable      ${result_onhand}
    ${list_result_onhand_af_ex}   Create List    ${result_onhand_af_ex}
    set test variable    ${result_khachcantra}  ${result_khachcantra}
    set test variable    ${result_tongtienhang}  ${result_tongtienhang}
    set test variable    ${list_result_onhand_af_ex}  ${list_result_onhand_af_ex}
    set test variable    ${list_product}     ${list_product}

Tạo đơn shopee và chuyển trạng thái
    ${get_ma_dh_shopee}    Create order Shopee thr API      ${input_shop_shopee}  ${list_product_num}    ${input_price}     ${giam_gia_dh}    ${ten_kh}     ${dia_chi}   ${phuong_xa}   ${dien_thoai}
    Update order status Shopee thr API    ${input_shop_shopee}   ${get_ma_dh_shopee}   READY_TO_SHIP     LOGISTICS_READY
    ${ma_dh_kv}   Set Variable    DHSPE_${get_ma_dh_shopee}
    ${ma_hd_kv}   Set Variable    HDSPE_${get_ma_dh_shopee}
    Set test variable   ${ma_dh_kv}    ${ma_dh_kv}
    Set test variable   ${ma_hd_kv}    ${ma_hd_kv}
    Wait Until Keyword Succeeds    10x    30s    Assert order exist succeed    ${ma_dh_kv}
    ${ma_kh}   Get customer code by ma dh frm API    ${ma_dh_kv}
    set test variable    ${ma_kh}   ${ma_kh}
    Wait Until Keyword Succeeds    10x    30s    Assert invoice exist succeed    ${ma_hd_kv}
    FOR      ${item_trangthai_shopee}   IN ZIP     ${list_trangthai_shopee}
         Run Keyword If     '${item_trangthai_shopee}'=='READY_TO_SHIP'    Update order status Shopee thr API    ${input_shop_shopee}   ${get_ma_dh_shopee}    ${item_trangthai_shopee}     LOGISTICS_READY
         ...   ELSE IF     '${item_trangthai_shopee}'=='TO_CONFIRM_RECEIVE'      Update order status Shopee thr API    ${input_shop_shopee}   ${get_ma_dh_shopee}    ${item_trangthai_shopee}    none    ELSE IF     '${item_trangthai_shopee}'=='CANCELLED'     Update logistics status Shopee thr API      ${get_ma_dh_shopee}      ${item_trangthai_shopee}    LOGISTICS_DELIVERY_FAILED
         ...   ELSE IF     '${item_trangthai_shopee}'=='COMPLETED'     Update logistics status Shopee thr API     ${get_ma_dh_shopee}      ${item_trangthai_shopee}    	LOGISTICS_DELIVERY_DONE
    END

Kiểm tra dữ liệu đơn hàng
    Assert values by order code until succeed    ${ma_dh_kv}    ${ma_kh}    3    ${result_khachcantra}    0    ${giam_gia_dh}
    Assert values by invoice code until succeed    ${ma_hd_kv}     ${result_khachcantra}    ${result_tongtienhang}    ${ma_kh}    0    ${giam_gia_dh}    ${result_trangthai_hoadon}
    Assert delivery info by invoice code until succeed    ${ma_hd_kv}    SHOPEE    ${ten_kh}    ${dien_thoai}    0    ${dia_chi}    ${phuong_xa}    ${result_status_vandon}    1
    Assert list of Onhand after execute      ${list_product}    ${list_result_onhand_af_ex}

Xóa đơn hàng và hóa đơn
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
