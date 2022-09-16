*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/api_tiktok.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/Pos_Online/api_tiktok.robot

*** Variables ***
@{list_sku_san_pham}     SP9555557636
*** Keywords ***
Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}     ${ton}=random
    ${tinh_ton}                  generate random string      3     123456789
    ${ton_moi}    set variable if     '${ton}'!='random'     ${ton}    ${tinh_ton}
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      pro     ${ma_sp_kv}     none     none   ${ton_moi}

Kiểm tra đồng bộ tồn kho trên tiktok
    [Arguments]     ${input_tiktok}     ${input_product}     ${ton_moi}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${ton_tiktok}    Get data from response json   ${response.json()}     $..available_stock
    should be equal as numbers    ${ton_tiktok}     ${ton_moi}

Kiểm tra đồng bộ tồn kho trên tiktok thông qua API
    [Arguments]     ${input_tiktok}     ${input_product}     ${ton_moi}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên tiktok   ${input_tiktok}     ${input_product}

Tạo đơn đặt hàng Tiktok
    [Arguments]    ${list_sku_san_pham}
    ${order_id}    Tạo đơn đặt hàng tiktok qua API     ${list_sku_san_pham}      ${tiktok_shop}
    Tạo order settlements cho đơn tiktok            ${order_id}       ${tiktok_shop}
    Call webhook tiktok         ${order_id}         ${tiktok_shop}
    set test variable           ${order_id}         ${order_id}

Kiểm tra đơn hàng trong DS chưa xử lý
    [Arguments]     ${order_id}
    wait until keyword succeeds      ${retry}x    ${retry_interval}     Tìm đơn đặt hàng theo tab       ${order_id}     unprocessed

Kiểm tra đơn hàng trong DS đã xử lý
    [Arguments]     ${order_id}
    wait until keyword succeeds      ${retry}x    ${retry_interval}     Tìm đơn đặt hàng theo tab       ${order_id}     processed

Kiểm tra đơn hàng không ở trạng thái chưa sẵn sàng giao
    ${check}    run keyword and return status     Tìm đơn đặt hàng theo tab                       ${order_id}     unprocesse       dorder_process=1
    should be equal as strings     '${check}'=='False'