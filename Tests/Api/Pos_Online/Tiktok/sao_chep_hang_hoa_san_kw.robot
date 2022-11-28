*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/api_tiktok.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/Pos_Online/api_tiktok.robot
Resource           ../../../../Api/Pos_Online/api_thiet_lap_hang_hoa_tiktok.robot

*** Variables ***
*** Keywords ***
Kiểm tra hàng hóa đã sao tại danh mục hàng hóa
    [Arguments]    ${ten_hang_hoa}    @{check_msg}
    ${resp}    Lấy thông tin hàng hóa đã sao chép tại danh mục hàng hóa     ${ten_hang_hoa}
    should contains     ${resp.text()}     @{check_msg}

Xóa hàng hóa sao chép tại KV
    [Arguments]    @{list_ma_hh_kv}
    FOR    ${i}    IN     @{list_ma_hh_kv}
        run keyword and ignore error     delete product thr api     ${i}
    END

Lấy thông tin hàng hóa cùng ParentItemId
    [Documentation]     cùng có chung ParentItemId
    [Arguments]    ${ParentItemId}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết     20
    ${sku_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemSku
    ${itemID_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemId
    ${itemName_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemName
    ${lenght}    get length     ${itemID_list}
    FOR    ${i}    IN RANGE    ${lenght}
        set test variable     ${sku_hh_${i}}            ${sku_list[${i}]}
        set test variable     ${ten_hh_san_${i}}        ${itemName_list[${i}]}
        set test variable     ${item_id_${i}}           ${itemID_list[${i}]}
    END

Kiểm tra hàng hóa đã sao chép
    [Arguments]     ${sku_hh_san}    @{check_msg}
    ${resp}    api get thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_hh_san}
    should contains     ${resp.text}     @{check_msg}

Lấy thông tin hàng hóa sàn Tiktok
    [Arguments]    ${sku_hh}
    ${resp}    api get thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_hh}
    set test variable     ${ten_hh_san}     ${resp.json()['Data'][0]['ItemName']}
    set test variable     ${item_id}     ${resp.json()['Data'][0]['ItemId']}

Kiểm tra và hủy liên kết hh đối với sp trên sàn
    [Arguments]    @{list_sku_sp_san}
    FOR    ${i}    IN     @{list_sku_sp_san}
        ${res}    API GET thông tin hàng hóa trên sàn tiktok          ${tiktok_shop}       ${i}
        ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
        run keyword if    '${check}'=='False'     Xóa mapping hàng hóa trên sàn tiktok     ${tiktok_shop}    ${i}
    END

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}