*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Api/Pos_Online/api_tiktok.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup  Login qua API
*** Variables ***
&{trang_thai_dh_dic}            1=Phiếu tạm  2=Đang giao hàng  3=Hoàn thành  4=Đã hủy
&{trang_thai_giao_dic}          1=Chờ xử lý  2=Đang giao hàng  3=Giao thành công  4=Đang chuyển hoàn  5=Đã chuyển hoàn  6=Đã hủy  7=Đang lấy hàng  9=Đã lấy hàng
@{ma_sp_kv}                     AUTOinventoryCaseTIKTOK
@{ten_sp_kv}                    AUTOinventoryCaseTIKTOK
@{ma_Sku_sp_san}                144250
#${tiktok_shop}                  TestBigSeller02
@{parent_id}                    1729617254933629169
${Item_id_sp_san}               1729609114815006961
${ma_hh_kv}                     TP01macombo10287

*** Test Cases ***
Tạo đơn đặt hàng sàn tiktok chỉ có ItemId
    [Tags]    KOL-19867    tiktok    dev   system   api   order
    Mapping hàng hóa trên sàn theo Itemid               ${tiktok_shop}     ${Item_id_sp_san}        ${ma_hh_KV}
    Tạo đơn đặt hàng tiktok                             ${parent_id}      ${tiktok_shop}
    Chờ đến khi đơn hàng tạo thành công                 ${ma_dh_kv}
    Lấy ID đơn vừa tạo                                  ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng vừa tạo                 ${ma_dh_kv}     ${phone_number}    ${sub_total}    ${name}    ${dia_chi}

*** Keywords ***
Lấy ID đơn vừa tạo
    [Arguments]    ${ma_dh_kv}
    ${id_don_hang}    Lấy ID đơn đặt hàng    ${ma_dh_kv}
    set test variable     ${id_don_hang}     ${id_don_hang}

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]     ${input_tiktok}       ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error          Delete product mapping Tiktok thr API        ${input_tiktok}     ${ma_Sku_sp_san}    ${ma_hh_KV}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok       ${input_tiktok}     ${ma_Sku_sp_san}     ${ma_hh_KV}

Mapping hàng hóa trên sàn theo Itemid
    [Arguments]     ${tiktok_shop}     ${Item_id_sp_san}        ${ma_hh_KV}
    run keyword and ignore error          Xóa mapping hàng hóa theo Itemid Tiktok thr API        ${tiktok_shop}   ${Item_id_sp_san}[0]     # ${ma_hh_KV}
    API Mapping hàng hóa trên sàn không có SKU với sản phẩm KV sàn tiktok      ${tiktok_shop}       ${Item_id_sp_san}    ${ma_hh_KV}

Xóa mapping hàng hóa tiktok
    [Arguments]     ${input_tiktok}       ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error          Delete product mapping Tiktok thr API        ${input_tiktok}     ${ma_Sku_sp_san}    ${ma_hh_KV}

Tạo đơn đặt hàng tiktok
    [Arguments]       ${parent_id}     ${input_tiktok}
    ${get_order_id}    ${name}      ${dia_chi}    ${district}       ${phone_number}    ${sub_total}     Tạo đơn đặt hàng tiktok chỉ có itemid   ${parent_id}    ${input_tiktok}
    set test variable      ${phone_number}      ${phone_number}
    set test variable      ${get_order_id}      ${get_order_id}
    set test variable      ${name}              ${name}
    set test variable      ${dia_chi}           ${dia_chi}
    set test variable      ${district}          ${district}
    set test variable      ${sub_total}         ${sub_total}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${ma_dh_kv}          ${ma_dh_kv}
    set test variable   ${ma_hd_kv}          ${ma_hd_kv}

Tạo đơn đặt hàng tiktok với payment info
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}     ${sub_total}=1   ${platform_discount}=0   ${shipping_fee_seller_discount}=0
    ${get_order_id}     Tạo đơn đặt hàng tiktok qua API     ${list_sku_san_pham}    ${input_tiktok}    sub_total=${sub_total}   platform_discount=${platform_discount}   shipping_fee_seller_discount=${shipping_fee_seller_discount}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}                         ${get_order_id}
    set test variable   ${ma_dh_kv}                         ${ma_dh_kv}
    set test variable   ${ma_hd_kv}                         ${ma_hd_kv}
    set test variable   ${sub_total}                        ${sub_total}
    set test variable   ${platform_discount}                ${platform_discount}
    set test variable   ${shipping_fee_seller_discount}     ${shipping_fee_seller_discount}

Tạo order settlements cho đơn tiktok đã tạo
    [Arguments]    ${order_id}      ${tiktok_shop}      ${payment_fee}=100   ${platform_commission}=100    ${flat_fee}=100     ${sales_fee}=100    ${affiliate_commission}=100    ${vat}=100   ${shipping_fee_adjustment}=100  ${shipping_fee}=100    ${settlement_amount}=100
    Tạo order settlements cho đơn tiktok                ${order_id}      ${tiktok_shop}     payment_fee=${payment_fee}    platform_commission=${platform_commission}    flat_fee=${flat_fee}   sales_fee=${sales_fee}  affiliate_commission=${affiliate_commission}   vat=${vat}    shipping_fee_adjustment=${shipping_fee_adjustment}    shipping_fee=${shipping_fee}   settlement_amount=${settlement_amount}
    set test variable   ${payment_fee}                  ${payment_fee}
    set test variable   ${platform_commission}          ${platform_commission}
    set test variable   ${flat_fee}                     ${flat_fee}
    set test variable   ${sales_fee}                    ${sales_fee}
    set test variable   ${affiliate_commission}         ${affiliate_commission}
    set test variable   ${vat}                          ${vat}
    set test variable   ${shipping_fee_adjustment}      ${shipping_fee_adjustment}
    set test variable   ${shipping_fee}                 ${shipping_fee}
    set test variable   ${settlement_amount}            ${settlement_amount}

Tạo đơn đặt hàng tiktok với trạng thái UNPAID
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}
    ${get_order_id}      Tạo đơn đặt hàng tiktok qua API        ${list_sku_san_pham}    ${input_tiktok}    payment_method=UNPAID    order_status=100
    Tạo order settlements cho đơn tiktok                        ${get_order_id}         ${tiktok_shop}
    Call webhook tiktok                                         ${get_order_id}         ${input_tiktok}
    ${ma_dh_kv}   Catenate    DHTTS_${get_order_id}
    ${ma_hd_kv}   Catenate    HDTTS_${get_order_id}
    set test variable   ${order_id}          ${get_order_id}
    set test variable   ${ma_dh_kv}          ${ma_dh_kv}
    set test variable   ${ma_hd_kv}          ${ma_hd_kv}

Cập nhật đơn hàng thành hóa đơn
    [Arguments]      ${list_sku_san_pham}      ${input_tiktok}       ${order_id}
    Cập nhật đơn đặt hàng tiktok qua API         ${list_sku_san_pham}      ${input_tiktok}      ${order_id}
    Call webhook tiktok      ${order_id}         ${input_tiktok}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]     ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}