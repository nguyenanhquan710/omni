*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/Pos_Online/api_tiki.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           tao_don_dat_hang_kw.robot
Library            DateTime

*** Keywords ***
Tạo đơn hàng tiki trên posonline
    [Arguments]    ${input_shop_tiki}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_dat_hang}      ${fulfillment_type}       ${order_Status}
    ${info}     Tạo đơn hàng Tiki qua API POS OL         ${input_shop_tiki}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}     ${gia_san_pham}
    ...    ${so_luong_dat_hang}       ${fulfillment_type}       ${order_Status}
    ${order_sn}      get from dictionary                 ${info}       ma_dh_tiki
    set test variable                                    ${order_sn}         ${order_sn}
    set test variable                                    ${info}             ${info}
    log to console      ${order_sn}

Tạo đơn hàng tiki và lấy danh sách mã đơn hàng
     [Arguments]     ${input_shop_tiki}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}
    ...    ${so_luong_dat_hang}      ${fulfillment_type}       ${order_Status}
     @{danh_sach_order_sn}      Create list
     FOR    ${i}    IN RANGE    2
     ${info}     Tạo đơn hàng Tiki qua API POS OL         ${input_shop_tiki}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}     ${gia_san_pham}
     ...    ${so_luong_dat_hang}       ${fulfillment_type}       ${order_Status}
     ${order_sn}      get from dictionary                 ${info}       ma_dh_tiki
     append to list     ${danh_sach_order_sn}       ${order_sn}
     END
     log            ${danh_sach_order_sn}
     set test variable    ${list_order_sn}      ${danh_sach_order_sn}
     [Return]       ${list_order_sn}

Lấy thông tin đơn hàng pos online tiki
    [Arguments]    ${order_sn}
    ${response}    Get thông tin đơn hàng Posonline Tiki qua API    ${tiki_shop}     ${order_sn}
    set test variable    ${response}    ${response}

Kiểm tra trạng thái đơn hàng
    [Arguments]    ${status}
    should be equal as strings    ${response.json()['status']}    ${status}

Kiểm tra phương thức vận chuyển
    [Arguments]    ${fulfillment_type}
    should be equal as strings    ${response.json()['fulfillment_type']}    ${fulfillment_type}

Kiểm tra phương thức thanh toán
    [Arguments]    ${payment_method}
    should be equal as strings    ${response.json()['payment']['method']}    ${payment_method}

Kiểm tra thông tin đơn hàng
    ${tong_gia_dh}      get from dictionary      ${info}       tong_gia_dh
    ${so_luong_item}    get from dictionary      ${info}       so_luong_item
    ${current_date}     get current date
    ${date}     Convert Date      ${current_date}         result_format=%Y-%m-%d
    should be equal as strings    ${response.json()['invoice']['grand_total']}    ${tong_gia_dh}
    should be equal as strings    ${response.json()['invoice']['grand_total']}    ${tong_gia_dh}
    should be equal               ${response.json()['invoice']['items_count']}    ${so_luong_item}
    should contain                ${response.json()['created_at']}                ${date}