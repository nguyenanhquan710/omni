*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

Suite Setup  Login qua API
*** Variables ***
${ma_sp_kv}           AUTOinventoryCaseTIKTOK
${ten_sp_kv}          AUTOinventoryCaseTIKTOK
${ma_Sku_sp_san}      AUTOinventoryCase

*** Test Cases ***
[Tiktok] Check đồng bộ đặt hàng với trạng thái AWAITING_SHIPMENT = 111 = Đang giao - Đang chờ vận chuyển
     #[Tags]  KOL-7712  tikotk   smoke   dev   system   api   order
     Lấy thông tin cấu hình thiết lập          tiktok
     Bật đồng đơn hàng                         tiktok
     Kiểm tra hàng hóa KV đã được tạo          ${ma_sp_kv}          ${ten_sp_kv}
     Mapping hàng hóa trên sàn                 ${tiktok_shop}       ${ma_Sku_sp_san}    ${ma_sp_kv}
     Tạo đơn đặt hàng tiktok                   ${ma_Sku_sp_san}     ${tiktok_shop}      ${ma_sp_kv}
     

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]     ${input_tiktok}       ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error          Delete product mapping Tiktok thr API        ${input_tiktok}     ${ma_Sku_sp_san}    ${ma_hh_KV}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok       ${input_tiktok}     ${ma_Sku_sp_san}     ${ma_hh_KV}

Tạo đơn đặt hàng tiktok
    [Arguments]     ${list_sku_san_pham}      ${input_tiktok}    ${input_product}
    ${get_order_id}         Create order tiktok      ${list_sku_san_pham}      ${input_tiktok}    ${input_product}
    Call webhook tiktok     ${get_order_id}          ${input_tiktok}