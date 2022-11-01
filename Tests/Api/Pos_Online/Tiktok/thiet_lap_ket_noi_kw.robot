*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/api_tiktok.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/Pos_Online/api_tiktok.robot

*** Variables ***

*** Keywords ***
Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Kiểm tra hiển thị đúng các setting đã thiết lập ở bên Pos
    [Arguments]    ${san_tmdt}
    Lấy thông tin cấu hình thiết lập tính năng tiktok posonline
    ${IsSyncOnHand_pos}    get value from json    ${response.json()}      $..IsSyncOnHand
    ${IsSyncOrder_pos}     get value from json    ${response.json()}      $..IsSyncOrder
    ${IsSyncPrice_pos}     get value from json    ${response.json()}      $..IsSyncPrice
    Lấy thông tin cấu hình thiết lập        ${san_tmdt}
    ${IsSyncOnHand}    get value from json    ${response.json()}      $..IsSyncOnHand
    ${IsSyncOrder}     get value from json    ${response.json()}      $..IsSyncOrder
    ${IsSyncPrice}     get value from json    ${response.json()}      $..IsSyncPrice
    should be equal as strings    ${IsSyncOnHand_pos}      ${IsSyncOnHand}
    should be equal as strings    ${IsSyncOnHand_pos}      ${IsSyncOrder}
    should be equal as strings    ${IsSyncOnHand_pos}      ${IsSyncPrice}

Mapping hàng hóa trên Pos online
    [Arguments]    ${tiktok_shop}      ${ma_SKU_san_pham_tren_san}      ${ma_hang_tren_kv}
    run keyword and ignore error          Xóa mapping hàng hóa trên sàn tiktok Pos    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok Pos   ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}     ${ma_hang_tren_kv}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok           ${tiktok_shop}        ${sku_sp_san}
    should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra đồng bộ giá trên tiktok thông qua API
    [Documentation]     ${input_product}= mã sku sp trên sàn
    [Arguments]     ${input_tiktok}      ${gia}               ${input_product}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đồng bộ giá trên tiktok   ${input_tiktok}     ${gia}     ${input_product}

Kiểm tra đồng bộ giá trên tiktok
    [Arguments]      ${input_tiktok}     ${gia}    ${input_product}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${gia_tiktok}    Get data from response json   ${response.json()}     $..skus[?(@.seller_sku=="${input_product}")]..original_price
    should be equal as numbers           ${gia_tiktok}      ${gia}

Kiểm tra đồng bộ tồn kho trên tiktok thông qua API
    [Documentation]     ${input_product}= mã sku sp trên sàn
    [Arguments]     ${input_tiktok}     ${input_product}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra đồng bộ tồn kho trên tiktok   ${input_tiktok}     ${input_product}

Kiểm tra đồng bộ tồn kho trên tiktok
    [Arguments]     ${input_tiktok}     ${input_product}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${ton_tiktok}    Get data from response json   ${response.json()}     $..skus[?(@.seller_sku=="${input_product}")]..available_stock
    should be equal as numbers    ${ton_tiktok}     ${ton_moi}

Thay đổi tồn của sản phẩm
    [Arguments]    ${ma_sp_kv}     ${ton}=random
    ${tinh_ton}                  generate random string      3   123456789
    ${ton_moi}    set variable if     '${ton}'!='random'     ${ton}    ${tinh_ton}
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Kiểm tra Lịch sử đồng bộ
    [Arguments]     @{noi_dung}
    run keyword and warn on failure     Kiểm tra nội dung đồng bộ trên lịch sử thao tác    @{noi_dung}

Check liên kết 1 - n tại thông tin liên kết kênh bán tại danh mục hàng hóa
    [Arguments]     ${ma_hh_kv}    @{check_msg}
    ${resp}    Lấy thông tin liên kết kênh bán tại danh mục hàng hóa     ${ma_hh_kv}
    should contains     ${resp.text}    @{check_msg}

Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn
    [Arguments]     ${tong_ton}
    ${ton_2}    evaluate    ${tong_ton}//2
    ${ton_1}    evaluate     ${tong_ton}-${ton_2}
    @{sl_ton}    create list     ${ton_1}    ${ton_2}
    set test variable    @{sl_ton}    @{sl_ton}

Lấy tồn kho HH KV
    [Arguments]     ${ma_hh_kv}
    ${ton_kho}    Lấy thông tin tồn kho hh KV qua API    ${ma_hh_kv}
    set test variable     ${ton_kho}    ${ton_kho}

Lấy Item ID của sản phẩm
    [Arguments]     ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok       ${tiktok_shop}    ${sku_hh_san}
    ${item_id}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}')].ItemId
    ${par_item_id}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}')].ParentItemId
    ${length}    get length     ${item_id}
    FOR    ${i}    IN RANGE        ${length}
        set test variable     ${item_id_${i}}     ${item_id}[${i}]
        set test variable     ${parent_item_id_${i}}     ${par_item_id}[${i}]
    END

Tạo biến hàng hóa cho các sp trên sàn mappping với sp KV
    [Arguments]     ${ma_hh_KV}    ${ten_hh_KV}     @{sku_hh_san}
    set test variable     ${sku_hh_san}    ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok       ${tiktok_shop}    ${sku_hh_san}
    ${ten_hh_san}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}')].ItemName
    ${length}    get length     ${ten_hh_san}
    FOR    ${i}    IN RANGE        ${length}
        set test variable     ${ten_hh_san_${i}}     ${ten_hh_san}[${i}]
    END
    set test variable     ${ma_hh_KV}    ${ma_hh_KV}
    set test variable     ${ten_hh_KV}    ${ten_hh_KV}

Lấy parent item id của các sản phẩm trên sàn có mapping với sp KV
    [Arguments]    ${ma_hh_KV}    ${ten_hh_KV}     @{sku_hh_san}
    ${length}    get length     ${sku_hh_san}
    ${list_item_id}     create list
    ${list_parent_item_id}     create list
    FOR    ${i}    IN RANGE    ${length}
        ${resp}    API GET thông tin hàng hóa trên sàn tiktok       ${tiktok_shop}    ${sku_hh_san}[i]
        ${item_id}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}')].ItemId
        append to list     ${list_item_id}      ${item_id}
        ${par_item_id}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}')].ParentItemId
        append to list     ${list_parent_item_id}      ${par_item_id}
    END
    ${length}    get length     ${list_item_id}
    FOR    ${i}    IN RANGE        ${length}
        set test variable     ${item_id_${i}}     ${item_id}[${i}]
        set test variable     ${parent_item_id_${i}}     ${par_item_id}[${i}]
    END