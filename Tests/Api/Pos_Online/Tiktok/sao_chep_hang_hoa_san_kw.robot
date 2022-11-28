*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/api_tiktok.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/Pos_Online/api_tiktok.robot
Resource           ../../../../Api/Pos_Online/api_thiet_lap_hang_hoa_tiktok.robot

*** Variables ***
*** Keywords ***
Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn
    [Arguments]     ${tong_ton}
    ${ton_1}    evaluate    ${tong_ton}//2
    ${ton_2}    evaluate    (${tong_ton}-${ton_1})
    @{sl_ton}    create list     ${ton_1}    ${ton_2}
    set test variable    @{sl_ton}    @{sl_ton}

Kiểm tra đồng bộ giá trên tiktok thông qua API
    [Arguments]     ${input_tiktok}      ${gia}       ${input_product}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đồng bộ giá trên tiktok   ${input_tiktok}     ${gia}     ${input_product}

Kiểm tra đồng bộ giá trên tiktok
    [Arguments]      ${input_tiktok}     ${gia}    ${input_product}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${gia_tiktok}    Get data from response json   ${response.json()}     $..original_price
    should be equal as numbers           ${gia_tiktok}      ${gia}

Thay đổi tồn - giá của sản phẩm
    [Arguments]    ${ma_sp_kv}     ${ton_moi}=random     ${gia_moi}=random
    ${ton_moi}     run keyword if     '${ton_moi}'=='random'    generate random string     2     123456789
    ${gia_moi}     run keyword if     '${gia_moi}'=='random'     generate random string     2     23456789
    set test variable           ${ton_kho_moi}     ${ton_moi}
    @{list_ton_kho}    create list     ${ton_kho_moi}
    set test variable    @{list_ton_kho}    @{list_ton_kho}
    set test variable           ${gia_moi}     ${gia_moi}000
    Update product thr API      pro     ${ma_sp_kv}     none     ${gia_moi}   ${ton_moi}

Kiểm tra hàng hóa đã sao tại danh mục hàng hóa
    [Arguments]    ${ten_hang_hoa}    @{check_msg}
    ${resp}    Lấy thông tin hàng hóa đã sao chép tại danh mục hàng hóa     ${ten_hang_hoa}
    should contains     ${resp.text}     @{check_msg}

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

Lấy thông tin hàng hóa trùng sku sàn Tiktok
    [Arguments]    ${sku_hh}
    ${resp}    api get thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_hh}
    ${list_name}    Get Value From Json     ${resp.json()}      $.Data..ItemName
    ${list_id}    Get Value From Json       ${resp.json()}      $.Data..ItemId
    ${lenght}    get length     ${list_name}
    FOR    ${i}    IN RANGE    ${lenght}
        set test variable     ${ten_hh_san_${i}}        ${list_name[${i}]}
        set test variable     ${item_id_${i}}           ${list_id[${i}]}
    END

Lấy thông tin hàng hóa sàn Tiktok
    [Arguments]    ${sku_hh}    ${ten_hh_san}=ten_hh_san    ${item_id}=item_id    ${parent_id}=ParentItemId
    ${resp}    api get thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_hh}
    set test variable     ${${parent_id}}     ${resp.json()['Data'][0]['ParentItemId']}
    set test variable     ${${ten_hh_san}}     ${resp.json()['Data'][0]['ItemName']}
    set test variable     ${${item_id}}     ${resp.json()['Data'][0]['ItemId']}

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